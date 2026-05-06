# 📊 Diagramas UML - Banking System

## 1. Diagrama de Arquitectura del Sistema

```
┌─────────────────────────────────────────────────────────────────────┐
│                         API Gateway (8080)                          │
│                    (Spring Cloud Gateway)                           │
└┬─────────────────────────────────────────────────────────────────────┘
 │
 ├──────────────┬───────────────────┬────────────────┐
 │              │                   │                │
 ▼              ▼                   ▼                ▼
┌────────────────────┐   ┌────────────────────┐   ┌──────────────────┐
│ Config Server      │   │ Eureka Server      │   │ MongoDB          │
│ (8888)             │   │ (8761)             │   │ (27017)          │
│ Spring Cloud       │   │ Service Discovery  │   │ NoSQL Database   │
│ Config             │   │ (Service Registry) │   │                  │
└────────────────────┘   └────────────────────┘   └──────────────────┘
         ▲                       ▲                          ▲
         │                       │                          │
    ┌────┴────────────────┬──────┴───────────┬─────────────┴────┐
    │                     │                  │                  │
    ▼                     ▼                  ▼                  ▼
┌─────────────────┐ ┌──────────────┐ ┌─────────────────┐ ┌─────────┐
│ Client Service  │ │ Product      │ │ (Reserved for   │ │  REST  │
│ (8081)          │ │ Service      │ │ Future Services)│ │  APIs  │
│ - Gestión       │ │ (8082)       │ │                 │ │        │
│   Clientes      │ │ - Gestión    │ │                 │ │        │
│ - Validaciones  │ │   Cuentas    │ │                 │ │        │
│ - Persistencia  │ │ - Gestión    │ │                 │ │        │
│   MongoDB       │ │   Créditos   │ │                 │ │        │
│                 │ │ - Gestión    │ │                 │ │        │
│                 │ │   Transacciones │                 │ │        │
└─────────────────┘ └──────────────┘ └─────────────────┘ └─────────┘
```

---

## 2. Diagrama de Entidades (Entity-Relationship)

```
┌──────────────────────┐
│       CLIENT         │
├──────────────────────┤
│ String id (PK)       │
│ String documentType  │
│ String documentNum   │
│ String clientType    │◄──────┐ (PERSONAL/EMPRESARIAL)
│ String profile       │       │
│ String name          │       │
│ String email         │       │
│ String phone         │       │
└──────────────────────┘       │
        │                      │
        │ 1 ──────────── 0..* │
        ▼                      │
┌──────────────────────────┐   │
│      ACCOUNT             │   │
├──────────────────────────┤   │
│ String id (PK)           │   │
│ String clientId (FK)─────┘   │
│ String clientType            │ (Validación contra tipo cliente)
│ String accountType           │ (SAVINGS/CURRENT/FIXED_TERM)
│ BigDecimal balance           │
│ BigDecimal minimumAmount     │
│ Integer maxMonthlyMovements  │
│ BigDecimal maintenanceFee    │
│ LocalDate withdrawalDay      │ (Para FIXED_TERM)
│ LocalDateTime createdDate    │
└──────────────────────────┘
        │
        │ 1 ──────────── 0..*
        ▼
┌──────────────────────────┐
│    TRANSACTION           │
├──────────────────────────┤
│ String id (PK)           │
│ String productId (FK)    │ (Referencia a ACCOUNT o CREDIT)
│ String productType       │ (ACCOUNT/CREDIT)
│ String transactionType   │ (DEPOSIT/WITHDRAWAL/PAYMENT/CHARGE)
│ BigDecimal amount        │
│ LocalDateTime date       │
│ String description       │
└──────────────────────────┘

        ▲
        │ 1 ──────────── 0..*
        │
┌──────────────────────────┐
│      CREDIT              │
├──────────────────────────┤
│ String id (PK)           │
│ String clientId (FK)     │
│ String creditType        │ (PERSONAL/BUSINESS/CREDIT_CARD)
│ BigDecimal amount        │
│ BigDecimal interestRate  │
│ Integer termMonths       │
│ BigDecimal outstanding   │
│ BigDecimal creditLimit   │ (Para CREDIT_CARD)
└──────────────────────────┘
```

---

## 3. Diagrama de Secuencia - Creación de Cliente

