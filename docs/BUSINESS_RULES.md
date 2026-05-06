# Banking System - Business Rules and Constraints

## Overview of Business Rules Implementation

This document details all business rules and constraints implemented in the Banking System, organized by module.

---

## CLIENT SERVICE - Business Rules

### Client Type Validation
**Rule ID:** BR-CLIENT-001
- **Description:** Each client must have a valid type
- **Valid Types:** PERSONAL, EMPRESARIAL
- **Implementation:** ClientService.validateClientData()
- **Error Code:** INVALID_CLIENT_TYPE

### Unique Document Number
**Rule ID:** BR-CLIENT-002
- **Description:** No two clients can have the same document number
- **Implementation:** ClientService.createClient(), ClientService.updateClient()
- **Error Code:** DUPLICATE_DOCUMENT
- **Validation:** Query findByDocumentNumber() before save

### Required Client Fields
**Rule ID:** BR-CLIENT-003
- **Description:** Clients must have all required information
- **Required Fields:** 
  - name (String, not empty)
  - documentType (String, not empty)
  - documentNumber (String, not empty)
  - clientType (PERSONAL or EMPRESARIAL)
  - email (valid email format)
  - phone (String, not empty)
  - profile (String, not empty)
- **Implementation:** ClientService.validateClientData()
- **Error Codes:** 
  - INVALID_NAME
  - INVALID_DOCUMENT_TYPE
  - INVALID_DOCUMENT_NUMBER
  - INVALID_CLIENT_TYPE
  - INVALID_EMAIL
  - INVALID_PHONE
  - INVALID_PROFILE

### Email Format Validation
**Rule ID:** BR-CLIENT-004
- **Description:** Email must follow valid format
- **Pattern:** `^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$`
- **Implementation:** ClientService.validateClientData()
- **Error Code:** INVALID_EMAIL

---

## PRODUCT SERVICE - Account Management Rules

### Account Type Constraints by Client Type

#### PERSONAL Clients
**Rule ID:** BR-ACCOUNT-001a
- **SAVINGS Account:** Maximum 1 per PERSONAL client
  - Characteristics:
    - No maintenance fee
    - Limited monthly movements (configurable, usually 5-6)
    - Free transactions
  - Error Code:** MAX_SAVINGS_ACCOUNTS_EXCEEDED

**Rule ID:** BR-ACCOUNT-001b
- **CURRENT Account:** Maximum 1 per PERSONAL client
  - Characteristics:
    - Monthly maintenance fee
    - Unlimited movements
    - Transaction fees applicable
  - **Error Code:** MAX_CURRENT_ACCOUNTS_EXCEEDED

**Rule ID:** BR-ACCOUNT-001c
- **FIXED_TERM Account:** Unlimited per PERSONAL client
  - Characteristics:
    - No maintenance fee
    - Only 1 withdrawal/deposit per month on specific day
    - No transaction fees
  - **Error Code:** None (unlimited)

#### EMPRESARIAL Clients
**Rule ID:** BR-ACCOUNT-002a
- **Restriction:** Cannot have SAVINGS accounts
  - **Error Code:** INVALID_ACCOUNT_TYPE_FOR_BUSINESS

**Rule ID:** BR-ACCOUNT-002b
- **Restriction:** Cannot have FIXED_TERM accounts
  - **Error Code:** INVALID_ACCOUNT_TYPE_FOR_BUSINESS

**Rule ID:** BR-ACCOUNT-002c
- **CURRENT Accounts:** Unlimited per EMPRESARIAL client
  - Characteristics:
    - Monthly maintenance fee
    - Unlimited movements
    - Transaction fees applicable
    - Can have multiple signatories/account holders
  - **Error Code:** None (unlimited)

### General Account Rules

**Rule ID:** BR-ACCOUNT-003
- **Description:** Minimum opening amount must be satisfied
- **Validation:** account.balance >= account.minimumOpeningAmount
- **Error Code:** INSUFFICIENT_OPENING_BALANCE
- **Implementation:** AccountService.validateAccountCreation()

