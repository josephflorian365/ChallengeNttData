# Banking System Microservices - Guia de Ejecucion

## Requisitos Previos

- Java 17+
- Maven 3.6+
- MongoDB en ejecucion
- PowerShell

Verificacion:
```powershell
java -version
mvn -version
```

## Arquitectura

El proyecto usa Spring Boot como base y esta dividido en:

- `config-server`: configuracion externalizada centralizada
- `eureka-server`: descubrimiento de servicios
- `gateway`: API Gateway reactivo
- `client-service`: microservicio reactivo de clientes
- `product-service`: microservicio reactivo de productos

## Reactividad y RxJava

El proyecto cumple la parte reactiva en dos niveles:

- El runtime HTTP usa Spring WebFlux en `gateway`, `client-service` y `product-service`
- La capa de servicios de `client-service` y `product-service` expone tipos RxJava 3:
  - `Single`
  - `Maybe`
  - `Flowable`
  - `Completable`

Implementacion principal:

- `client-service/src/main/java/com/nttdata/clientservice/service/ClientService.java`
- `product-service/src/main/java/com/nttdata/productservice/service/AccountService.java`
- `product-service/src/main/java/com/nttdata/productservice/service/CreditService.java`
- `product-service/src/main/java/com/nttdata/productservice/service/TransactionService.java`

Nota tecnica:

- Spring WebFlux trabaja nativamente con Reactor
- Por eso los controladores adaptan RxJava hacia Reactor en la capa HTTP
- La logica de negocio reactiva queda expresada con RxJava, que es lo que pide el enunciado

## Configuracion Externalizada

El proyecto usa Spring Cloud Config Server.

- Servidor: `config-server`
- Cliente de configuracion: `client-service`, `product-service`, `eureka-server`, `gateway`
- Configuracion central:
  - `config-server/src/main/resources/config/client-service.yml`
  - `config-server/src/main/resources/config/product-service.yml`
  - `config-server/src/main/resources/config/eureka-server.yml`
  - `config-server/src/main/resources/config/gateway.yml`

## Ejecucion Manual

### 1. Iniciar MongoDB

Si usas Docker:
```powershell
docker run -d -p 27017:27017 --name mongodb mongo:latest
```

### 2. Compilar el proyecto

```powershell
cd ChallengeNttData
mvn clean install
```

### 3. Iniciar servicios en orden

Terminal 1 - Config Server:
```powershell
cd config-server
mvn spring-boot:run
```

Terminal 2 - Eureka Server:
```powershell
cd eureka-server
mvn spring-boot:run
```

Terminal 3 - Client Service:
```powershell
cd client-service
mvn spring-boot:run
```

Terminal 4 - Product Service:
```powershell
cd product-service
mvn spring-boot:run
```

Terminal 5 - API Gateway:
```powershell
cd gateway
mvn spring-boot:run
```

Orden obligatorio:

1. `config-server`
2. `eureka-server`
3. `client-service`
4. `product-service`
5. `gateway`

## Script de Inicio

Tambien puedes usar:

```powershell
.\start-services.ps1
```

El script:

- abre una ventana por servicio
- guarda los procesos que inicia
- si lo vuelves a ejecutar, primero detiene las instancias que el mismo habia levantado

## Accesos

| Servicio | URL |
|----------|-----|
| Config Server | `http://localhost:8888` |
| Eureka Dashboard | `http://localhost:8761` |
| Client Service | `http://localhost:8081/clients` |
| Product Service | `http://localhost:8082/accounts` |
| API Gateway | `http://localhost:8080` |

Swagger / OpenAPI:

- Client Service: `http://localhost:8081/swagger-ui/index.html`
- Product Service: `http://localhost:8082/swagger-ui/index.html`
- Gateway: `http://localhost:8080/swagger-ui/index.html`

## Ejemplos Rapidos

Crear cliente:
```http
POST http://localhost:8080/clients
Content-Type: application/json

{
  "documentType": "DNI",
  "documentNumber": "12345678",
  "clientType": "PERSONAL",
  "profile": "VIP",
  "name": "Juan Perez",
  "email": "juan@example.com",
  "phone": "+51999999999"
}
```

Obtener clientes:
```http
GET http://localhost:8080/clients
```

Crear cuenta:
```http
POST http://localhost:8080/accounts
Content-Type: application/json

{
  "clientId": "ID_DEL_CLIENTE",
  "clientType": "PERSONAL",
  "accountType": "SAVINGS",
  "balance": 1000.00,
  "minimumOpeningAmount": 100.00,
  "maxMonthlyMovements": 5
}
```

## Solucion de Problemas

Error `Connection refused`:

- verifica el orden de arranque
- confirma que `config-server` este arriba antes que los demas

Error `Address already in use`:

- usa `.\start-services.ps1`
- o cierra el proceso que ya estaba usando el puerto

Error con Config Server:

- revisa que `config-server` este corriendo en `http://localhost:8888`
- revisa `spring.config.import` en los servicios cliente

## Logging y Trazas

El proyecto usa Logback como sistema de logging a traves de Spring Boot y ahora tiene configuracion explicita con `logback-spring.xml` en cada servicio.

Archivos principales:

- `client-service/src/main/resources/logback-spring.xml`
- `product-service/src/main/resources/logback-spring.xml`
- `gateway/src/main/resources/logback-spring.xml`
- `config-server/src/main/resources/logback-spring.xml`
- `eureka-server/src/main/resources/logback-spring.xml`

Politica aplicada:

- `INFO` para eventos funcionales relevantes
- `DEBUG` para trazas de lectura, health checks y diagnostico fino
- `WARN` para validaciones o reglas de negocio violadas
- `ERROR` para fallos inesperados o excepciones no controladas

Niveles base:

- `root = INFO`
- `com.nttdata = INFO`
- `org.springframework.cloud = WARN`

## Estructura

```text
ChallengeNttData/
|-- config-server/
|-- eureka-server/
|-- client-service/
|-- product-service/
|-- gateway/
|-- pom.xml
`-- start-services.ps1
```

Ultima actualizacion: 29/04/2026
