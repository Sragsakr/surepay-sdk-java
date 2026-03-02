# Tasks: Comprehensive Unit Tests with Logging for SurePay Flutter Package

**Input**: Design documents from `specs/002-surepay-unit-tests/`  
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/, quickstart.md

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently. Tests are the primary deliverable (feature is "write all unit test").

**Path conventions**: Package root is `surepay_flutter/`; tests under `surepay_flutter/test/` (and `test/unit/` per plan).

---

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: US1–US4 for user-story phases; no label for Setup, Foundational, or Polish
- All tasks include exact file or directory paths where applicable

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Add test and coverage tooling so the suite can run with visible output and meet the 80% coverage target.

- [x] T001 Add `coverage` dev dependency for line coverage and lcov in `surepay_flutter/pubspec.yaml`
- [x] T002 [P] Add `mocktail` (or `mockito`) dev dependency for transport/client mocks in `surepay_flutter/pubspec.yaml`
- [x] T003 Create `test/unit/` directory under `surepay_flutter/test/` per plan structure

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Test infrastructure that other tasks depend on — runner output behavior and fake transport for client tests.

**Independent Test**: Run `flutter test -r expanded` from `surepay_flutter/` and see at least one test line; test helper usable from client tests.

- [x] T004 Create fake or mock Transport (or test double) so client/connection tests run without real Socket in `surepay_flutter/test/helpers/fake_transport.dart` or `surepay_flutter/test/fakes/`
- [x] T005 [P] Ensure existing tests use descriptive `test('...')` names and run passes with `flutter test -r expanded` in `surepay_flutter/test/surepay_flutter_test.dart`

---

## Phase 3: User Story 1 – Run Full Test Suite and See Every Test in Logs (Priority: P1) – MVP

**Goal**: Running the test suite produces output where every test case is visible (per-test entry and pass/fail/skipped summary).

**Independent Test**: Run `flutter test -r expanded` from `surepay_flutter/`; confirm each test appears as an identifiable line and summary shows pass/fail (and skipped if any).

- [x] T006 [US1] Add script or documented command to run `flutter test -r expanded` (e.g. in `surepay_flutter/README.md` or `surepay_flutter/pubspec.yaml` scripts section)
- [x] T007 [US1] Verify run output: run `flutter test -r expanded` from `surepay_flutter/` and confirm every test has an identifiable log entry and summary in terminal output
- [x] T008 [US1] Document that skipped tests must use `skip: 'reason'` so run output shows skipped count and identification in `specs/002-surepay-unit-tests/quickstart.md` or `surepay_flutter/README.md`

**Checkpoint**: User Story 1 complete — full run shows every test in logs with summary.

---

## Phase 4: User Story 2 – Unit Tests Cover All Public Behaviors and Outcomes (Priority: P1)

**Goal**: Unit tests exist for all public behavior areas: errors, client, transactions, reconciliation, terminal info, validation, protocol.

**Independent Test**: Run `flutter test -r expanded` from `surepay_flutter/`; confirm tests run for errors, client, validation, protocol, transactions, reconciliation, terminal info (at least one test per area).

- [x] T009 [P] [US2] Implement error tests: SurePayError.fromCode known/unknown codes, SurePayPosError/SurePayIntegrationError in `surepay_flutter/test/unit/error_test.dart`
- [x] T010 [P] [US2] Implement client tests: SurePayClient constructor (host, port, timeout), connect/disconnect using fake transport in `surepay_flutter/test/unit/client_test.dart`
- [x] T011 [P] [US2] Implement validation tests: RequestValidator validateAmount, validateClientReference, validateReferenceNo, validateDate, validatePassword, validateAuthCode (valid and invalid) in `surepay_flutter/test/unit/validation_test.dart`
- [x] T012 [P] [US2] Implement protocol tests: Frame build/parse, ResponseParser parseTransactionResponse, parseReconciliationResponse, parseTerminalInfoResponse in `surepay_flutter/test/unit/protocol_test.dart`
- [x] T013 [US2] Implement transaction tests: parseTransactionResponse success/failure, performPurchase validation path with mock in `surepay_flutter/test/unit/transaction_test.dart`
- [x] T014 [US2] Implement reconciliation tests: parseReconciliationResponse success/failure in `surepay_flutter/test/unit/reconciliation_test.dart`
- [x] T015 [US2] Implement terminal info tests: parseTerminalInfoResponse in `surepay_flutter/test/unit/terminal_info_test.dart`

**Checkpoint**: User Story 2 complete — all public behavior areas have at least one test.

---

## Phase 5: User Story 3 – Test Output Suitable for CI and Local Debugging (Priority: P2)

**Goal**: Same observable information (per-test visibility, pass/fail/skipped summary) available in CI and local runs; failure output includes test name and reason.

**Independent Test**: Run in terminal and (if available) headless/CI; confirm summary and per-test info present; force one failure and confirm logs show which test failed and why.

- [x] T016 [US3] Add CI workflow or script that runs `flutter test -r expanded` or `-r json` and captures summary (e.g. `.github/workflows/test.yml` or document in `specs/002-surepay-unit-tests/quickstart.md`)
- [x] T017 [US3] Verify failure output: run `flutter test -r expanded` with a failing test and confirm output shows failing test name and assertion/exception detail in `surepay_flutter/test/`

**Checkpoint**: User Story 3 complete — CI and local both expose same information; failures are identifiable.

