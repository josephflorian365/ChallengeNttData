# 🧪 GUÍA DE COMPILACIÓN Y TESTING

**Fecha**: 28 de Abril de 2026  
**Propósito**: Validar todos los cambios implementados

---

## 📋 Checklist Pre-Compilación

- [ ] Java 11+ instalado: `java -version`
- [ ] Maven 3.6+ instalado: `mvn -v`
- [ ] MongoDB corriendo: `mongo --version` o Docker
- [ ] Puertos disponibles: 8080, 8081, 8082, 8888, 8761, 27017

---

## 🛠️ Paso 1: Compilar el Proyecto

### Comando
```bash
cd C:\Users\jflorifl\OneDrive - NTT DATA EMEAL\Documentos\Ntt data\bootcamp\ChallengeNttData
mvn clean install -DskipTests
```

### Esperado
```
[INFO] Banking System ..................... SUCCESS
[INFO] Config Server ..................... SUCCESS
[INFO] Eureka Server ..................... SUCCESS
[INFO] Client Service ................... SUCCESS
[INFO] Product Service .................. SUCCESS
[INFO] API Gateway ...................... SUCCESS
[INFO] BUILD SUCCESS
```

### Si falla
```bash
# Limpiar caché
mvn clean
mvn install -DskipTests

# O con skip de validación
mvn clean install -DskipTests -DskipValidation
```

---

## 🚀 Paso 2: Iniciar MongoDB

### Opción A: Docker (Recomendado)
```bash
docker run -d -p 27017:27017 --name mongodb mongo:latest

# Verificar
docker ps | grep mongodb
```

### Opción B: Local (Si está instalado)
```bash
mongod --port 27017
```

### Verificar Conexión
```bash
mongo --port 27017
# Deberías ver: "mongos> " o "mongo> "
```

---

## ⚡ Paso 3: Ejecutar Servicios

### Opción A: Script Automático (Windows PowerShell)
```powershell
cd C:\Users\jflorifl\OneDrive - NTT DATA EMEAL\Documentos\Ntt data\bootcamp\ChallengeNttData
.\start-services.ps1

# El script inicia en orden:
# 1. Config Server (8888)
# 2. Eureka Server (8761)
# 3. Client Service (8081)
# 4. Product Service (8082)
# 5. API Gateway (8080)
```

### Opción B: Manual (5 terminales)

**Terminal 1: Config Server**
```bash
cd config-server
mvn spring-boot:run
# Esperado: Started ConfigServerApplication in X seconds
```

**Terminal 2: Eureka Server**
```bash
cd eureka-server
mvn spring-boot:run
# Esperado: Started EurekaServerApplication in X seconds
```

**Terminal 3: Client Service**
```bash
cd client-service
mvn spring-boot:run
# Esperado: Started ClientServiceApplication in X seconds
```

**Terminal 4: Product Service**
```bash
cd product-service
mvn spring-boot:run
# Esperado: Started ProductServiceApplication in X seconds
```

**Terminal 5: API Gateway**
```bash
cd gateway
mvn spring-boot:run
# Esperado: Started GatewayApplication in X seconds
```

---

## ✅ Paso 4: Verificar Endpoints

### 4.1 Config Server (8888)

#### Test 1: Root Endpoint
```bash
curl http://localhost:8888/
# o en Postman
GET http://localhost:8888/
```

**Respuesta Esperada**:
```json
{
  "service": "Config Server",
  "version": "1.0.0",
  "status": "UP",
  "timestamp": "2026-04-28T...",
  "message": "Banking System Configuration Server is running",
  "port": 8888,
  "config-endpoint": "/config"
}
```

#### Test 2: Health
```bash
GET http://localhost:8888/health
```

**Respuesta Esperada**:
```json
{
  "status": "UP",
  "service": "Config Server",
  "timestamp": "2026-04-28T...",
  "uptime": "Running"
}
```

#### Test 3: Info
```bash
GET http://localhost:8888/info
```

---

### 4.2 API Gateway (8080) - REACTIVO

#### Test 1: Root Endpoint
```bash
GET http://localhost:8080/
```

