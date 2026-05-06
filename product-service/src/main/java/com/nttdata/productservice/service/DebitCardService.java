package com.nttdata.productservice.service;

import com.nttdata.productservice.exception.BusinessException;
import com.nttdata.productservice.model.Account;
import com.nttdata.productservice.model.DebitCard;
import com.nttdata.productservice.repository.AccountRepositoryReactive;
import com.nttdata.productservice.repository.DebitCardRepositoryReactive;
import io.reactivex.rxjava3.core.Flowable;
import io.reactivex.rxjava3.core.Maybe;
import io.reactivex.rxjava3.core.Single;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import reactor.core.publisher.Mono;

import java.time.LocalDateTime;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class DebitCardService {

    private final DebitCardRepositoryReactive debitCardRepository;
    private final AccountRepositoryReactive accountRepository;

    public Single<DebitCard> createDebitCard(DebitCard debitCard) {
        return validateDebitCard(debitCard)
            .map(valid -> {
                valid.setCreatedDate(LocalDateTime.now());
                if (valid.getCardNumber() == null || valid.getCardNumber().trim().isEmpty()) {
                    valid.setCardNumber(generateCardNumber());
                }
                return valid;
            })
            .flatMap(this::ensureUniqueCardNumber)
            .flatMap(debitCardRepository::save)
            .as(Single::fromPublisher);
    }

    public Flowable<DebitCard> getDebitCardsByClientId(String clientId) {
        return Flowable.fromPublisher(debitCardRepository.findByClientId(clientId));
    }

    public Maybe<DebitCard> getDebitCardById(String id) {
        return Maybe.fromPublisher(debitCardRepository.findById(id));
    }

    Mono<DebitCard> validateDebitCard(DebitCard debitCard) {
        if (debitCard.getClientId() == null || debitCard.getClientId().trim().isEmpty()) {
            return Mono.error(new BusinessException("Client ID is required", "INVALID_CLIENT_ID"));
        }
        if (debitCard.getPrimaryAccountId() == null || debitCard.getPrimaryAccountId().trim().isEmpty()) {
            return Mono.error(new BusinessException("Primary account ID is required", "INVALID_PRIMARY_ACCOUNT"));
        }

        return accountRepository.findById(debitCard.getPrimaryAccountId())
            .switchIfEmpty(Mono.error(new BusinessException("Primary account not found", "ACCOUNT_NOT_FOUND")))
            .flatMap(account -> validateOwnership(debitCard, account).thenReturn(debitCard));
    }

    private Mono<Void> validateOwnership(DebitCard debitCard, Account account) {
        boolean isOwner = debitCard.getClientId().equals(account.getClientId())
            || (account.getHolders() != null && account.getHolders().contains(debitCard.getClientId()));

        if (!isOwner) {
            return Mono.error(new BusinessException(
                "Primary account does not belong to the specified client",
                "ACCOUNT_NOT_OWNED_BY_CLIENT"));
        }

        return Mono.empty();
    }

    private Mono<DebitCard> ensureUniqueCardNumber(DebitCard debitCard) {
        return debitCardRepository.existsByCardNumber(debitCard.getCardNumber())
            .flatMap(exists -> exists
                ? Mono.error(new BusinessException("Debit card number already exists", "DUPLICATE_DEBIT_CARD"))
                : Mono.just(debitCard));
    }

    private String generateCardNumber() {
        return "DC-" + UUID.randomUUID().toString().substring(0, 12).replace("-", "").toUpperCase();
    }
}
