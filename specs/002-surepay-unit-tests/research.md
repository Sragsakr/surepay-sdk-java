# Research: Unit Tests and Logging for SurePay Flutter Package

**Feature**: 002-surepay-unit-tests  
**Date**: 2026-03-02

## 1. Line coverage tooling (≥80% public API)

**Decision**: Use the official Dart `coverage` package plus `flutter test --coverage` to generate `lcov.info`. Add a dev dependency to enforce a minimum 80% line coverage threshold (e.g. `dlcov` or custom script that parses lcov and fails if lib/ coverage &lt; 80%).

**Rationale**: The spec requires a minimum numeric coverage target (SC-003b, FR-011). Flutter’s built-in `flutter test --coverage` produces lcov; the `coverage` package is the standard way to collect and format it. Threshold enforcement can be done with `dlcov -c 80` (with appropriate lcov source filter for `lib/` only) or a small script so CI fails when coverage drops below 80%.

**Alternatives considered**:
- **test_cov_console**: Good for human-readable console reports and `--pass=80`; use as optional reporting.
- **Coverage Gutters (IDE)**: For local inspection only; not for CI or spec compliance.
- **No threshold tool**: Rejected because the spec explicitly requires meeting a minimum numeric target.

## 2. Per-test visibility and pass/fail/skipped in run output

**Decision**: Use `flutter test -r expanded` for local/CI so each test prints a line (name + result). Use `test('name', body, skip: 'reason')` for any skipped test so the runner includes skipped count and reason in output. For machine-readable parity (same information), optionally run with `-r json` in CI and parse for pass/fail/skipped; the spec allows format to differ between environments as long as the same information is available.

**Rationale**: FR-001, FR-002, SC-001, SC-002 require identifiable entries per test and pass/fail/skipped summary; skipped tests must be identified by name or reason. The `test` package’s `expanded` reporter prints each test; `skip:` ensures skipped tests are reported with reason. No custom reporter required.

**Alternatives considered**:
- **Default reporter only**: Does not always show every test name on a separate line; expanded is clearer for “every test visible.”
- **Custom reporter**: Unnecessary; built-in reporters already provide the required information.

## 3. Skipped test count and identification

**Decision**: Use the built-in `skip` parameter on `test()` or `testWidgets()` with a string reason (e.g. `skip: 'Requires device'`). The Flutter/Dart test runner reports skipped tests in the summary and in expanded output with the reason. Ensure no tests are skipped by default in the main suite; use skip only for optional/device-dependent cases so “skipped count and identification” is meaningful.

**Rationale**: Clarification from spec: run output MUST include distinct skipped count and identify each skipped test (name or reason). The standard test API supports this natively.

## 4. Large output handling

**Decision**: Rely on the test runner’s default behavior; no custom truncation in this feature. If a test or helper logs excessively, address in tasks by reducing verbose logging in tests (e.g. avoid printing large payloads). Spec only requires “output remain usable”; no specific truncation strategy mandated.

**Rationale**: Spec clarification: keep “remain usable” as the only requirement; strategy left to the plan. Avoiding large prints in test code satisfies this without new tooling.

## 5. Mocking strategy (no real terminal/network)

**Decision**: Use Dart mocks (e.g. manual fakes or `mocktail`/`mockito`) for `Socket`/transport and for any repository or client that performs I/O. Unit tests for parsing, validation, and error mapping use real classes with in-memory inputs; client/connection tests inject a fake transport that returns controlled bytes or errors.

**Rationale**: Spec and assumptions require tests to run without real payment terminal or network; mocks/fakes are the standard approach. `mocktail` is null-safe and has no code generation; `mockito` is also common. Prefer one consistent mock style across the suite.

## 6. Public API scope for coverage

**Decision**: Treat “public API” as everything under `lib/` that is exported from the package’s public entry (e.g. `surepay_sdk.dart`). Exclude `lib/src/` from *reporting* only if the tool supports it and we want to measure only “exported surface”; otherwise measure coverage over full `lib/` and aim ≥80% line coverage there. Document in quickstart how to run coverage and how the threshold is applied (e.g. which path filter is used).

**Rationale**: Spec defines public API surface as “exported types and operations.” In Dart, the exported surface is under `lib/`; `lib/src/` is typically not imported by clients but is part of the package. For “80% line coverage of public API code,” either (a) run coverage on full `lib/` or (b) run on `lib/` and exclude generated or non-essential files. Choose (a) for simplicity unless the team prefers (b).

## Summary table

| Topic              | Decision / approach |
|--------------------|---------------------|
| Line coverage      | `coverage` + `flutter test --coverage`; threshold (e.g. dlcov or script) ≥80% for lib |
| Per-test visibility| `flutter test -r expanded` (and optionally `-r json` in CI) |
| Skipped tests      | Use `skip: 'reason'`; runner reports count and reason |
| Large output       | No custom truncation; keep test output minimal |
| Mocking            | Fakes/mocktail (or mockito) for Socket/transport and I/O |
| Public API scope   | Coverage over `lib/`; document path filter for threshold |
