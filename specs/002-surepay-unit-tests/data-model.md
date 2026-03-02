# Data Model: Unit Tests and Test Run Output

**Feature**: 002-surepay-unit-tests  
**Date**: 2026-03-02

This feature does not introduce new domain entities for application data; it defines the structure of the **test suite** and **test run output** that the spec requires, and references the **public API surface** of the SurePay package as the scope of coverage.

---

## 1. Test-suite entities (spec concepts)

### Test case

- **Description**: A single runnable scenario (one test function or one parameterized case) that asserts one or more expectations.
- **Attributes**: Name (or description string), body (test code), optional `skip` reason.
- **Visibility**: Must appear in test run output so that every executed scenario is identifiable (FR-001, SC-001).
- **Relationships**: Belongs to a test file; may cover one or more public API behaviors.

### Test run output

- **Description**: The log or console output produced when the test suite runs.
- **Required content** (FR-001, FR-002, SC-002):
  - An identifiable entry per test case that ran (e.g. test name or description).
  - Pass count and fail count.
  - When any tests are skipped: distinct skipped count and identification of each skipped test (by name or reason).
- **Format**: May differ between local and CI (SC-006); same information must be available in both.

### Public API surface (coverage scope)

- **Description**: The package’s exported types and operations that consumers rely on and that must be covered by tests (FR-003–FR-009, SC-003, SC-003b).
- **Scope**: Everything reachable from the package’s public entry (e.g. `package:surepay_sdk/surepay_sdk.dart`).
- **Coverage target**: At least 80% line coverage of public API code (FR-011, SC-003b).

---

## 2. Public API entities (existing package — targets of tests)

These are not new data models; they are the existing types that the test suite must cover.

### Errors

- **SurePayError**: Base; `code`, optional `message`; `fromCode(int)` maps codes to subtypes.
- **SurePayPosError**: POS/terminal errors (codes e.g. -1 to -59).
- **SurePayIntegrationError**: Integration/communication errors (codes e.g. -1000 to -1011).
- **Validation**: Known and unknown codes; boundary codes in each range.

### Client and connection

- **SurePayClient**: Constructor (`host`, `port`, `timeout`, `verbose`, `logSink`); `connect()`, `disconnect()`; connection lifecycle.
- **CheckConnectionResult**: Success or failure (with SurePayError); `checkConnection()`.

### Transactions

- **TransactionResult**: Success (with transaction data) or failure (SurePayError); methods such as `performPurchase`, `performReversal`, `getLastTransaction`, refunds, authorization, etc.
- **TransactionResponse** (and related parsing): Response parsing from payload strings.

### Reconciliation and terminal info

- **ReconciliationResult**: Success or failure; `performReconciliation()`.
- **TerminalInfo**: Result of `getTerminalInfo()`.

### Validation

- **RequestValidator**: `validateAmount`, `validateClientReference`, `validateReferenceNo`, `validateDate`, `validatePassword`, `validateAuthCode`; valid inputs accepted, invalid inputs produce expected error codes.

### Protocol

- **Frame building/parsing**: Frame construction (e.g. `FrameBuilder.build`), payload extraction (e.g. `FrameParser.extractPayload`); representative payloads.
- **ResponseParser**: `parseTransactionResponse`, `parseReconciliationResponse`, `parseTerminalInfoResponse`; success and failure payloads; malformed input handling.

---

## 3. State transitions (test run)

- **Not started** → **Running**: Test runner started; tests execute.
- **Running** → **Pass**: Test assertion(s) passed.
- **Running** → **Fail**: Test assertion(s) failed; output must include test name and reason (FR-010, SC-005).
- **Running** → **Skipped**: Test skipped (e.g. `skip: 'reason'`); output must include skipped count and identification (FR-002, SC-002).
- **Running** → **Complete**: All tests finished; summary (total, passed, failed, skipped) present in output.

---

## 4. Validation rules (from spec)

- Every test case that runs has an identifiable log entry (FR-001).
- Run output reports pass count, fail count, and (when applicable) skipped count and list (FR-002).
- On failure, output includes enough information to identify the test and reason within one minute (FR-010, SC-005).
- Public API has ≥80% line coverage and at least one test per behavior area (FR-011, SC-003, SC-003b).