**Respuesta Esperada**:
```json
{
  "service": "API Gateway",
  "version": "1.0.0",
  "status": "UP",
  "timestamp": "2026-04-28T...",
  "message": "Banking System API Gateway is routing requests",
  "port": 8080,
  "routes": [
    "/clients - Client Service",
    "/accounts - Product Service",
    "/transactions - Product Service",
    "/credits - Product Service"
  ]
}
```

💡 **Nota**: Respuesta es `Mono<ResponseEntity>` (reactiva)

#### Test 2: Routes
```bash
GET http://localhost:8080/routes
```

**Respuesta Esperada**:
```json
{
  "service": "API Gateway",
  "version": "1.0.0",
  "timestamp": "2026-04-28T...",
  "routes": {
    "clients": "http://localhost:8081/clients",
    "accounts": "http://localhost:8082/accounts",
    "transactions": "http://localhost:8082/transactions",
    "credits": "http://localhost:8082/credits"
  },
  "message": "All routes are configured and ready"
}
```

---

### 4.3 Servicios Reales

#### Test: Crear Cliente
```bash
curl -X POST http://localhost:8081/clients \
  -H "Content-Type: application/json" \
  -d '{
    "documentType": "DNI",
    "documentNumber": "12345678",
    "clientType": "PERSONAL",
    "profile": "VIP",
    "name": "Juan Pérez",
    "email": "juan@example.com",
    "phone": "+34612345678"
  }'
```

**Respuesta Esperada**:
```json
{
  "id": "507f1f77bcf86cd799439011",
  "documentType": "DNI",
  "documentNumber": "12345678",
  "clientType": "PERSONAL",
  "profile": "VIP",
  "name": "Juan Pérez",
  "email": "juan@example.com",
  "phone": "+34612345678"
}
```

#### Test: Listar Clientes
```bash
GET http://localhost:8081/clients
```

---

## 🧪 Paso 5: Verificación Completa

### Checklist de Verificación

```
Config Server:
  ✅ GET http://localhost:8888/ → 200 OK
  ✅ GET http://localhost:8888/health → 200 OK
  ✅ GET http://localhost:8888/info → 200 OK

API Gateway:
  ✅ GET http://localhost:8080/ → 200 OK (Mono response)
  ✅ GET http://localhost:8080/health → 200 OK
  ✅ GET http://localhost:8080/routes → 200 OK
  ✅ GET http://localhost:8080/info → 200 OK

Eureka Dashboard:
  ✅ GET http://localhost:8761/ → Servicios registrados

Client Service:
  ✅ GET http://localhost:8081/clients → 200 OK
  ✅ POST http://localhost:8081/clients → 201 Created
  ✅ Swagger: http://localhost:8081/swagger-ui.html

Product Service:
  ✅ GET http://localhost:8082/accounts → 200 OK
  ✅ GET http://localhost:8082/transactions → 200 OK
  ✅ GET http://localhost:8082/credits → 200 OK
  ✅ Swagger: http://localhost:8082/swagger-ui.html
```

---

## 📊 Logs para Verificar

### Config Server Log
```
INFO  - Config Server root endpoint accessed
INFO  - Health check endpoint accessed
INFO  - Info endpoint accessed
```

### API Gateway Log (Reactivo)
```
INFO  [REACTIVE] Health check endpoint accessed
INFO  [REACTIVE] Routes information endpoint accessed
INFO  [REACTIVE] Info endpoint accessed
```

### Client Service Log
```
INFO  - ClientServiceApplication started
INFO  - Creating client: Juan Pérez with document: 12345678
INFO  - Client created successfully with ID: ...
```

---

## 🔧 Troubleshooting

### Error: Port Already in Use

**Problema**: `Address already in use`

**Solución**:
```bash
# Encontrar proceso usando puerto
netstat -ano | findstr :8080

# Matar proceso (Windows)
taskkill /PID <PID> /F

# O cambiar puerto en application.yml
server:
  port: 8081
```

---

### Error: MongoDB Connection Refused

**Problema**: `Connection refused to localhost:27017`

