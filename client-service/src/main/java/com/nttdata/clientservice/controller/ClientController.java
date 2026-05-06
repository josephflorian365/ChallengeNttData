package com.nttdata.clientservice.controller;

import com.nttdata.clientservice.model.Client;
import com.nttdata.clientservice.service.ClientService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Mono;

/**
 * Reactive REST controller for client operations.
 */
@RestController
@RequestMapping("/clients")
@RequiredArgsConstructor
@Tag(name = "Client API", description = "API for managing bank clients")
public class ClientController {

    private final ClientService clientService;

    @PostMapping
    @Operation(summary = "Create a new client")
    public Mono<ResponseEntity<Client>> createClient(@RequestBody Client client) {
        return Mono.fromCompletionStage(clientService.createClient(client).toCompletionStage())
            .map(createdClient -> ResponseEntity.status(HttpStatus.CREATED).body(createdClient));
    }

    @GetMapping
    @Operation(summary = "Get all clients")
    public Flux<Client> getAllClients() {
        return Flux.from(clientService.getAllClients());
    }

    @GetMapping("/{id}")
    @Operation(summary = "Get client by ID")
    public Mono<ResponseEntity<Client>> getClientById(@PathVariable String id) {
        return Mono.from(clientService.getClientById(id).toFlowable())
            .map(ResponseEntity::ok)
            .defaultIfEmpty(ResponseEntity.notFound().build());
    }

    @PutMapping("/{id}")
    @Operation(summary = "Update a client")
    public Mono<ResponseEntity<Client>> updateClient(@PathVariable String id, @RequestBody Client client) {
        return Mono.fromCompletionStage(clientService.updateClient(id, client).toCompletionStage())
            .map(ResponseEntity::ok);
    }

    @DeleteMapping("/{id}")
    @Operation(summary = "Delete a client")
    public Mono<ResponseEntity<Void>> deleteClient(@PathVariable String id) {
        return Mono.from(clientService.deleteClient(id).toFlowable())
            .thenReturn(ResponseEntity.<Void>noContent().build());
    }

    @GetMapping("/type/{clientType}")
    @Operation(summary = "Get clients by type")
    public Flux<Client> getClientsByType(@PathVariable String clientType) {
        return Flux.from(clientService.getClientsByType(clientType));
    }
}