**Rule ID:** BR-ACCOUNT-004
- **Description:** Account must have valid type
- **Valid Types:** SAVINGS, CURRENT, FIXED_TERM
- **Error Code:** INVALID_ACCOUNT_TYPE
- **Implementation:** AccountService.validateAccountCreation()

**Rule ID:** BR-ACCOUNT-005
- **Description:** Client type must be stored with account for validation
- **Field:** Account.clientType
- **Purpose:** Enable offline validation without service-to-service call
- **Implementation:** Set when creating account, never update

### Account Tracking Fields

**Rule ID:** BR-ACCOUNT-006
- **Description:** Track monthly movements for SAVINGS accounts
- **Fields:**
  - currentMonthMovements: Counter of movements in current month
  - lastMovementDate: Date of last transaction
  - maxMonthlyMovements: Monthly limit
- **Reset Logic:** Counter resets when month changes
- **Implementation:** TransactionService.validateSavingsAccountMovements()

**Rule ID:** BR-ACCOUNT-007
- **Description:** Track account creation date for auditing
- **Field:** createdDate
- **Purpose:** Audit trail and business analysis
- **Immutable:** Cannot be updated after creation
- **Implementation:** Set in AccountService.createAccount()

---

## PRODUCT SERVICE - Credit Management Rules

### Credit Type Constraints by Client Type

#### PERSONAL Clients
**Rule ID:** BR-CREDIT-001a
- **PERSONAL Credit:** Maximum 1 per PERSONAL client
  - **Characteristics:**
    - Personal loans
    - Cannot exceed 1 active per client
    - Fixed interest rate
  - **Error Code:** MAX_PERSONAL_CREDITS_EXCEEDED

**Rule ID:** BR-CREDIT-001b
- **CREDIT_CARD:** Unlimited per PERSONAL client
  - **Characteristics:**
    - Revolving credit
    - Has credit limit
    - No quantity restriction
  - **Error Code:** None (unlimited)

**Rule ID:** BR-CREDIT-001c
- **BUSINESS Credit:** Not applicable to PERSONAL clients
  - Note: System doesn't restrict creation, but business logic should

#### EMPRESARIAL Clients
**Rule ID:** BR-CREDIT-002a
- **BUSINESS Credit:** Unlimited per EMPRESARIAL client
  - **Characteristics:**
    - Business loans
    - No quantity limit
    - Variable interest rates
  - **Error Code:** None (unlimited)

**Rule ID:** BR-CREDIT-002b
- **CREDIT_CARD:** Unlimited per EMPRESARIAL client
  - **Characteristics:**
    - Corporate credit cards
    - No quantity limit
  - **Error Code:** None (unlimited)

### General Credit Rules

**Rule ID:** BR-CREDIT-003
- **Description:** Credit amount must be positive
- **Validation:** credit.amount > 0
- **Error Code:** INVALID_CREDIT_AMOUNT
- **Implementation:** CreditService.validateCreditCreation()

**Rule ID:** BR-CREDIT-004
- **Description:** Interest rate cannot be negative
- **Validation:** credit.interestRate >= 0
- **Error Code:** INVALID_INTEREST_RATE
- **Implementation:** CreditService.validateCreditCreation()

**Rule ID:** BR-CREDIT-005
- **Description:** Term must be positive (in months)
- **Validation:** credit.termMonths > 0
- **Error Code:** INVALID_TERM_MONTHS
- **Implementation:** CreditService.validateCreditCreation()

**Rule ID:** BR-CREDIT-006
- **Description:** Credit type must be valid
- **Valid Types:** PERSONAL, BUSINESS, CREDIT_CARD
- **Error Code:** INVALID_CREDIT_TYPE
- **Implementation:** CreditService.validateCreditCreation()

---

## PRODUCT SERVICE - Transaction Management Rules

### Transaction Type Constraints by Account Type

