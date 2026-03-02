# Tasks: SurePay Flutter SDK and Example App

**Input**: Design documents from `specs/001-surepay-flutter-sdk/`  
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/

**Tests**: Not explicitly requested in the feature specification; no test tasks included. Add unit/integration tests in Polish phase or separately if desired.

**Organization**: Tasks grouped by user story to allow independent implementation and validation. Paths use `surepay_flutter/` as the Flutter project root (per plan.md).

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: User story (US1–US6) for story-phase tasks only
- Include exact file paths in descriptions

## Path Conventions

- **Package**: `surepay_flutter/packages/surepay_sdk/`
- **Example app**: `surepay_flutter/example/`
- **SDK lib**: `surepay_flutter/packages/surepay_sdk/lib/` and `lib/src/`

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Create Flutter package and example app structure

- [x] T001 Create directory structure surepay_flutter/packages/surepay_sdk/lib/src/{client,protocol,models,validation,logging} and surepay_flutter/example/lib per plan.md
- [x] T002 Create surepay_flutter/packages/surepay_sdk/pubspec.yaml with name surepay_sdk, SDK constraint, and no extra dependencies
- [x] T003 Create surepay_flutter/example/pubspec.yaml with Flutter SDK and path dependency on ../packages/surepay_sdk
- [x] T004 [P] Add analysis_options.yaml and ensure Dart 3 / Flutter SDK constraints in surepay_flutter/packages/surepay_sdk

---

## Phase 2: Foundational (Blocking Prerequisites) + User Story 1

**Purpose**: Protocol, errors, validation, transport, connection lifecycle. Delivers Connect to POS and Verify Connection (US1).

**⚠️ CRITICAL**: No later user story work can begin until this phase is complete.

- [x] T005 [P] Implement SurePayError and documented POS/integration error codes in surepay_flutter/packages/surepay_sdk/lib/src/models/surepay_error.dart
- [x] T006 [P] Implement STX/ETX frame builder and function ID constants in surepay_flutter/packages/surepay_sdk/lib/src/protocol/frame.dart
- [x] T007 [P] Implement parameter validation (amount 12 digits, clientRef ≤20, referenceNo 12, date DDMMYYYY 8, authCode 6, password 5) in surepay_flutter/packages/surepay_sdk/lib/src/validation/request_validator.dart
- [x] T008 Implement TCP transport: connect, send, receive with configurable timeout; close socket on send/receive failure or timeout in surepay_flutter/packages/surepay_sdk/lib/src/client/transport.dart
- [x] T009 [P] Implement optional verbose logging (masked only, no full PAN) in surepay_flutter/packages/surepay_sdk/lib/src/logging/verbose_logger.dart
- [x] T010 Implement SurePayClient connect(), disconnect(), single active connection (replace on new connect), and close on failure in surepay_flutter/packages/surepay_sdk/lib/src/client/surepay_client.dart
- [x] T011 Implement checkConnection() (function 0001) and reinitialize() (function 0007) in SurePayClient in surepay_flutter/packages/surepay_sdk/lib/src/client/surepay_client.dart
- [x] T012 Add CheckConnectionResult type and wire checkConnection response parsing in surepay_flutter/packages/surepay_sdk/lib/src/models/check_connection_result.dart and client

**Checkpoint**: US1 complete — connect, check connection, reinitialize; unreachable POS returns clear error; connection closes on failure.

---

## Phase 3: User Story 2 - Perform Purchase and Get Transaction Result (Priority: P1)

**Goal**: Purchase (0005), purchase with client reference (0006), and parsed transaction response with all documented fields.

**Independent Test**: Run example or integration: connect, performPurchase(amount), receive TransactionResult with status, maskedPan, schemeName, dateTime, authCode, responseCode, referenceNo, merchantId, amount, terminalId or error.

