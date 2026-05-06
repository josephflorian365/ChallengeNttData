# Banking System - UML Diagrams Specification

This document provides the UML diagram specifications for the NTT Data Banking System. These diagrams should be created in draw.io (https://app.diagrams.net).

## 1. Architecture Diagram

**Scope:** Overall system architecture showing all microservices and their interactions

**Components:**
- Config Server (Port 8888)
- Eureka Server (Port 8761) 
- Client Service (Port 8081)
- Product Service (Port 8082)
- API Gateway (Port 8080)
- MongoDB Database

**Connections:**
- Client Service → MongoDB (clientdb)
- Product Service → MongoDB (productdb)
- Client Service → Eureka Server (registration)
- Product Service → Eureka Server (registration)
- API Gateway → Client Service (routing)
- API Gateway → Product Service (routing)
- All Services → Config Server (configuration)

**Notes:**
- Use component diagram style
- Show data flow with arrows
- Highlight external services (MongoDB, Eureka)

---

## 2. Entity Relationship Diagram (ER Diagram)

**Entities:**

### Client
- id (PK)
- documentType
- documentNumber (UNIQUE)
- clientType (PERSONAL | EMPRESARIAL)
- profile
- name
- email
- phone

### Account
- id (PK)
- clientId (FK → Client)
- clientType
- accountType (SAVINGS | CURRENT | FIXED_TERM)
- balance
- minimumOpeningAmount
- maxMonthlyMovements
- maintenanceFee
- withdrawalDay
- createdDate
- currentMonthMovements
- lastMovementDate

### Credit
- id (PK)
- clientId (FK → Client)
- creditType (PERSONAL | BUSINESS | CREDIT_CARD)
- amount
- interestRate
- termMonths
- outstandingBalance
- creditLimit

### Transaction
- id (PK)
- productId (FK → Account/Credit)
- productType (ACCOUNT | CREDIT)
- transactionType (DEPOSIT | WITHDRAWAL | PAYMENT | CHARGE)
- amount
- date
- description

**Relationships:**
- Client (1) ←→ (N) Account: One client can have many accounts
- Client (1) ←→ (N) Credit: One client can have many credits
- Account (1) ←→ (N) Transaction: One account can have many transactions
- Credit (1) ←→ (N) Transaction: One credit can have many transactions

**Constraints:**
- PERSONAL clients: Max 1 SAVINGS account, Max 1 CURRENT account
- EMPRESARIAL clients: No SAVINGS, no FIXED_TERM, unlimited CURRENT
- PERSONAL credits: Max 1 PERSONAL credit
- EMPRESARIAL credits: Unlimited credits

---

## 3. Sequence Diagram - Create Client

**Actors:** Client (User), API Gateway, Client Service, MongoDB

**Flow:**
1. Client sends POST /clients with client data
2. API Gateway routes request to Client Service
3. Client Service validates client data
4. Client Service checks for duplicate document number
5. Client Service saves to MongoDB
6. Return created client with ID

**Validation Steps:**
- Name required
- Document type required
- Document number unique
- Client type (PERSONAL | EMPRESARIAL)
- Email format valid
- Phone required
- Profile required

**Error Cases:**
- INVALID_NAME
- INVALID_DOCUMENT_TYPE
- DUPLICATE_DOCUMENT
- INVALID_CLIENT_TYPE
- INVALID_EMAIL
- INVALID_PHONE
- INVALID_PROFILE

---

## 4. Sequence Diagram - Create Account

**Actors:** Client (User), API Gateway, Product Service, MongoDB, Client Service

**Flow:**
1. Client sends POST /accounts with account data
2. API Gateway routes request to Product Service
3. Product Service validates account creation
4. Product Service fetches client information
5. Product Service validates business rules based on client type
6. Product Service saves account to MongoDB
7. Return created account with ID

**Validation Steps - PERSONAL Client:**
- Cannot have more than 1 SAVINGS account
- Cannot have more than 1 CURRENT account
- Unlimited FIXED_TERM accounts

**Validation Steps - EMPRESARIAL Client:**
- Cannot have SAVINGS accounts
- Cannot have FIXED_TERM accounts
- Unlimited CURRENT accounts

**Common Validations:**
- Account type required (SAVINGS | CURRENT | FIXED_TERM)
- Balance at least minimum opening amount
- Client type must be provided

**Error Cases:**
- INVALID_ACCOUNT_TYPE
- MAX_SAVINGS_ACCOUNTS_EXCEEDED
- MAX_CURRENT_ACCOUNTS_EXCEEDED
- INVALID_ACCOUNT_TYPE_FOR_BUSINESS
- INSUFFICIENT_OPENING_BALANCE
- ACCOUNT_NOT_FOUND

---

## 5. Sequence Diagram - Create Credit

**Actors:** Client (User), API Gateway, Product Service, MongoDB

**Flow:**
1. Client sends POST /credits with credit data
2. API Gateway routes request to Product Service
3. Product Service validates credit creation
4. Product Service checks existing credits for client
5. Product Service validates business rules
6. Product Service saves credit to MongoDB
7. Return created credit with ID

**Validation Steps:**
- Credit type required (PERSONAL | BUSINESS | CREDIT_CARD)
- Amount must be positive
- Interest rate cannot be negative
- Term months must be positive
- PERSONAL clients: Max 1 PERSONAL credit
- BUSINESS and CREDIT_CARD: Unlimited per client

**Error Cases:**
- INVALID_CREDIT_TYPE
- INVALID_CREDIT_AMOUNT
- INVALID_INTEREST_RATE
- INVALID_TERM_MONTHS
- MAX_PERSONAL_CREDITS_EXCEEDED
- CREDIT_NOT_FOUND

---

## 6. Sequence Diagram - Create Transaction

**Actors:** Client (User), API Gateway, Product Service, MongoDB

**Flow:**
1. Client sends POST /transactions with transaction data
2. API Gateway routes request to Product Service
3. Product Service validates transaction
4. Product Service fetches account details
5. Product Service validates against account type rules
6. Product Service validates balance for withdrawals
7. Product Service checks monthly movement limits
8. Product Service checks fixed-term withdrawal dates
9. Product Service saves transaction to MongoDB
10. Return created transaction with ID

**Validation Steps by Account Type:**

**SAVINGS Account:**
- Check monthly movement limit
- Validate balance for withdrawals
- No maintenance fee

**CURRENT Account:**
- Unlimited movements
- Has maintenance fee
- Validate balance for withdrawals

**FIXED_TERM Account:**
- Only withdrawal/deposit on specific day
- No movement limits
- Date validation required

**Transaction Types:**
- DEPOSIT: Add funds
- WITHDRAWAL: Remove funds (validate balance)
- PAYMENT: Credit payment (credit products)
- CHARGE: Credit card charge (credit products)

**Error Cases:**
- INVALID_TRANSACTION_TYPE
- ACCOUNT_NOT_FOUND
- INVALID_AMOUNT
- INSUFFICIENT_BALANCE
- MAX_MONTHLY_MOVEMENTS_EXCEEDED
- INVALID_WITHDRAWAL_DATE
- INVALID_TRANSACTION_FOR_ACCOUNT_TYPE
- TRANSACTION_NOT_FOUND

---

## 7. Class Diagram - Core Domain Model

**Package:** com.nttdata

**Classes:**

### Client
```
- id: String
- documentType: String
- documentNumber: String
- clientType: String
- profile: String
- name: String
- email: String
- phone: String
+ getters/setters
```

### Account
```
- id: String
- clientId: String
- clientType: String
- accountType: String
- balance: BigDecimal
- minimumOpeningAmount: BigDecimal
- maxMonthlyMovements: Integer
- maintenanceFee: BigDecimal
- withdrawalDay: LocalDate
- createdDate: LocalDateTime
- currentMonthMovements: Integer
- lastMovementDate: LocalDateTime
+ getters/setters
```

### Credit
```
- id: String
- clientId: String
- creditType: String
- amount: BigDecimal
- interestRate: BigDecimal
- termMonths: Integer
- outstandingBalance: BigDecimal
- creditLimit: BigDecimal
+ getters/setters
```

### Transaction
```
- id: String
- productId: String
- productType: String
- transactionType: String
- amount: BigDecimal
- date: LocalDateTime
- description: String
+ getters/setters
```

### Exception Classes
- BusinessException (base exception for business rule violations)

---

## 8. Use Case Diagram

**Actors:** Bank Client, Bank Administrator

**Use Cases:**

**Client Management:**
- UC-01: Create Client
- UC-02: View Client Details
- UC-03: Update Client Information
- UC-04: Delete Client
- UC-05: Search Clients by Type

**Account Management:**
- UC-06: Create Account
- UC-07: View Account Details
- UC-08: Update Account
- UC-09: Close Account
- UC-10: View Account Balance

**Credit Management:**
- UC-11: Create Credit
- UC-12: View Credit Details
- UC-13: Update Credit
- UC-14: Pay Credit
- UC-15: View Outstanding Balance

**Transaction Management:**
- UC-16: Make Deposit
- UC-17: Make Withdrawal
- UC-18: View Transaction History
- UC-19: View Monthly Statements

---

## Implementation Notes

1. **Drawing Tool:** Use draw.io (https://app.diagrams.net/)
2. **Export Format:** Export as PNG for documentation
3. **Versioning:** Include diagrams in git repository
4. **Location:** Create `/docs/diagrams/` directory
5. **Naming Convention:** Use kebab-case for file names
   - `architecture-diagram.png`
   - `entity-relationship-diagram.png`
   - `sequence-create-client.png`
   - etc.

---

## Color Conventions

- **Microservices:** Blue
- **Databases:** Green
- **External Services:** Orange
- **Gateway/Router:** Purple
- **Data Models:** Yellow
- **Exceptions:** Red

---

**Last Updated:** 2026-04-26