```
Cliente         Gateway          ClientService     Repository    MongoDB
  │                │                  │               │             │
  │──POST /clients─│                  │               │             │
  │                │                  │               │             │
  │                │──Crear Cliente──>│               │             │
  │                │                  │               │             │
  │                │                  │──Validar──────>│             │
  │                │                  │  Datos         │             │
  │                │                  │<──OK───────────│             │
  │                │                  │               │             │
  │                │                  │──Save─────────────────>│     │
  │                │                  │               │        │     │
  │                │                  │<──Guardado─────────────│     │
  │                │<──Cliente Creado──│               │        │     │
  │<──201 Created──│                  │               │        │     │
  │ + Body          │                  │               │        │     │
```

---

## 4. Diagrama de Secuencia - Creación de Cuenta (dengan Validaciones)

```
Cliente         Gateway          AccountService    ClientService    Repository
  │                │                  │               │               │
  │─POST /accounts─│                  │               │               │
  │                │                  │               │               │
  │                │──Crear Cuenta──>│               │               │
  │                │                  │               │               │
  │                │                  │──Validar Tipo Cuenta──>│       │
  │                │                  │               │ Retorna Cuentas│
  │                │                  │<──Cuentas Actuales─────│       │
  │                │                  │               │       │       │
  │                │                  │  (Validación: │       │       │
  │                │                  │   PERSONAL máx 1      │       │
  │                │                  │   SAVINGS o CURRENT)  │       │
  │                │                  │               │       │       │
  │                │                  │──Save────────────────────>│   │
  │                │                  │               │       │     │   │
  │                │<──Cuenta Creada───│               │       │     │   │
  │<──201 Created──│                  │               │       │     │   │
```

---

## 5. Diagrama de Secuencia - Transacción en Cuenta

```
Cliente         Gateway    TransactionService    AccountService    Repository
  │                │              │                   │              │
  │──POST /trans──│              │                   │              │
  │  action        │              │                   │              │
  │                │──Transaction──>│                 │              │
  │                │                │                 │              │
  │                │                │──Obtener Cuenta───────────>│   │
  │                │                │                 │         │    │
  │                │                │<────Datos Cuenta──────────│    │
  │                │                │                 │         │    │
  │                │    (Validaciones:)               │         │    │
  │                │    - Saldo suficiente            │         │    │
  │                │    - Límite movimientos (SAVINGS)│         │    │
  │                │    - Fecha de retiro (FIXED_TERM)│         │    │
  │                │                │                 │         │    │
  │                │                │────Update Saldo────────────>│   │
  │                │                │                 │         │    │
  │                │                │──Save Transaction────────────>  │
  │                │                │                 │         │    │
  │                │<──Transaction OK─│                 │         │    │
  │<──200 OK──────│                 │                 │         │    │
  │ + Balance       │                 │                 │         │    │
```

---

## 6. Diagrama de Secuencia - Creación de Crédito

```
Cliente         Gateway       CreditService        Repository      MongoDB
  │                │              │                  │               │
  │─POST /credits─│              │                  │               │
  │                │──Crear Crédito──>│              │               │
  │                │                  │              │               │
  │                │                  │──Validar────────────────>│   │
  │                │                  │ Tipo Crédito │        │  │   │
  │                │                  │<──Créditos Existentes──│   │  │
  │                │                  │ (PERSONAL máx 1)       │   │
  │                │                  │              │        │  │   │
  │                │                  │──Save────────────────────>   │
  │                │                  │              │        │     │   │
  │                │<──Crédito Creado──│              │        │     │   │
  │<──201 Created──│                  │              │        │     │   │
```

---

## 7. Diagrama de Clases - AccountService (Simplificado)

```
┌─────────────────────────────────────┐
│      <<Service>>                    │
│     AccountService                  │
├─────────────────────────────────────┤
│ - accountRepository: Repository     │
├─────────────────────────────────────┤
│ + createAccount(Account): Account   │ ◄─── Validaciones de negocio
│ + getAccountById(id): Account       │
│ + updateAccount(id, acc): Account   │
│ + deleteAccount(id): void           │
│ + getAccountsByClientId(id): List   │
│ + getAccountsByClientIdAndType(...) │
│ + countAccountsByTypeForClient(...) │
│ - validateAccountCreation(Account)  │
│ - validatePersonalAccountRules(...) │ ◄─── PERSONAL max 1 SAVINGS/CURRENT
│ - validateEmpresarialAccountRules(..)   ◄─── EMPRESARIAL sin SAVINGS/FIXED
└─────────────────────────────────────┘
         │
         │ uses
         ▼
┌─────────────────────────────────────┐
│  <<Repository>>                     │
│  AccountRepository                  │
├─────────────────────────────────────┤
│ + save(Account): Account            │
│ + findById(id): Optional<Account>   │
│ + findAll(): List<Account>          │
│ + deleteById(id): void              │
│ + findByClientId(id): List<Account> │
└─────────────────────────────────────┘
         │
         │ accesses
         ▼
┌─────────────────────────────────────┐
│    <<Entity>>                       │
│    Account                          │
├─────────────────────────────────────┤
│ - id: String                        │
│ - clientId: String                  │
│ - clientType: String                │
│ - accountType: String               │
│ - balance: BigDecimal               │
│ - minimumOpeningAmount: BigDecimal  │
│ - maxMonthlyMovements: Integer      │
│ - maintenanceFee: BigDecimal        │
│ - withdrawalDay: LocalDate          │
│ - currentMonthMovements: Integer    │
│ - lastMovementDate: LocalDateTime   │
└─────────────────────────────────────┘
```