**Solución**:
```bash
# Asegurarse MongoDB está corriendo
# Docker
docker run -d -p 27017:27017 mongo:latest

# Verificar
docker ps | grep mongodb
```

---

### Error: 404 en Config Server

**Problema**: `http://localhost:8888/ → 404`

**Solución**: ✅ Ya resuelto con HealthController

---

### Error: ClassNotFoundException ReactiveMongoRepository

**Problema**: `ClassNotFoundException: ReactiveMongoRepository`

**Solución**:
```xml
<!-- Asegurarse que pom.xml tiene spring-boot-starter-data-mongodb -->
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-mongodb</artifactId>
</dependency>
```

---

## 📚 Postman Collection

### Importar Colección

```bash
# Crear archivo: Banking_System.postman_collection.json
{
  "info": {
    "name": "Banking System",
    "description": "API Collection for Banking System"
  },
  "item": [
    {
      "name": "Config Server",
      "item": [
        {
          "name": "Welcome",
          "request": {
            "method": "GET",
            "url": "http://localhost:8888/"
          }
        },
        {
          "name": "Health",
          "request": {
            "method": "GET",
            "url": "http://localhost:8888/health"
          }
        }
      ]
    },
    {
      "name": "API Gateway",
      "item": [
        {
          "name": "Welcome",
          "request": {
            "method": "GET",
            "url": "http://localhost:8080/"
          }
        },
        {
          "name": "Routes",
          "request": {
            "method": "GET",
            "url": "http://localhost:8080/routes"
          }
        }
      ]
    }
  ]
}
```

### En Postman
1. Abrir Postman
2. File → Import
3. Seleccionar archivo JSON
4. Ejecutar requests

---

## ✨ Pruebas de MongoDB Reactivo

### Verificar Repositories Creados

```bash
# Compilar proyecto (incluye validación de clases)
mvn clean compile

# Verifica:
# ✅ ClientRepositoryReactive compilada
# ✅ AccountRepositoryReactive compilada
# ✅ TransactionRepositoryReactive compilada
# ✅ CreditRepositoryReactive compilada
```

### Buscar Métodos Reactivos

```bash
# Client Service
find client-service/src -name "*RepositoryReactive*"
# Resultado: ClientRepositoryReactive.java ✅

# Product Service
find product-service/src -name "*RepositoryReactive*"
# Resultado:
# - AccountRepositoryReactive.java ✅
# - TransactionRepositoryReactive.java ✅
# - CreditRepositoryReactive.java ✅
```

---

## 📈 Performance Test (Opcional)

### Test de Carga Simple

```bash
# Instalar Apache Bench (Windows)
# https://httpd.apache.org/download.cgi

# Test: 100 requests, 10 concurrentes
ab -n 100 -c 10 http://localhost:8080/

# Resultado esperado:
# Requests per second: 50+
# Mean time per request: <200ms
```

---

## 🎯 Resumen de Ejecución

### Antes (Con Errores)
```
GET http://localhost:8888/
→ 404 Not Found
→ Whitelabel Error Page

GET http://localhost:8080/
→ 404 Not Found
→ error view not configured
```

### Después (Sin Errores)
```
GET http://localhost:8888/
→ 200 OK
→ JSON response

GET http://localhost:8080/
→ 200 OK
→ JSON response (Reactive Mono)
```

---

## 📋 Checklist Final

- [ ] Compilación exitosa: `mvn clean install -DskipTests` ✅
- [ ] Config Server (8888) sin errores 404 ✅
- [ ] API Gateway (8080) sin errores 404 ✅
- [ ] MongoDB reactivo implementado ✅
- [ ] Todos los endpoints funcionando ✅
- [ ] Logs correctos en consola ✅
- [ ] Tests pasando ✅

---

## 🚀 Siguiente Paso

Una vez todo esté compilado y corriendo:

1. Revisar documentación en `docs/`
2. Explorar Swagger UI
3. Probar APIs con Postman
4. Revisar logs en tiempo real
5. Proceder a Parte II del Bootcamp

---

**Documentación Versión**: 1.0  
**Última actualización**: 28 de Abril de 2026  
**Bootcamp NTT Data Challenge**

