package com.nttdata.clientservice.service;

import com.nttdata.clientservice.exception.BusinessException;
import com.nttdata.clientservice.model.Client;
import com.nttdata.clientservice.repository.ClientRepositoryReactive;
import io.reactivex.rxjava3.core.Completable;
import io.reactivex.rxjava3.core.Flowable;
import io.reactivex.rxjava3.core.Maybe;
import io.reactivex.rxjava3.core.Single;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import reactor.core.publisher.Mono;

import java.util.regex.Pattern;

/**
 * Reactive service for client operations.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class ClientService {

    private static final Pattern EMAIL_PATTERN =
        Pattern.compile("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$");

    private final ClientRepositoryReactive clientRepository;

    public Single<Client> createClient(Client client) {
        log.info("Creating client reactively for document {}", client.getDocumentNumber());

        return Mono.just(client)
            .doOnNext(this::validateClientData)
            .flatMap(c -> clientRepository.existsByDocumentNumber(c.getDocumentNumber())
                .flatMap(exists -> exists
                    ? Mono.error(new BusinessException(
                        "A client with document number " + c.getDocumentNumber() + " already exists",
                        "DUPLICATE_DOCUMENT"))
                    : clientRepository.save(c)))
            .as(Single::fromPublisher);
    }

    public Flowable<Client> getAllClients() {
        log.debug("Retrieving all clients reactively");
        return Flowable.fromPublisher(clientRepository.findAll());
    }

    public Maybe<Client> getClientById(String id) {
        log.debug("Retrieving client by ID {}", id);
        return Maybe.fromPublisher(clientRepository.findById(id));
    }

    public Single<Client> updateClient(String id, Client client) {
        log.info("Updating client reactively: {}", id);

        return clientRepository.findById(id)
            .switchIfEmpty(Mono.error(new BusinessException("Client not found", "CLIENT_NOT_FOUND")))
            .flatMap(existing -> validateDuplicateDocument(existing, client)
                .then(Mono.fromRunnable(() -> validateClientData(client)))
                .then(Mono.defer(() -> {
                    client.setId(id);
                    return clientRepository.save(client);
                })))
            .as(Single::fromPublisher);
    }

    public Completable deleteClient(String id) {
        log.info("Deleting client reactively: {}", id);

        return clientRepository.findById(id)
            .switchIfEmpty(Mono.error(new BusinessException("Client not found", "CLIENT_NOT_FOUND")))
            .flatMap(existing -> clientRepository.deleteById(existing.getId()))
            .then()
            .as(Completable::fromPublisher);
    }

    public Flowable<Client> getClientsByType(String clientType) {
        log.debug("Retrieving clients by type reactively: {}", clientType);
        return Flowable.fromPublisher(clientRepository.findByClientType(clientType));
    }

    private Mono<Void> validateDuplicateDocument(Client existing, Client incoming) {
        if (existing.getDocumentNumber().equals(incoming.getDocumentNumber())) {
            return Mono.empty();
        }

        return clientRepository.existsByDocumentNumber(incoming.getDocumentNumber())
            .flatMap(exists -> exists
                ? Mono.error(new BusinessException("Document number already exists", "DUPLICATE_DOCUMENT"))
                : Mono.empty());
    }

    private void validateClientData(Client client) {
        if (client.getName() == null || client.getName().trim().isEmpty()) {
            throw new BusinessException("Client name is required", "INVALID_NAME");
        }
        if (client.getDocumentType() == null || client.getDocumentType().trim().isEmpty()) {
            throw new BusinessException("Document type is required", "INVALID_DOCUMENT_TYPE");
        }
        if (client.getDocumentNumber() == null || client.getDocumentNumber().trim().isEmpty()) {
            throw new BusinessException("Document number is required", "INVALID_DOCUMENT_NUMBER");
        }
        if (client.getClientType() == null || client.getClientType().trim().isEmpty()) {
            throw new BusinessException("Client type is required", "INVALID_CLIENT_TYPE");
        }

        String clientType = client.getClientType().toUpperCase();
        if (!("PERSONAL".equals(clientType) || "EMPRESARIAL".equals(clientType))) {
            throw new BusinessException(
                "Client type must be PERSONAL or EMPRESARIAL",
                "INVALID_CLIENT_TYPE"
            );
        }

        if (client.getEmail() != null && !client.getEmail().trim().isEmpty()
            && !EMAIL_PATTERN.matcher(client.getEmail()).matches()) {
            throw new BusinessException("Invalid email format", "INVALID_EMAIL");
        }

        if (client.getPhone() == null || client.getPhone().trim().isEmpty()) {
            throw new BusinessException("Phone number is required", "INVALID_PHONE");
        }
        if (client.getProfile() == null || client.getProfile().trim().isEmpty()) {
            throw new BusinessException("Client profile is required", "INVALID_PROFILE");
        }
    }
}