---

## 8. Diagrama de Flujo - Validación de Cuenta Según Tipo Cliente

```
                      START: createAccount
                           │
                           ▼
                   ┌─────────────────┐
                   │ Validar Datos   │
                   │ Básicos         │
                   └────────┬────────┘
                            │
                            ▼
                   ┌─────────────────┐
                   │ ¿Client Type?   │
                   └────────┬────────┘
                            │
        ┌─────────────────────┼──────────────────────┐
        │                     │                      │
    PERSONAL           EMPRESARIAL              ERROR
        │                     │
        ▼                     ▼
   ┌──────────────┐    ┌──────────────┐
   │Validar:      │    │Validar:      │
   │- Max 1       │    │- Sin SAVINGS │
   │  SAVINGS     │    │- Sin FIXED   │
   │- Max 1       │    │- Múltiples   │
   │  CURRENT     │    │  CURRENT OK  │
   │- Múltiples   │    └──────┬───────┘
   │  FIXED_TERM  │           │
   └──────┬───────┘           │
          │                   │
          └───────┬───────────┘
                  │
                  ▼
          ┌──────────────┐
          │ Guardar en   │
          │ MongoDB      │
          └──────┬───────┘
                 │
                 ▼
            RETURN Account

```

---

## 9. Matriz de Compatibilidad - Tipos de Cliente vs Productos

### Cuentas Bancarias (Pasivos)

|          | PERSONAL | EMPRESARIAL |
|----------|----------|-------------|
| SAVINGS  | ✅ Max 1 | ❌ NO      |
| CURRENT  | ✅ Max 1 | ✅ Unlimited |
| FIXED_TERM | ✅ Unlimited | ❌ NO |

### Créditos (Activos)

|          | PERSONAL | EMPRESARIAL |
|----------|----------|-------------|
| PERSONAL | ✅ Max 1 | ❌ N/A     |
| BUSINESS | ❌ N/A   | ✅ Unlimited |
| CREDIT_CARD | ✅ Unlimited | ✅ Unlimited |

---

## 10. Diagrama de Transacciones Permitidas

```
┌────────────────────┐
│   TRANSACTION      │
│    TYPES           │
└────────────────────┘
         │
         ├─────────────┬───────────┬──────────┐
         │             │           │          │
    DEPOSIT      WITHDRAWAL      PAYMENT    CHARGE
         │             │           │          │
         ▼             ▼           ▼          ▼
    ALLOWED FOR:  ALLOWED FOR:  ALLOWED FOR: ALLOWED FOR:
    - ACCOUNT     - ACCOUNT     - CREDIT    - CREDIT_CARD
    - CREDIT      - CREDIT      (PERSONAL)  (PERSONAL/
                                (Pago de    BUSINESS)
                               Cuota)
                               
    CONSTRAINTS:
    ┌──────────────────────────────────┐
    │ SAVINGS Account:                 │
    │ - Max Monthly Withdrawals: N     │
    │ - Reset: Monthly                 │
    │                                  │
    │ CURRENT Account:                 │
    │ - Unlimited Transactions         │
    │ - Maintenance Fee Applied        │
    │                                  │
    │ FIXED_TERM Account:              │
    │ - Withdrawal only on Day D       │
    │ - Max 1 Withdrawal/Month         │
    └──────────────────────────────────┘
```

---

## 11. Diagrama de Estados - Cuenta

```
┌─────────────────┐
│     CREATED     │ (Cuenta recién creada)
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│     ACTIVE      │ (Cuenta activa con movimientos)
└────────┬────────┘
         │
    ┌────┴────┐
    │          │
    ▼          ▼
DEPOSIT   WITHDRAWAL
    │          │
    └────┬─────┘
         ▼
   ┌──────────────┐
   │ BALANCE      │ (Balance actualizado)
   │ UPDATED      │
   └───────┬──────┘
           │
           ▼
    ┌──────────────┐
    │   CLOSED     │ (Opcional: Cierre de cuenta)
    │   (Future)   │
    └──────────────┘
```