#### SAVINGS Account Rules
**Rule ID:** BR-TRANSACTION-001a
- **Allowed Types:** DEPOSIT, WITHDRAWAL
- **Movement Limit:** Based on maxMonthlyMovements
- **Restriction:** Only WITHDRAWAL counts against limit
- **Deposits:** Unlimited, do not count against limit
- **Error Code:** MAX_MONTHLY_MOVEMENTS_EXCEEDED

**Rule ID:** BR-TRANSACTION-001b
- **Monthly Counter Reset:**
  - Logic: Check if lastMovementDate != current month
  - Action: Reset currentMonthMovements to 0
  - Implementation:** TransactionService.validateSavingsAccountMovements()

#### CURRENT Account Rules
**Rule ID:** BR-TRANSACTION-002a
- **Allowed Types:** DEPOSIT, WITHDRAWAL
- **Movement Limit:** Unlimited
- **Maintenance Fee:** Applied monthly (not per transaction)
- **Error Code:** None for movement limits

#### FIXED_TERM Account Rules
**Rule ID:** BR-TRANSACTION-003a
- **Allowed Types:** DEPOSIT, WITHDRAWAL
- **Withdrawal Restrictions:**
  - Only allowed on specific day of month
  - Field: withdrawalDay (LocalDate)
  - Check: today == withdrawalDay.getDayOfMonth()
- **Error Code:** INVALID_WITHDRAWAL_DATE
- **Implementation:** TransactionService.validateFixedTermMovement()

**Rule ID:** BR-TRANSACTION-003b
- **Deposits:** Allowed anytime
- **No Movement Limit:** Fixed-term has no monthly limits

#### Credit Product Rules
**Rule ID:** BR-TRANSACTION-004a
- **Allowed Types:** PAYMENT, CHARGE
- **PAYMENT:** Reduce outstandingBalance
- **CHARGE:** Increase outstandingBalance (usage)
- **Credit Limit:** Cannot exceed for CHARGE transactions
- **Error Code:** INVALID_TRANSACTION_FOR_ACCOUNT_TYPE

### General Transaction Rules

**Rule ID:** BR-TRANSACTION-005
- **Description:** Balance must be sufficient for withdrawals
- **Validation:** account.balance >= transaction.amount
- **Applicable To:** WITHDRAWAL, PAYMENT transactions
- **Error Code:** INSUFFICIENT_BALANCE
- **Implementation:** TransactionService.validateTransaction()

**Rule ID:** BR-TRANSACTION-006
- **Description:** Transaction amount must be positive
- **Validation:** transaction.amount > 0
- **Error Code:** INVALID_AMOUNT
- **Implementation:** TransactionService.validateTransaction()

**Rule ID:** BR-TRANSACTION-007
- **Description:** Transaction type must be valid
- **Valid Types:** DEPOSIT, WITHDRAWAL, PAYMENT, CHARGE
- **Error Code:** INVALID_TRANSACTION_TYPE
- **Implementation:** TransactionService.validateTransaction()

**Rule ID:** BR-TRANSACTION-008
- **Description:** Transaction must reference valid account/product
- **Validation:** Account/Credit must exist
- **Error Code:** ACCOUNT_NOT_FOUND / CREDIT_NOT_FOUND
- **Implementation:** TransactionService.validateTransaction()

**Rule ID:** BR-TRANSACTION-009
- **Description:** Transaction records must include timestamp
- **Field:** date (LocalDateTime.now())
- **Purpose:** Audit trail and business analysis
- **Immutable:** Cannot be updated after creation
- **Implementation:** Set in TransactionService.createTransaction()

---

## Exception Hierarchy

All business rule violations throw `BusinessException` with:
- `message`: User-friendly error message
- `errorCode`: System error code for client applications
- HTTP Status: 400 Bad Request
- Response Format: Standard error response with timestamp

