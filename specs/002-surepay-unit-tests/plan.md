# Implementation Plan: Comprehensive Unit Tests with Logging for SurePay Flutter Package

**Branch**: `002-surepay-unit-tests` | **Date**: 2026-03-02 | **Spec**: [spec.md](./spec.md)  
**Input**: Feature specification from `specs/002-surepay-unit-tests/spec.md`

**Note**: This template is filled in by the `/speckit.plan` command. See `.specify/templates/plan-template.md` for the execution workflow.

## Summary

Add a full unit test suite for the SurePay Flutter package so that (1) every test case is visible in run output (per-test identification, pass/fail/skipped summary), (2) all public behavior areas are covered with at least one test each, (3) the public API meets at least 80% line coverage, and (4) edge and failure paths are tested. Use `flutter_test` with expanded or machine-readable reporters for observability, the Dart `coverage` package (and optional threshold tooling) for line coverage, and mocks/fakes for connection and protocol so tests run without hardware.

## Technical Context

**Language/Version**: Dart 3.x / Flutter 3.x (stable)  
**Primary Dependencies**: Flutter SDK; `flutter_test` (test); `coverage` (dev, for line coverage); optional `test_cov_console` or `dlcov` for threshold/console reporting  
**Storage**: N/A (test artifacts: lcov.info, console/CI logs)  
**Testing**: `flutter_test` (unit tests); `flutter test --coverage` for line coverage; `flutter test -r expanded` (or `-r json`) for per-test and skipped visibility  
**Target Platform**: Same as SurePay package (Android, iOS, Windows, Linux, macOS; headless for CI)  
**Project Type**: Library (package) — test suite for existing `surepay_sdk` package  
**Performance Goals**: Test run completes in reasonable time (e.g. &lt;2 min for full suite); CI run produces same observable information as local  
**Constraints**: No real terminal or network; use mocks/fakes; ≥80% line coverage on public API; skipped tests reported with count and identification  
**Scale/Scope**: One test suite under `surepay_flutter/test/`; cover all exported types and operations (errors, client, transactions, reconciliation, terminal info, validation, protocol)

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

No constitution file present (`.specify/memory/constitution.md` not found). No gates applied; proceed with plan.

## Project Structure

### Documentation (this feature)

```text
specs/002-surepay-unit-tests/
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
├── contracts/           # Phase 1 output — test run output contract
└── tasks.md             # Phase 2 output (/speckit.tasks — not created by plan)
```

### Source Code (repository root)

```text
surepay_flutter/                    # Flutter package (SurePay SDK)
├── lib/
│   ├── surepay_flutter.dart
│   ├── surepay_sdk.dart
│   └── src/
│       ├── client/                 # SurePayClient, transport
│       ├── protocol/               # frame, response_parser
│       ├── models/                 # errors, transaction/reconciliation/terminal/check_connection
│       ├── validation/
│       └── logging/
├── test/                            # Unit tests (this feature)
│   ├── surepay_flutter_test.dart   # Existing; expand and add more files
│   ├── unit/                        # Optional grouping
│   │   ├── error_test.dart
│   │   ├── client_test.dart
│   │   ├── transaction_test.dart
│   │   ├── reconciliation_test.dart
│   │   ├── terminal_info_test.dart
│   │   ├── validation_test.dart
│   │   └── protocol_test.dart
│   └── ...                          # Or flat test_*.dart files
├── pubspec.yaml
└── example/                         # Example app (out of scope for test coverage)
    └── ...
```

**Structure Decision**: Use existing `surepay_flutter/` package layout. Tests live under `surepay_flutter/test/`; either flat `*_test.dart` files or a `unit/` subfolder for grouping by area (errors, client, transaction, reconciliation, terminal_info, validation, protocol). Coverage is measured over `lib/` (public API). Test runner is `flutter test`; use `-r expanded` for per-test log visibility and ensure skipped tests use `skip: 'reason'` so they appear in output.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|----------|------------|--------------------------------------|
| (None)   | —          | —                                    |