---

## 12. Instancias de Base de Datos

### MongoDB Collections

```
ChallengeNttData (Database)
│
├── clients
│   ├── _id: ObjectId
│   ├── documentType: String
│   ├── documentNumber: String (Índice único)
│   ├── clientType: String (PERSONAL/EMPRESARIAL)
│   ├── profile: String (VIP, PYME, etc)
│   ├── name: String
│   ├── email: String
│   └── phone: String
│
├── accounts
│   ├── _id: ObjectId
│   ├── clientId: String (FK a clients)
│   ├── clientType: String
│   ├── accountType: String (SAVINGS/CURRENT/FIXED_TERM)
│   ├── balance: Decimal128
│   ├── minimumOpeningAmount: Decimal128
│   ├── maxMonthlyMovements: Integer
│   ├── maintenanceFee: Decimal128
│   ├── withdrawalDay: Date
│   ├── currentMonthMovements: Integer
│   ├── lastMovementDate: Date
│   └── createdDate: Date
│
├── credits
│   ├── _id: ObjectId
│   ├── clientId: String (FK a clients)
│   ├── creditType: String (PERSONAL/BUSINESS/CREDIT_CARD)
│   ├── amount: Decimal128
│   ├── interestRate: Decimal128
│   ├── termMonths: Integer
│   ├── outstandingBalance: Decimal128
│   └── creditLimit: Decimal128
│
└── transactions
    ├── _id: ObjectId
    ├── productId: String (FK a accounts o credits)
    ├── productType: String (ACCOUNT/CREDIT)
    ├── transactionType: String (DEPOSIT/WITHDRAWAL/PAYMENT/CHARGE)
    ├── amount: Decimal128
    ├── date: Date
    └── description: String
```

---

## 13. Instrucciones para Crear Diagramas en Draw.io

### Crear Diagrama de Arquitectura:
1. Ir a https://draw.io (o use la app local)
2. Crear nuevo documento: `Banking-System-Architecture.drawio`
3. Usar shapes:
   - **Rectángulos** para servicios
   - **Cilindros** para bases de datos
   - **Flechas** para comunicación
4. Código de colores:
   - 🔵 Servicios: Azul
   - 🔴 Bases de datos: Rojo
   - 🟢 Pasarela: Verde

### Crear Diagrama ER:
1. Nuevo documento: `Banking-System-ER.drawio`
2. Usar notación Crow's Foot:
   - Líneas sólidas = relaciones obligatorias
   - Líneas punteadas = relaciones opcionales
3. Especificar cardinalidad (1..*, 1..1, 0..*)

### Crear Diagramas de Secuencia:
1. Nuevo documento: `Banking-System-Sequences.drawio`
2. Usar plantilla UML Sequence
3. Actores: Cliente, Gateway, Services, Repository, MongoDB

---

## 14. Referencias de Validaciones de Negocio

### Validaciones Críticas Implementadas ✅

```java
// 1. PERSONAL CLIENT - ACCOUNT RESTRICTIONS
if (clientType == "PERSONAL") {
    - Max 1 SAVINGS account
    - Max 1 CURRENT account
    - Unlimited FIXED_TERM accounts
}

// 2. EMPRESARIAL CLIENT - ACCOUNT RESTRICTIONS
if (clientType == "EMPRESARIAL") {
    - NO SAVINGS accounts
    - NO FIXED_TERM accounts
    - Unlimited CURRENT accounts
}

// 3. PERSONAL CLIENT - CREDIT RESTRICTIONS
if (creditType == "PERSONAL") {
    - Max 1 per PERSONAL client
}

// 4. TRANSACTION VALIDATIONS
if (transactionType == "WITHDRAWAL") {
    - Check balance >= amount
    - Check monthly movement limit (SAVINGS)
    - Check withdrawal day (FIXED_TERM)
}

// 5. ACCOUNT CONSTRAINTS
SAVINGS:
    - Limited withdrawals per month
    - No maintenance fee
    - Monthly counter resets

CURRENT:
    - Unlimited transactions
    - Maintenance fee applied
    - No transaction limits

FIXED_TERM:
    - Single withdrawal/deposit per month
    - Only on specific day
    - No maintenance fee
```

---

**Última actualización**: 28/04/2026
**Versión**: 1.0
**Estado**: Completo para Parte I del Bootcamp

