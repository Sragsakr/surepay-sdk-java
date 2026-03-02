# Implementation Plan: SurePay Flutter SDK and Example App

**Branch**: `001-surepay-flutter-sdk` | **Date**: 2025-03-02 | **Spec**: [spec.md](./spec.md)  
**Input**: Feature specification from `specs/001-surepay-flutter-sdk/spec.md`

## Summary

Deliver a Flutter package that implements the SurePay TCP payment protocol (STX/payload/ETX, function IDs 0001–0018) with no native code or method channels, plus an example app that demonstrates all operations. Single active connection per app instance; configurable timeout (default 60–120s); optional verbose logging (masked data only); connection closed by SDK on send/receive failure.

## Technical Context

**Language/Version**: Dart 3.x / Flutter 3.x (stable)  
**Primary Dependencies**: Flutter SDK; `dart:io` for TCP (`Socket`); no third-party protocol dependencies  
**Storage**: N/A (stateless SDK; app may persist last transaction or config)  
**Testing**: flutter_test (unit/widget); integration tests for SDK API and example app flows  
**Target Platform**: Android, iOS, Windows, Linux, macOS (platforms where `dart:io` Socket is available; web excluded for TCP)  
**Project Type**: Library (package) + Example application  
**Performance Goals**: Sub-second connection check; purchase completion bounded by POS/cardholder (timeout 60–120s default)  
**Constraints**: Pure Dart TCP only; no method channels; single connection; close connection on failure; no full PAN in logs  
**Scale/Scope**: One connection per app; one terminal per connection; all 18 document functions supported

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

No constitution file present (`.specify/memory/constitution.md` not found). No gates applied; proceed with plan.

## Project Structure

### Documentation (this feature)

```text
specs/001-surepay-flutter-sdk/
├── plan.md              # This file
├── research.md          # Phase 0
├── data-model.md        # Phase 1
├── quickstart.md        # Phase 1
├── contracts/           # Phase 1 — public API surface
└── tasks.md             # From /speckit.tasks (not created by plan)
```

### Source Code (repository root)

```text
surepay_flutter/                    # Flutter package + example (or repo root)
├── packages/
│   └── surepay_sdk/                # Pub package
│       ├── lib/
│       │   ├── surepay_sdk.dart    # Barrel export
│       │   ├── src/
│       │   │   ├── client/         # SurePayClient, connection lifecycle
│       │   │   ├── protocol/       # Frame encode/decode (STX/ETX, function IDs)
│       │   │   ├── models/         # TransactionResponse, TerminalInfo, errors
│       │   │   ├── validation/     # Parameter validation (amount, ref, date, etc.)
│       │   │   └── logging/        # Verbose mode (masked only)
│       │   └── pubspec.yaml
│       └── test/
│           ├── unit/
│           └── integration/
├── example/                         # Example Flutter app
│   ├── lib/
│   │   ├── main.dart
│   │   └── ...                     # Screens: config, connection, purchase, refund, etc.
│   ├── pubspec.yaml                # dependency: surepay_sdk (path)
│   └── test/
└── pubspec.yaml                    # Monorepo workspace if used; else example at ./example
```

**Structure Decision**: Flutter package `surepay_sdk` under `packages/surepay_sdk` with `lib/src` for internal implementation and `example/` app at repository root or under `surepay_flutter/example`. Matches standard Flutter package layout and keeps SDK consumable via path or published pub.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|----------|------------|--------------------------------------|
| (None)   | —          | —                                    |