---

## Phase 6: User Story 4 – Edge Cases and Failure Paths Are Tested (Priority: P2)

**Goal**: Tests exist for malformed data, timeouts/connection failures (simulated), and unknown/boundary error codes.

**Independent Test**: Run suite and confirm edge-case tests run and appear in output (malformed payload, timeout/simulated connection failure, unknown/boundary error codes).

- [x] T018 [P] [US4] Add malformed/edge payload tests (e.g. empty, truncated, invalid format) in `surepay_flutter/test/unit/protocol_test.dart` or `surepay_flutter/test/unit/edge_test.dart`
- [x] T019 [P] [US4] Add timeout/connection-failure simulation tests using fake transport in `surepay_flutter/test/unit/client_test.dart`
- [x] T020 [P] [US4] Add unknown and boundary error code tests (e.g. codes outside known ranges, one per category) in `surepay_flutter/test/unit/error_test.dart`

**Checkpoint**: User Story 4 complete — edge and failure paths have at least one test each where applicable.

---

## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: Enforce 80% line coverage, document run/coverage/CI, and validate quickstart.

- [x] T021 Add 80% line-coverage threshold: script or dlcov step that fails if `lib/` coverage &lt; 80% (e.g. `surepay_flutter/script/check_coverage.sh` or document in `surepay_flutter/README.md`)
- [x] T022 Run `flutter test --coverage` from `surepay_flutter/` and add/fix tests until lib/ line coverage ≥80%
- [x] T023 [P] Update `specs/002-surepay-unit-tests/quickstart.md` or `surepay_flutter/README.md` with run instructions, coverage commands, and CI notes
- [x] T024 Run quickstart validation: execute all steps in `specs/002-surepay-unit-tests/quickstart.md` and confirm they pass

---

## Dependencies & Execution Order

### Phase dependencies

- **Phase 1 (Setup)**: No dependencies — start immediately.
- **Phase 2 (Foundational)**: Depends on Phase 1 (pubspec, directory, existing test file).
- **Phase 3 (US1)**: Depends on Phase 2 — need at least one test and runner behavior.
- **Phase 4 (US2)**: Depends on Phase 2 (fake transport for client tests); can overlap with US1 once T005 done.
- **Phase 5 (US3)**: Depends on Phases 3–4 (suite runs and has multiple tests).
- **Phase 6 (US4)**: Depends on Phase 4 (protocol/error/client tests exist to extend).
- **Phase 7 (Polish)**: Depends on Phases 3–6 (full suite and coverage).

### User story completion order

- **US1 (P1)**: After Foundational — first to complete for "see every test in logs" MVP.
- **US2 (P1)**: After Foundational — can proceed in parallel with US1 tasks that are doc/script only.
- **US3 (P2)**: After US1/US2 — CI and failure output verification.
- **US4 (P2)**: After US2 — extend error, protocol, client tests with edge cases.
- **Polish**: After all US1–US4 — coverage threshold and docs.

### Within each user story

- US1: Script/docs then verify output.
- US2: Error, validation, protocol tests [P] first; then client, transaction, reconciliation, terminal_info (some depend on fakes).
- US4: Add to existing test files or new edge file; all [P] within phase.

### Parallel opportunities

- **Phase 1**: T002 [P] with T001/T003.
- **Phase 2**: T005 [P] with T004.
- **Phase 4**: T009, T010, T011, T012 [P] in parallel; T013–T015 after or in parallel with each other where files differ.
- **Phase 6**: T018, T019, T020 [P] in parallel.
- **Phase 7**: T023 [P] with T021/T022.
- Different user stories can be worked in parallel after Foundational (e.g. US1 docs + US2 test files).

---

## Parallel example: User Story 2

```bash
# Implement these test files in parallel (different files):
Task T009: surepay_flutter/test/unit/error_test.dart
Task T010: surepay_flutter/test/unit/client_test.dart
Task T011: surepay_flutter/test/unit/validation_test.dart
Task T012: surepay_flutter/test/unit/protocol_test.dart
```

---

## Implementation strategy

### MVP first (User Story 1)

1. Complete Phase 1: Setup (T001–T003).
2. Complete Phase 2: Foundational (T004–T005).
3. Complete Phase 3: User Story 1 (T006–T008).
4. **Stop and validate**: Run `flutter test -r expanded` and confirm every test visible and summary present.
5. Optionally demo or hand off to CI.

### Incremental delivery

1. Setup + Foundational → suite runs with visible output and fakes available.
2. Add US1 (script/docs + verify) → "see every test in logs" done.
3. Add US2 (all area tests) → full behavior coverage.
4. Add US3 (CI + failure output) → CI/local parity.
5. Add US4 (edge tests) → edge/failure paths covered.
6. Polish (coverage threshold, docs, quickstart) → spec complete.

### Parallel team strategy

- After Foundational: one person on US1 (docs/scripts), one on US2 (test files T009–T012 in parallel).
- Then US2 T013–T015; US3 and US4 can start once enough US2 tests exist.
- Polish (T021–T024) after all stories.

---

## Notes

- [P] = different files, no shared dependencies.
- [USn] maps task to spec user story for traceability.
- Each user story is independently testable per spec.
- Use `skip: 'reason'` for any skipped test so FR-002/SC-002 are met.
- Commit after each task or logical group.
- Stop at any checkpoint to validate that story's acceptance criteria.