- [x] T013 [P] [US2] Create TransactionResponse (status, maskedPan, schemeName, dateTime, authCode, responseCode, referenceNo, merchantId, amount, terminalId) in surepay_flutter/packages/surepay_sdk/lib/src/models/transaction_response.dart
- [x] T014 [P] [US2] Create TransactionResult sealed type (Success(TransactionResponse) | Failure(SurePayError)) in surepay_flutter/packages/surepay_sdk/lib/src/models/transaction_result.dart
- [x] T015 [US2] Implement pipe-separated transaction response parser (strip STX/ETX, split on |) in surepay_flutter/packages/surepay_sdk/lib/src/protocol/response_parser.dart
- [x] T016 [US2] Implement performPurchase(String amount) sending 0005 and returning TransactionResult in SurePayClient in surepay_flutter/packages/surepay_sdk/lib/src/client/surepay_client.dart
- [x] T017 [US2] Implement performPurchaseWithClientReference(String amount, String clientReference) sending 0006 and returning TransactionResult in SurePayClient in surepay_flutter/packages/surepay_sdk/lib/src/client/surepay_client.dart

**Checkpoint**: US2 complete — purchase and purchase with client ref work; response parsed into TransactionResponse or error.

---

## Phase 4: User Story 3 - Refund, Reversal, and Get Last Transaction (Priority: P2)

**Goal**: Get last transaction (0002), reversal (0003), refund (0004, 0009, 0017, 0018) with validation and same transaction response format.

**Independent Test**: After a purchase, getLastTransaction() returns same-style response; performReversal() and performRefund(...) return TransactionResult; invalid refund params return integration error without sending.

- [x] T018 [US3] Implement getLastTransaction() sending 0002 and returning TransactionResult in surepay_flutter/packages/surepay_sdk/lib/src/client/surepay_client.dart
- [x] T019 [US3] Implement performReversal() sending 0003 and returning TransactionResult in surepay_flutter/packages/surepay_sdk/lib/src/client/surepay_client.dart
- [x] T020 [US3] Implement performRefund(amount, referenceNo, date) sending 0004 with validation and returning TransactionResult in surepay_flutter/packages/surepay_sdk/lib/src/client/surepay_client.dart
- [x] T021 [US3] Implement performRefundWithClientReference(amount, referenceNo, date, clientReference) sending 0009 in surepay_flutter/packages/surepay_sdk/lib/src/client/surepay_client.dart
- [x] T022 [US3] Implement performRefundWithPassword(amount, referenceNo, date, password) sending 0017 in surepay_flutter/packages/surepay_sdk/lib/src/client/surepay_client.dart
- [x] T023 [US3] Implement performRefundWithClientReferenceAndPassword(amount, referenceNo, date, clientReference, password) sending 0018 in surepay_flutter/packages/surepay_sdk/lib/src/client/surepay_client.dart

**Checkpoint**: US3 complete — get last transaction, reversal, and all refund variants implemented and validated.

---

## Phase 5: User Story 4 - Reconciliation, Terminal Info, and Reinitialization (Priority: P2)

**Goal**: Reconciliation (0008), terminal information (0010). Reinitialization already in Phase 2.

**Independent Test**: performReconciliation() returns matched/not-matched code and text; getTerminalInfo() returns modelName, terminalId, serialNumber, simMnc.

- [x] T024 [P] [US4] Create ReconciliationResult and TerminalInfo value types in surepay_flutter/packages/surepay_sdk/lib/src/models/reconciliation_result.dart and terminal_info.dart
- [x] T025 [US4] Implement reconciliation response parser (matchedCode, matchedText, notMatchedCode, notMatchedText) in surepay_flutter/packages/surepay_sdk/lib/src/protocol/response_parser.dart
- [x] T026 [US4] Implement terminal info response parser in surepay_flutter/packages/surepay_sdk/lib/src/protocol/response_parser.dart
- [x] T027 [US4] Implement performReconciliation() sending 0008 and returning ReconciliationResult in surepay_flutter/packages/surepay_sdk/lib/src/client/surepay_client.dart
- [x] T028 [US4] Implement getTerminalInfo() sending 0010 and returning TerminalInfo in surepay_flutter/packages/surepay_sdk/lib/src/client/surepay_client.dart

**Checkpoint**: US4 complete — reconciliation and terminal info available.

