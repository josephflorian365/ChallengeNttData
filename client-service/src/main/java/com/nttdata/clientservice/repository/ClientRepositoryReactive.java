package com.nttdata.clientservice.repository;

import com.nttdata.clientservice.model.Client;
import org.springframework.data.mongodb.repository.ReactiveMongoRepository;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Mono;

/**
 * Reactive MongoDB Repository for Client entity.
 * Non-blocking operations using Project Reactor.
 *
 * All operations return Mono or Flux for reactive processing.
 */
@Repository
public interface ClientRepositoryReactive extends ReactiveMongoRepository<Client, String> {

    /**
     * Find client by document number reactively.
     *
     * @param documentNumber the document number
     * @return Mono containing the client or empty Mono if not found
     */
    Mono<Client> findByDocumentNumber(String documentNumber);

    /**
     * Find all clients of a specific type reactively.
     *
     * @param clientType the client type (PERSONAL or EMPRESARIAL)
     * @return Flux of clients of the specified type
     */
    Flux<Client> findByClientType(String clientType);

    /**
     * Count clients by type reactively.
     *
     * @param clientType the client type
     * @return Mono containing the count
     */
    Mono<Long> countByClientType(String clientType);

    /**
     * Find clients by profile reactively.
     *
     * @param profile the client profile
     * @return Flux of clients with the specified profile
     */
    Flux<Client> findByProfile(String profile);

    /**
     * Check if client with document number exists reactively.
     *
     * @param documentNumber the document number
     * @return Mono containing true if exists, false otherwise
     */
    Mono<Boolean> existsByDocumentNumber(String documentNumber);
}

