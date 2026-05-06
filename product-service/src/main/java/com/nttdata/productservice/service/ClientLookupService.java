package com.nttdata.productservice.service;

import com.nttdata.productservice.exception.BusinessException;
import com.nttdata.productservice.model.ClientSummary;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatusCode;
import org.springframework.stereotype.Service;
import org.springframework.web.reactive.function.client.WebClient;
import reactor.core.publisher.Mono;

/**
 * Resolves client data from client-service to avoid trusting request payloads.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class ClientLookupService {

    private final WebClient.Builder webClientBuilder;

    @Value("${services.client.base-url:http://localhost:8081}")
    private String clientServiceBaseUrl;

    public Mono<ClientSummary> getClientById(String clientId) {
        if (clientId == null || clientId.trim().isEmpty()) {
            return Mono.error(new BusinessException("Client ID is required", "INVALID_CLIENT_ID"));
        }

        return webClientBuilder.baseUrl(clientServiceBaseUrl)
            .build()
            .get()
            .uri("/clients/{id}", clientId)
            .retrieve()
            .onStatus(HttpStatusCode::is4xxClientError, response -> {
                if (response.statusCode().value() == 404) {
                    return Mono.error(new BusinessException("Client not found", "CLIENT_NOT_FOUND"));
                }
                return response.bodyToMono(String.class)
                    .defaultIfEmpty("Failed to validate client")
                    .flatMap(body -> Mono.error(new BusinessException(body, "CLIENT_VALIDATION_ERROR")));
            })
            .onStatus(HttpStatusCode::is5xxServerError, response -> response.bodyToMono(String.class)
                .defaultIfEmpty("Client service is unavailable")
                .flatMap(body -> Mono.error(new BusinessException(body, "CLIENT_SERVICE_UNAVAILABLE"))))
            .bodyToMono(ClientSummary.class)
            .doOnNext(client -> log.debug("Validated client {} with type {}", client.getId(), client.getClientType()));
    }
}