---

## Phase 6: User Story 5 - Authorization, Auth Void, Auth Extension, and Purchase Advice (Priority: P3)

**Goal**: Authorization (0011), authorization void (0012), authorization extension (0013), purchase advice partial (0014), full (0015).

**Independent Test**: Each operation sends correct function ID and params and returns TransactionResult with parsed response or error.

- [x] T029 [US5] Implement performAuthorization(String amount) sending 0011 in surepay_flutter/packages/surepay_sdk/lib/src/client/surepay_client.dart
- [x] T030 [US5] Implement performAuthorizationVoid(amount, referenceNo, date, authCode) sending 0012 in surepay_flutter/packages/surepay_sdk/lib/src/client/surepay_client.dart
- [x] T031 [US5] Implement performAuthorizationExtension(referenceNo, date, authCode) sending 0013 in surepay_flutter/packages/surepay_sdk/lib/src/client/surepay_client.dart
- [x] T032 [US5] Implement performPurchaseAdvicePartial(amount, referenceNo, date, authCode) sending 0014 in surepay_flutter/packages/surepay_sdk/lib/src/client/surepay_client.dart
- [x] T033 [US5] Implement performPurchaseAdviceFull(amount, referenceNo, date, authCode) sending 0015 in surepay_flutter/packages/surepay_sdk/lib/src/client/surepay_client.dart

**Checkpoint**: US5 complete — all authorization and purchase advice operations available.

---

## Phase 7: User Story 6 - Consume SDK as Package and Example App (Priority: P1)

**Goal**: Barrel export for consumers; example app demonstrating all operations with clear success/error display.

**Independent Test**: Add package via path dependency, connect, check connection, perform one purchase; run example app, configure host/port, execute connection check, purchase, refund, reversal, last transaction, reconciliation, terminal info, reinitialize, and auth/advice flows with visible results.

- [x] T034 [US6] Create barrel export surepay_flutter/packages/surepay_sdk/lib/surepay_sdk.dart exporting SurePayClient and all public types (TransactionResponse, TransactionResult, TerminalInfo, ReconciliationResult, SurePayError, CheckConnectionResult)
- [x] T035 [US6] Implement example app main and config screen (host, port, timeout, verbose) in surepay_flutter/example/lib/main.dart and lib/screens/config_screen.dart
- [x] T036 [US6] Implement example connect, check connection, and purchase screens in surepay_flutter/example/lib/screens/connection_screen.dart and purchase_screen.dart
- [x] T037 [US6] Implement example refund, reversal, and get last transaction screens in surepay_flutter/example/lib/screens/refund_screen.dart and reversal_screen.dart
- [x] T038 [US6] Implement example reconciliation and terminal info screens in surepay_flutter/example/lib/screens/reconciliation_screen.dart and terminal_info_screen.dart
- [x] T039 [US6] Implement example authorization and purchase advice screens (or combined advanced screen) in surepay_flutter/example/lib/screens/auth_advice_screen.dart
- [x] T040 [US6] Add README with usage, platform support (no web), and POS setup notes in surepay_flutter/packages/surepay_sdk/README.md

**Checkpoint**: US6 complete — package consumable via import; example app runs and demonstrates all operations.

---

## Phase 8: Polish & Cross-Cutting Concerns

**Purpose**: Documentation, validation, and cleanup across the feature.

- [x] T041 [P] Document platform support (Android, iOS, Windows, Linux, macOS; web not supported) and timeout/verbose in surepay_flutter/packages/surepay_sdk/README.md
- [x] T042 Run quickstart.md flow: add package dependency, connect, check connection, perform purchase in a minimal app or the example app
- [x] T043 Code cleanup and ensure no full PAN in logs or error messages; ensure connection close on failure is consistent across all client methods

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Setup)**: No dependencies — start first.
- **Phase 2 (Foundational + US1)**: Depends on Phase 1 — blocks all later user stories.
- **Phase 3 (US2)**: Depends on Phase 2 — needs client, protocol, validation, transport.
- **Phase 4 (US3)**: Depends on Phase 2 and 3 — reuses TransactionResult and client.
- **Phase 5 (US4)**: Depends on Phase 2 — reuses client and protocol; new response types.
- **Phase 6 (US5)**: Depends on Phase 2 and 3 — reuses client and TransactionResult.
- **Phase 7 (US6)**: Depends on Phases 2–6 — barrel export and example app use full API.
- **Phase 8 (Polish)**: Depends on Phase 7 — validate and document.

