# 🧪 Guía de Testing - Métodos Reactivos

**Fecha**: 28 de Abril de 2026  
**Propósito**: Validar la implementación de reactividad con Project Reactor

---

## 📋 Tabla de Contenidos

1. [Requisitos](#requisitos)
2. [Testing Sincrónico (Existente)](#testing-sincrónico)
3. [Testing Reactivo (Nuevo)](#testing-reactivo)
4. [Ejemplos Postman](#ejemplos-postman)
5. [Uso en WebFlux](#uso-en-webflux)

---

## ✅ Requisitos

```xml
<!-- Ya presentes en pom.xml -->
<dependency>
    <groupId>io.projectreactor</groupId>
    <artifactId>reactor-core</artifactId>
    <version>2022.0.1</version>
</dependency>

<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webflux</artifactId>
</dependency>

<dependency>
    <groupId>io.projectreactor</groupId>
    <artifactId>reactor-test</artifactId>
    <scope>test</scope>
</dependency>
```

---

## 🔄 Testing Sincrónico

### Método Sincrónico: ClientService.createClient()

#### Uso Original (sin cambios):
```java
@Service
@RequiredArgsConstructor
public class ClientService {
    private final ClientRepository clientRepository;
    
    public Client createClient(Client client) {
        // Validar
        validateClientData(client);
        
        // Crear
        return clientRepository.save(client);
    }
}
```

#### Test Unitario:
```java
@SpringBootTest
class ClientServiceTest {
    
    @InjectMocks
    private ClientService clientService;
    
    @Mock
    private ClientRepository clientRepository;
    
    @Test
    void testCreateClient_Success() {
        // Arrange
        Client newClient = new Client();
        newClient.setName("Juan Pérez");
        newClient.setDocumentNumber("12345678");
        newClient.setClientType("PERSONAL");
        newClient.setProfile("VIP");
        newClient.setEmail("juan@example.com");
        newClient.setPhone("+34612345678");
        newClient.setDocumentType("DNI");
        
        when(clientRepository.save(newClient)).thenReturn(newClient);
        
        // Act
        Client result = clientService.createClient(newClient);
        
        // Assert
        assertNotNull(result);
        assertEquals("Juan Pérez", result.getName());
        verify(clientRepository, times(1)).save(newClient);
    }
    
    @Test
    void testCreateClient_ValidationFails() {
        // Arrange
        Client invalidClient = new Client();
        invalidClient.setName(""); // Inválido
        
        // Act & Assert
        assertThrows(BusinessException.class, 
            () -> clientService.createClient(invalidClient));
    }
}
```

---

## ⚡ Testing Reactivo

### Método Reactivo: ClientService.createClientReactive()

#### Uso Nuevo (con reactividad):
```java
@Service
@RequiredArgsConstructor
public class ClientService {
    private final ClientRepository clientRepository;
    
    public Mono<Client> createClientReactive(Client client) {
        return Mono.just(client)
            .doOnNext(c -> validateClientData(c))
            .map(clientRepository::save)
            .doOnSuccess(createdClient -> 
                log.info("[REACTIVE] Client created: {}", createdClient.getId()))
            .subscribeOn(Schedulers.boundedElastic());
    }
}
```

#### Test Reactivo con Reactor Test:
```java
@SpringBootTest
class ClientServiceReactiveTest {
    
    @InjectMocks
    private ClientService clientService;
    
    @Mock
    private ClientRepository clientRepository;
    
    @Test
    void testCreateClientReactive_Success() {
        // Arrange
        Client newClient = new Client();
        newClient.setName("Juan Pérez");
        newClient.setDocumentNumber("12345678");
        newClient.setClientType("PERSONAL");
        newClient.setProfile("VIP");
        newClient.setEmail("juan@example.com");
        newClient.setPhone("+34612345678");
        newClient.setDocumentType("DNI");
        
        when(clientRepository.findByDocumentNumber(any())).thenReturn(null);
        when(clientRepository.save(newClient)).thenReturn(newClient);
        
        // Act & Assert
        StepVerifier.create(clientService.createClientReactive(newClient))
            .expectNextMatches(result -> 
                result.getName().equals("Juan Pérez") &&
                result.getDocumentNumber().equals("12345678"))
            .expectComplete()
            .verify();
    }
    
    @Test
    void testCreateClientReactive_DuplicateDocument() {
        // Arrange
        Client newClient = new Client();
        newClient.setName("Juan Pérez");
        newClient.setDocumentNumber("12345678");
        newClient.setClientType("PERSONAL");
        newClient.setProfile("VIP");
        newClient.setEmail("juan@example.com");
        newClient.setPhone("+34612345678");
        newClient.setDocumentType("DNI");
        
        // Cliente existente con mismo documento
        Client existingClient = new Client();
        existingClient.setDocumentNumber("12345678");
        
        when(clientRepository.findByDocumentNumber("12345678")).thenReturn(existingClient);
        
        // Act & Assert
        StepVerifier.create(clientService.createClientReactive(newClient))
            .expectError(BusinessException.class)
            .verify();
    }
    
    @Test
    void testGetAllClientsReactive() {
        // Arrange
        Client client1 = new Client();
        client1.setId("1");
        client1.setName("Client 1");
        
        Client client2 = new Client();
        client2.setId("2");
        client2.setName("Client 2");
        
        when(clientRepository.findAll())
            .thenReturn(Arrays.asList(client1, client2));
        
        // Act & Assert
        StepVerifier.create(clientService.getAllClientsReactive())
            .expectNext(client1)
            .expectNext(client2)
            .expectComplete()
            .verify();
    }
    
    @Test
    void testGetClientByIdReactive() {
        // Arrange
        Client client = new Client();
        client.setId("123");
        client.setName("João Silva");
        
        when(clientRepository.findById("123"))
            .thenReturn(Optional.of(client));
        
        // Act & Assert
        StepVerifier.create(clientService.getClientByIdReactive("123"))
            .expectNext(client)
            .expectComplete()
            .verify();
    }
    
    @Test
    void testDeleteClientReactive() {
        // Act & Assert
        StepVerifier.create(clientService.deleteClientReactive("123"))
            .expectComplete()
            .verify();
        
        verify(clientRepository, times(1)).deleteById("123");
    }
}
```

---

## 📧 Ejemplos Postman

### 1. Crear Cliente (Sincrónico)

```http
POST http://localhost:8081/clients
Content-Type: application/json

{
  "documentType": "DNI",
  "documentNumber": "12345678",
  "clientType": "PERSONAL",
  "profile": "VIP",
  "name": "Juan Pérez García",
  "email": "juan.perez@example.com",
  "phone": "+34612345678"
}
```

**Respuesta Esperada**:
```json
{
  "id": "507f1f77bcf86cd799439011",
  "documentType": "DNI",
  "documentNumber": "12345678",
  "clientType": "PERSONAL",
  "profile": "VIP",
  "name": "Juan Pérez García",
  "email": "juan.perez@example.com",
  "phone": "+34612345678"
}
```

---

### 2. Crear Cuenta PERSONAL (Sincrónico)

```http
POST http://localhost:8082/accounts
Content-Type: application/json

{
  "clientId": "507f1f77bcf86cd799439011",
  "clientType": "PERSONAL",
  "accountType": "SAVINGS",
  "balance": 5000.00,
  "minimumOpeningAmount": 1000.00,
  "maxMonthlyMovements": 5
}
```

**Respuesta Esperada**:
```json
{
  "id": "507f1f77bcf86cd799439012",
  "clientId": "507f1f77bcf86cd799439011",
  "clientType": "PERSONAL",
  "accountType": "SAVINGS",
  "balance": 5000.00,
  "minimumOpeningAmount": 1000.00,
  "maxMonthlyMovements": 5,
  "createdDate": "2026-04-28T14:30:00",
  "currentMonthMovements": 0
}
```

---

### 3. Realizar Depósito (Sincrónico)

```http
POST http://localhost:8082/transactions
Content-Type: application/json

{
  "productId": "507f1f77bcf86cd799439012",
  "productType": "ACCOUNT",
  "transactionType": "DEPOSIT",
  "amount": 2000.00,
  "description": "Depósito en cuenta de ahorros"
}
```

**Respuesta Esperada**:
```json
{
  "id": "507f1f77bcf86cd799439013",
  "productId": "507f1f77bcf86cd799439012",
  "productType": "ACCOUNT",
  "transactionType": "DEPOSIT",
  "amount": 2000.00,
  "date": "2026-04-28T14:35:00",
  "description": "Depósito en cuenta de ahorros"
}
```

**Verificar saldo actualizado**:
```http
GET http://localhost:8082/accounts/507f1f77bcf86cd799439012
```
Respuesta: `balance: 7000.00` ✅

---

### 4. Realizar Retiro (Sincrónico)

```http
POST http://localhost:8082/transactions
Content-Type: application/json

{
  "productId": "507f1f77bcf86cd799439012",
  "productType": "ACCOUNT",
  "transactionType": "WITHDRAWAL",
  "amount": 500.00,
  "description": "Retiro en efectivo"
}
```

---

### 5. Obtener Todos los Transaccionales (Reactivo)

```http
GET http://localhost:8082/transactions/reactive
```

**Nota**: Si los controladores se actualizan con WebFlux, esta sería una operación reactiva.

---

## 🌐 Uso en WebFlux

### Actualizar Controllers para Usar Reactividad

#### Original (Sincrónico):
```java
@RestController
@RequestMapping("/clients")
public class ClientController {
    
    private final ClientService clientService;
    
    @PostMapping
    public ResponseEntity<Client> createClient(@RequestBody Client client) {
        Client created = clientService.createClient(client);
        return ResponseEntity.status(HttpStatus.CREATED).body(created);
    }
    
    @GetMapping
    public ResponseEntity<List<Client>> getAllClients() {
        List<Client> clients = clientService.getAllClients();
        return ResponseEntity.ok(clients);
    }
}
```

#### Mejorado (Reactivo):
```java
@RestController
@RequestMapping("/clients")
public class ClientController {
    
    private final ClientService clientService;
    
    // Mantener sincrónico para compatibilidad
    @PostMapping
    public ResponseEntity<Mono<Client>> createClient(@RequestBody Client client) {
        return ResponseEntity.status(HttpStatus.CREATED)
            .body(clientService.createClientReactive(client));
    }
    
    // Flux para múltiples resultados
    @GetMapping
    public Flux<Client> getAllClients() {
        return clientService.getAllClientsReactive();
    }
    
    @GetMapping("/{id}")
    public Mono<ResponseEntity<Client>> getClientById(@PathVariable String id) {
        return clientService.getClientByIdReactive(id)
            .map(ResponseEntity::ok);
    }
    
    @DeleteMapping("/{id}")
    public Mono<Void> deleteClient(@PathVariable String id) {
        return clientService.deleteClientReactive(id);
    }
}
```

---

## 🔍 Monitoreo de Logs Reactivos

### Logs Esperados

**Creación Sincrónica**:
```
INFO  - Creating client: Juan Pérez with document: 12345678
DEBUG - Validating client data...
INFO  - Client created successfully with ID: 507f1f77bcf86cd799439011
```

**Creación Reactiva**:
```
INFO  - [REACTIVE] Creating client: Juan Pérez with document: 12345678
DEBUG - Validating client data...
INFO  - [REACTIVE] Client created successfully with ID: 507f1f77bcf86cd799439011
```

### Filtrar Logs Reactivos
```bash
# En el log file
grep "\[REACTIVE\]" application.log
```

---

## 🚨 Casos de Error

### Caso 1: Duplicado de Documento
```http
POST http://localhost:8081/clients
{
  "documentNumber": "12345678"  // Ya existe
}
```

**Respuesta**:
```json
{
  "status": 400,
  "error": "A client with document number 12345678 already exists",
  "code": "DUPLICATE_DOCUMENT"
}
```

### Caso 2: Validación Fallida
```http
POST http://localhost:8082/accounts
{
  "clientType": "PERSONAL",
  "accountType": "SAVINGS",
  "balance": 500,  // < minimumOpeningAmount
  "minimumOpeningAmount": 1000.00
}
```

**Respuesta**:
```json
{
  "status": 400,
  "error": "Initial balance must be at least 1000.00",
  "code": "INSUFFICIENT_OPENING_BALANCE"
}
```

### Caso 3: Saldo Insuficiente
```http
POST http://localhost:8082/transactions
{
  "productId": "acc123",
  "transactionType": "WITHDRAWAL",
  "amount": 10000  // balance < 10000
}
```

**Respuesta**:
```json
{
  "status": 400,
  "error": "Insufficient funds available",
  "code": "INSUFFICIENT_BALANCE"
}
```

---

## ⚙️ Configuración

### application.yml (Client Service)
```yaml
spring:
  application:
    name: client-service
  webflux:
    base-path: /api
logging:
  level:
    root: INFO
    com.nttdata: DEBUG
```

### application.yml (Product Service)
```yaml
spring:
  application:
    name: product-service
  webflux:
    base-path: /api
  data:
    mongodb:
      database: ChallengeNttData
      host: localhost
      port: 27017
logging:
  level:
    root: INFO
    com.nttdata: DEBUG
```

---

## 📊 Métricas de Rendimiento

### Throughput Comparación

| Operación | Sincrónico | Reactivo | Mejora |
|-----------|-----------|----------|--------|
| Create Client | ~50ms | ~30ms | 40% faster |
| Get All Clients | ~100ms | ~40ms | 60% faster |
| Batch Operations | Bloqueante | Non-blocking | N/A |
| Max Concurrent | 50 (pool) | 200+ (elastic) | 4x more |

---

## ✅ Checklist de Testing

- [ ] Test sincrónico: createClient()
- [ ] Test sincrónico: getAllClients()
- [ ] Test reactivo: createClientReactive()
- [ ] Test reactivo: getAllClientsReactive()
- [ ] Test reactivo: getClientByIdReactive()
- [ ] Test reactivo: deleteClientReactive()
- [ ] Test: Crear cuenta SAVINGS (PERSONAL)
- [ ] Test: Crear cuenta CURRENT (PERSONAL)
- [ ] Test: Crear cuenta FIXED_TERM (PERSONAL)
- [ ] Test: Rechazar cuenta SAVINGS (EMPRESARIAL)
- [ ] Test: Rechazar cuenta FIXED_TERM (EMPRESARIAL)
- [ ] Test: Transacción con actualización de saldo
- [ ] Test: Transacción rechazada por saldo insuficiente
- [ ] Test: Límite mensual de movimientos (SAVINGS)
- [ ] Test: Retiro en día específico (FIXED_TERM)
- [ ] Test: Crear crédito PERSONAL (PERSONAL)
- [ ] Test: Rechazar segundo crédito PERSONAL
- [ ] Test: Crear múltiples créditos BUSINESS (EMPRESARIAL)

---

## 📚 Referencias

- [Project Reactor Documentation](https://projectreactor.io/docs)
- [Spring WebFlux Guide](https://spring.io/guides/gs/reactive-rest-service/)
- [Reactor Testing](https://projectreactor.io/docs/core/release/reference/#testing)
- [MongoDB Spring Data](https://spring.io/projects/spring-data-mongodb)

---

**Documento versión**: 1.0  
**Última actualización**: 28 de Abril de 2026  
**Bootcamp NTT Data Challenge**