### Exception Handler
- **Class:** GlobalExceptionHandler
- **Package:** com.nttdata.*.exception (both services)
- **Annotation:** @RestControllerAdvice
- **Methods:**
  - handleBusinessException()
  - handleGeneralException()
  - handleIllegalArgumentException()

---

## Logging Strategy

### Service Layer Logging

#### Log Levels by Operation Type

**INFO Level (Default):**
- Account creation: "Creating account for client: {} with type: {}"
- Account retrieval: "Retrieving accounts for client: {}"
- Credit creation: "Creating credit for client: {} with type: {}"
- Client creation: "Creating client: {} with document: {}"

**WARN Level (Violations/Suspicious):**
- Duplicate document creation attempt: "Attempted to create client with duplicate document: {}"
- Account type violations: "Personal client attempted to create second SAVINGS account"
- Credit limit violations: "Personal client attempted to create second PERSONAL credit: {}"
- Insufficient funds: "Insufficient funds for transaction on account: {}"
- Monthly limit exceeded: "Monthly movement limit exceeded for SAVINGS account: {}"
- Withdrawal date violations: "Withdrawal attempted on non-allowed day for FIXED_TERM account: {}"

**DEBUG Level (Details):**
- Validation steps: "Counting {} accounts for client: {}"
- Business rule checks: "Validating {} account rules for client: {}"

**ERROR Level (Failures):**
- Unexpected exceptions in GlobalExceptionHandler: "Unexpected error: "

---

## Configuration Properties

The following properties are externalized via Config Server:

### Application Properties (application.yml)

**Server:**
```yaml
server:
  port: 8081  # Client Service
  port: 8082  # Product Service
```

**Logging:**
```yaml
logging:
  level:
    com.nttdata: DEBUG
    org.springframework.cloud: DEBUG
```

**Database:**
```yaml
spring:
  data:
    mongodb:
      uri: mongodb://localhost:27017/clientdb
      uri: mongodb://localhost:27017/productdb
```

---

## Data Validation Rules Summary

### Input Validation Checklist

**Before Create/Update Operations:**
- [ ] Client Type valid (PERSONAL | EMPRESARIAL)
- [ ] Account Type valid (SAVINGS | CURRENT | FIXED_TERM)
- [ ] Credit Type valid (PERSONAL | BUSINESS | CREDIT_CARD)
- [ ] Transaction Type valid (DEPOSIT | WITHDRAWAL | PAYMENT | CHARGE)
- [ ] All required fields present and not empty
- [ ] Email format valid (if provided)
- [ ] Amount positive (for transactions/credits)
- [ ] No duplicate documents
- [ ] Sufficient balance for withdrawals
- [ ] Account type allowed for client type
- [ ] Credit limit not exceeded
- [ ] Monthly movement limit not exceeded
- [ ] Fixed-term withdrawal date valid

---

## Testing Recommendations

### Unit Test Coverage

1. **ClientService.validateClientData()**
   - Valid PERSONAL client
   - Valid EMPRESARIAL client
   - Missing required fields
   - Invalid email format
   - Duplicate document

2. **AccountService.validateAccountCreation()**
   - PERSONAL max 1 SAVINGS
   - PERSONAL max 1 CURRENT
   - EMPRESARIAL cannot have SAVINGS
   - EMPRESARIAL cannot have FIXED_TERM
   - Insufficient opening balance

3. **CreditService.validateCreditCreation()**
   - PERSONAL max 1 PERSONAL credit
   - Invalid credit amount
   - Invalid interest rate
   - Invalid term months

4. **TransactionService.validateTransaction()**
   - SAVINGS monthly movement limit
   - FIXED_TERM withdrawal date validation
   - Insufficient balance
   - Invalid transaction type
   - Account not found

### Integration Test Coverage

1. Create client → Create account → Create transaction flow
2. Account type restrictions per client type
3. Credit type restrictions per client type
4. Monthly counter reset logic
5. Fixed-term withdrawal date logic

---

**Document Version:** 1.0  
**Last Updated:** 2026-04-26  
**Status:** Complete for Phase 1 Implementation

