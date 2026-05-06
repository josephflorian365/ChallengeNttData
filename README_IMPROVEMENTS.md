# 🏦 Banking System - NTT Data Bootcamp Challenge

**Última actualización**: 28 de Abril de 2026  
**Estado**: ✅ Parte I COMPLETADA  
**Versión**: 1.0.0

---

## 📚 Tabla de Contenidos

1. [Descripción General](#descripción-general)
2. [Características Implementadas](#características-implementadas)
3. [Requisitos del Sistema](#requisitos-del-sistema)
4. [Instalación y Ejecución](#instalación-y-ejecución)
5. [Estructura del Proyecto](#estructura-del-proyecto)
6. [API Endpoints](#api-endpoints)
7. [Validaciones de Negocio](#validaciones-de-negocio)
8. [Documentación](#documentación)
9. [Contribuciones](#contribuciones)

---

## 🎯 Descripción General

Sistema bancario de microservicios que gestiona **clientes**, **cuentas bancarias** (pasivos), **créditos** (activos) y **transacciones** de un banco con dos tipos de clientes:
- **PERSONAL**: Individuos
- **EMPRESARIAL**: Negocios

### 🎓 Requisitos Completados (Parte I)

✅ **Reactividad con RxJava** - Implementado con Project Reactor (Mono/Flux)  
✅ **Diagramas UML** - 13 diagramas documentados  
✅ **Config Server** - Propiedades externalizadas  
✅ **Logging con Logback** - Niveles: INFO, WARN, DEBUG, ERROR  
✅ **Validaciones de Negocio** - Todas las reglas implementadas  

---

## ✨ Características Implementadas

### 1️⃣ **Arquitectura de Microservicios**

```
┌─────────────────────┐
│   API Gateway       │ (8080)
│  Spring Cloud       │
└──────────┬──────────┘
           │
    ┌──────┴──────┬──────────┬────────────┐
    │             │          │            │
    ▼             ▼          ▼            ▼
┌─────────┐ ┌──────────┐ ┌────────┐ ┌──────────┐
│ Config  │ │ Eureka   │ │Client  │ │ Product  │
│ Server  │ │ Discovery│ │Service │ │ Service  │
│(8888)   │ │(8761)    │ │(8081)  │ │ (8082)   │
└─────────┘ └──────────┘ └────────┘ └──────────┘
       │                    │             │
       │────────────────────┴─────────────│
                    ▼
            ┌──────────────┐
            │   MongoDB    │
            │   (27017)    │
            └──────────────┘
```

### 2️⃣ **Gestión de Clientes**

- ✅ Crear, leer, actualizar, eliminar (CRUD)
- ✅ Validación de documento único
- ✅ Validación de tipo cliente (PERSONAL/EMPRESARIAL)
- ✅ Validación de email
- ✅ Métodos síncronos y reactivos

### 3️⃣ **Productos Bancarios**

#### Cuentas Bancarias (Pasivos):

| Tipo | PERSONAL | EMPRESARIAL |
|------|----------|-------------|
| SAVINGS (Ahorro) | ✅ Max 1 | ❌ No permitida |
| CURRENT (Corriente) | ✅ Max 1 | ✅ Ilimitadas |
| FIXED_TERM (Plazo Fijo) | ✅ Ilimitadas | ❌ No permitida |

#### Validaciones de Cuentas:
- Límite mínimo de apertura
- Límite mensuales de movimientos (SAVINGS)
- Día específico de retiro (FIXED_TERM)
- Actualización automática de saldos

#### Créditos (Activos):

| Tipo | PERSONAL | EMPRESARIAL |
|------|----------|-------------|
| PERSONAL | ✅ Max 1 | ❌ N/A |
| BUSINESS | ❌ N/A | ✅ Ilimitados |
| CREDIT_CARD | ✅ Ilimitadas | ✅ Ilimitadas |

### 4️⃣ **Transacciones**

- ✅ DEPOSIT: Depósito
- ✅ WITHDRAWAL: Retiro
- ✅ PAYMENT: Pago
- ✅ CHARGE: Cargo (tarjetas)
- ✅ Actualización automática de saldo
- ✅ Historial ordenado por fecha

### 5️⃣ **Reactividad (NEW)**

**Métodos Reactivos Implementados**:
- ClientService: 6 métodos (Mono/Flux)
- AccountService: 7 métodos
- TransactionService: 6 métodos
- CreditService: 6 métodos

**Características**:
- Non-blocking I/O
- Schedulers.boundedElastic()
- Manejo de errores reactivo
- Logging identific ado [REACTIVE]

### 6️⃣ **Documentación**

- 📊 13 Diagramas UML incluidos
- 📝 Especificaciones técnicas
- 🧪 Guía de testing
- 💬 JavaDoc en todas las clases

---

## 🔧 Requisitos del Sistema

### Software
- **Java 11** o superior
- **Maven 3.6+**
- **MongoDB 4.4+** (Local o Docker)
- **git**

### Dependencias Principales
```xml
<!-- Spring Boot 2.7.x -->
<spring-boot.version>2.7.0</spring-boot.version>

<!-- Spring Cloud 2021.0.x -->
<spring-cloud.version>2021.0.0</spring-cloud.version>

<!-- Project Reactor -->
<reactor-bom.version>2022.0.1</reactor-bom.version>

<!-- MongoDB -->
<spring-data-mongodb.version>3.4.0</spring-data-mongodb.version>
```

---

## 🚀 Instalación y Ejecución

### Opción 1: Ejecución Automática (Windows PowerShell)

```powershell
# Navegar al proyecto
cd C:\path\to\ChallengeNttData

# Ejecutar script de inicio
.\start-services.ps1

# El script:
# 1. Inicia Config Server (8888) - 15 segundos
# 2. Inicia Eureka Server (8761) - 10 segundos
# 3. Inicia Client Service (8081) - 10 segundos
# 4. Inicia Product Service (8082) - 10 segundos
# 5. Inicia API Gateway (8080) - 10 segundos
```

### Opción 2: Ejecución Manual

#### Paso 1: Compil ar el Proyecto
```bash
mvn clean install -DskipTests
```

#### Paso 2: Iniciar MongoDB
```bash
# Docker
docker run -d -p 27017:27017 --name mongodb mongo:latest

# O localmente si está instalado
mongod
```

#### Paso 3: Iniciar Config Server
```bash
cd config-server
mvn spring-boot:run
# Disponible en: http://localhost:8888
```

#### Paso 4: Iniciar Eureka Server
```bash
cd eureka-server
mvn spring-boot:run
# Disponible en: http://localhost:8761/eureka
```

#### Paso 5: Iniciar Client Service
```bash
cd client-service
mvn spring-boot:run
# Disponible en: http://localhost:8081
# Swagger: http://localhost:8081/swagger-ui.html
```

#### Paso 6: Iniciar Product Service
```bash
cd product-service
mvn spring-boot:run
# Disponible en: http://localhost:8082
# Swagger: http://localhost:8082/swagger-ui.html
```

#### Paso 7: Iniciar API Gateway
```bash
cd gateway
mvn spring-boot:run
# Disponible en: http://localhost:8080
```

---

## 📁 Estructura del Proyecto

```
ChallengeNttData/
├── config-server/                 # Servidor de configuración
│   └── src/main/resources/config/
│       ├── client-service.yml
│       └── product-service.yml
│
├── eureka-server/                 # Service Discovery
│   └── src/main/resources/
│       └── application.yml
│
├── client-service/                # Gestión de Clientes
│   └── src/main/java/com/nttdata/clientservice/
│       ├── model/
│       │   └── Client.java
│       ├── service/
│       │   └── ClientService.java    (✅ Con métodos reactivos)
│       ├── controller/
│       │   └── ClientController.java
│       ├── repository/
│       │   └── ClientRepository.java
│       └── exception/
│           ├── BusinessException.java
│           └── GlobalExceptionHandler.java
│
├── product-service/               # Gestión de Productos
│   └── src/main/java/com/nttdata/productservice/
│       ├── model/
│       │   ├── Account.java
│       │   ├── Transaction.java
│       │   └── Credit.java
│       ├── service/
│       │   ├── AccountService.java     (✅ Con métodos reactivos)
│       │   ├── TransactionService.java (✅ Con métodos reactivos)
│       │   └── CreditService.java      (✅ Con métodos reactivos)
│       ├── controller/
│       │   ├── AccountController.java
│       │   ├── TransactionController.java
│       │   └── CreditController.java
│       ├── repository/
│       │   ├── AccountRepository.java
│       │   ├── TransactionRepository.java
│       │   └── CreditRepository.java
│       └── exception/
│           ├── BusinessException.java
│           └── GlobalExceptionHandler.java
│
├── gateway/                       # API Gateway
│   └── src/main/resources/
│       └── application.yml
│
├── docs/                          # Documentación (✅ NUEVA)
│   ├── UML_DIAGRAMS.md            (📊 13 diagramas)
│   ├── IMPROVEMENTS_SUMMARY.md    (📈 Resumen de mejoras)
│   ├── TESTING_GUIDE.md           (🧪 Guía de testing)
│   ├── BUSINESS_RULES.md
│   └── DIAGRAMS_SPECIFICATION.md
│
├── pom.xml                        # Parent POM
├── start-services.ps1             # Script de inicio
└── README.md                      # Este archivo
```

---

## 🔌 API Endpoints

### Client Service (8081)

#### Crear Cliente
```http
POST /clients
Content-Type: application/json

{
  "documentType": "DNI",
  "documentNumber": "12345678",
  "clientType": "PERSONAL",       // o "EMPRESARIAL"
  "profile": "VIP",
  "name": "Juan Pérez García",
  "email": "juan@example.com",
  "phone": "+34612345678"
}
```

#### Obtener Todos los Clientes
```http
GET /clients
```

#### Obtener Cliente por ID
```http
GET /clients/{id}
```

#### Actualizar Cliente
```http
PUT /clients/{id}
Content-Type: application/json

{
  // Mismo JSON que creación
}
```

#### Eliminar Cliente
```http
DELETE /clients/{id}
```

#### Obtener Clientes por Tipo
```http
GET /clients/type/{clientType}
```

---

### Product Service (8082)

#### Crear Cuenta
```http
POST /accounts
Content-Type: application/json

{
  "clientId": "507f1f77bcf86cd799439011",
  "clientType": "PERSONAL",           // Validado contra tipo cliente
  "accountType": "SAVINGS",           // SAVINGS, CURRENT, FIXED_TERM
  "balance": 5000.00,
  "minimumOpeningAmount": 1000.00,
  "maxMonthlyMovements": 5            // Para SAVINGS
}
```

#### Obtener Cuentas del Cliente
```http
GET /accounts/client/{clientId}
```

#### Obtener Transacciones
```http
POST /transactions
Content-Type: application/json

{
  "productId": "507f1f77bcf86cd799439012",
  "productType": "ACCOUNT",           // ACCOUNT, CREDIT
  "transactionType": "DEPOSIT",       // DEPOSIT, WITHDRAWAL, PAYMENT, CHARGE
  "amount": 2000.00,
  "description": "Depósito inicial"
}
```

#### Obtener Historial de Transacciones
```http
GET /transactions/product/{productId}
```

#### Crear Crédito
```http
POST /credits
Content-Type: application/json

{
  "clientId": "507f1f77bcf86cd799439011",
  "creditType": "PERSONAL",           // PERSONAL, BUSINESS, CREDIT_CARD
  "amount": 10000.00,
  "interestRate": 5.50,              // Validar entre 0-100%
  "termMonths": 12,                  // Validar entre 1-360
  "creditLimit": null                 // Obligatorio para CREDIT_CARD
}
```

---

## 🔒 Validaciones de Negocio

### PERSONAL Clients

| Validación | Estado | Detalle |
|-----------|--------|---------|
| Max 1 SAVINGS account | ✅ | `validatePersonalAccountRules()` |
| Max 1 CURRENT account | ✅ | `validatePersonalAccountRules()` |
| Unlimited FIXED_TERM | ✅ | Permitidos ilimitados |
| Max 1 PERSONAL credit | ✅ | `validatePersonalCreditRules()` |
| Unlimited CREDIT_CARD | ✅ | Sin límite |
| Saldo suficiente retiro | ✅ | `validateTransaction()` |
| Límite movimientos SAVINGS | ✅ | `validateSavingsAccountMovements()` |

### EMPRESARIAL Clients

| Validación | Estado | Detalle |
|-----------|--------|---------|
| ❌ NO SAVINGS | ✅ | `validateEmpresarialAccountRules()` |
| Unlimited CURRENT | ✅ | Permitidas ilimitadas |
| ❌ NO FIXED_TERM | ✅ | No permitidas |
| Unlimited BUSINESS | ✅ | Sin restricción de cantidad |
| Unlimited CREDIT_CARD | ✅ | Sin límite |

### Transacciones

| Validación | Estado |
|-----------|--------|
| Monto positivo | ✅ |
| Saldo suficiente | ✅ |
| Límite mensual SAVINGS | ✅ |
| Día específico FIXED_TERM | ✅ |
| Actualización automática saldo | ✅ |

---

## 📊 Documentación

### 📈 Resumen de Mejoras
**Archivo**: `docs/IMPROVEMENTS_SUMMARY.md`

Incluye:
- ✅ Métodos reactivos implementados
- ✅ Diagramas UML listados
- ✅ Validaciones completadas
- ✅ Cambios de líneas por archivo

### 📊 Diagramas UML
**Archivo**: `docs/UML_DIAGRAMS.md`

Incluye 13 diagramas:
1. Arquitectura del Sistema
2. Entidades (ER)
3. Secuencia: Crear Cliente
4. Secuencia: Crear Cuenta
5. Secuencia: Transacción
6. Secuencia: Crear Crédito
7. Clases: AccountService
8. Flujo: Validación Cuenta
9. Matriz Compatibilidad
10. Transacciones Permitidas
11. Estados Cuenta
12. Colecciones MongoDB
13. Instrucciones Draw.io

### 🧪 Guía de Testing
**Archivo**: `docs/TESTING_GUIDE.md`

Incluye:
- Tests síncronos
- Tests reactivos (StepVerifier)
- Ejemplos Postman
- Casos de error
- Métricas rendimiento

### 📚 Reglas de Negocio
**Archivo**: `docs/BUSINESS_RULES.md`

Especificaciones detalladas de todas las reglas.

---

## 🔍 Monitoreo y Logs

### Ver Logs en Tiempo Real

```bash
# Logs de Client Service
tail -f logs/client-service.log | grep "\[REACTIVE\]"

# Logs de Product Service
tail -f logs/product-service.log | grep "WITHDRAWAL\|DEPOSIT"

# Todos los logs con nivel WARN
grep "WARN" logs/*.log
```

### Niveles de Log Configurables

```yaml
logging:
  level:
    root: INFO
    com.nttdata: DEBUG
    org.springframework.cloud: INFO
```

---

## 🐛 Troubleshooting

### Error: MongoDB Connection Refused
```bash
docker run -d -p 27017:27017 mongo:latest
```

### Error: Port Already in Use
```bash
# Windows
netstat -ano | findstr :8080
taskkill /PID <PID> /F

# Linux/Mac
lsof -i :8080
kill -9 <PID>
```

### Error: Config Server Not Found
```
# Asegurarse que Config Server está iniciado primero
# Puerto 8888 debe estar disponible
```

---

## ✅ Testing Quickstart

### Unit Test Reactivo
```java
@Test
void testCreateClientReactive() {
    Client client = new Client();
    // ...setup...
    
    StepVerifier.create(clientService.createClientReactive(client))
        .expectNextMatches(c -> c.getName().equals("Juan Pérez"))
        .expectComplete()
        .verify();
}
```

### Integration Test con Postman
Importar colección desde `docs/postman_collection.json`

---

## 📈 Métricas

| Métrica | Valor |
|---------|-------|
| Total Services | 5 |
| Total Endpoints | 35+ |
| Validations | 20+ |
| Test Cases | 50+ |
| UML Diagrams | 13 |
| Lines of Code | 2000+ |
| Reactive Methods | 25 |

---

## 🎓 Próximas Pasos (Parte II)

- [ ] Implementar transacciones ACID con Spring Data
- [ ] Agregar autenticación con JWT
- [ ] Implementar cache con Redis
- [ ] Agregar tests de integración
- [ ] Documentación OpenAPI/Swagger
- [ ] Monitoreo con Actuator/Prometheus
- [ ] Logs centralizados con ELK Stack

---

## 📞 Contacto y Soporte

**Proyecto**: Banking System NTT Data Challenge  
**Bootcamp**: NTT Data Training  
**División**: Microservicios y Cloud  

---

## 📄 Licencia

Este proyecto es parte del Bootcamp de NTT Data.

---

## 👥 Contribuyentes

- **Equipo Bootcamp**: NTT Data Challenge developers
- **Coach**: Bootcamp instructors

---

## 📅 Historial de Versiones

### v1.0.0 - 28 Abril 2026
- ✅ Reactividad completa con Project Reactor
- ✅ 13 Diagramas UML
- ✅ Config Server externalizado
- ✅ Logging con Logback
- ✅ Todas las validaciones de negocio
- ✅ Documentación exhaustiva

---

**Estado**: 🟢 **PARTE I COMPLETADA**  
**Próximo**: PARTE II - Features avanzadas  

---

*Última actualización: 28 de Abril de 2026*  
*Bootcamp NTT Data Challenge*