### User Story Dependencies

- **US1 (P1)**: Delivered in Phase 2; no dependency on other stories.
- **US2 (P1)**: Phase 3; depends on US1 (connection).
- **US3 (P2)**: Phase 4; depends on US1, US2 (client and transaction response).
- **US4 (P2)**: Phase 5; depends on US1 (client and protocol).
- **US5 (P3)**: Phase 6; depends on US1, US2 (client and transaction response).
- **US6 (P1)**: Phase 7; depends on US1–US5 (full API and example).

### Within Each Phase

- Models/value types before client methods that use them.
- Protocol/parser before client methods that parse responses.
- Client methods can be implemented in dependency order within the phase.

### Parallel Opportunities

- Phase 1: T004 can run in parallel with T001–T003 after structure exists.
- Phase 2: T005, T006, T007, T009 can run in parallel; T008, T010, T011, T012 are sequential or depend on earlier in phase.
- Phase 3: T013, T014 in parallel; then T015, T016, T017 sequential.
- Phase 5: T024 (both models) in parallel; then T025–T028.
- Phase 7: T034 (barrel) can be done after client is complete; T035–T039 can be parallelized by screen; T040 README in parallel with screens.
- Phase 8: T041 in parallel with T042, T043.

---

## Parallel Example: Phase 2 Foundational

```text
# Parallel (different files):
T005: SurePayError in lib/src/models/surepay_error.dart
T006: Frame builder in lib/src/protocol/frame.dart
T007: Request validator in lib/src/validation/request_validator.dart
T009: Verbose logger in lib/src/logging/verbose_logger.dart

# Then sequential:
T008: Transport (uses protocol)
T010–T012: SurePayClient (uses transport, protocol, models)
```

---

## Parallel Example: User Story 2

```text
# Parallel:
T013: TransactionResponse in lib/src/models/transaction_response.dart
T014: TransactionResult in lib/src/models/transaction_result.dart

# Then:
T015: Response parser (transaction)
T016: performPurchase
T017: performPurchaseWithClientReference
```

---

## Implementation Strategy

### MVP First (User Stories 1 + 2)

1. Complete Phase 1: Setup  
2. Complete Phase 2: Foundational + US1 (connect, check, reinitialize)  
3. Complete Phase 3: US2 (purchase, purchase with client ref)  
4. **STOP and VALIDATE**: Connect to POS, check connection, perform one purchase, see result  
5. Optionally add Phase 7 barrel + minimal example (config + connect + purchase) for demo

### Incremental Delivery

1. Phase 1 + 2 → Connection and check connection (US1)  
2. Phase 3 → Purchase flows (US2)  
3. Phase 4 → Refund, reversal, last transaction (US3)  
4. Phase 5 → Reconciliation, terminal info (US4)  
5. Phase 6 → Authorization and purchase advice (US5)  
6. Phase 7 → Package export and full example app (US6)  
7. Phase 8 → Polish and quickstart validation  

### Parallel Team Strategy

- One developer: Phases 1 → 2 → 3 → 4 → 5 → 6 → 7 → 8 in order.  
- Multiple developers: After Phase 2, one can do US2 (Phase 3), another US4 (Phase 5), another US5 (Phase 6); then merge and one does US3 (Phase 4) and US6 (Phase 7).

---

## Notes

- [P] tasks use different files and have no dependency on other in-progress tasks in the same phase.
- [USn] labels map tasks to user stories for traceability.
- Each user story phase is independently testable at its checkpoint.
- No test tasks were added; add unit/integration tests in Phase 8 or as a separate pass if required.
- Commit after each task or logical group; validate at checkpoints.
