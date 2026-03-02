# Quickstart: Running and Extending the SurePay Flutter Unit Tests

**Feature**: 002-surepay-unit-tests  
**Date**: 2026-03-02

This guide describes how to run the test suite with full visibility (per-test and summary), how to run with coverage and enforce the 80% threshold, and how to add or skip tests.

---

## 1. Run the test suite

From the repository root:

```bash
cd surepay_flutter
flutter test
```

For **per-test visibility** (each test name/result on output), use the expanded reporter:

```bash
flutter test -r expanded
```

For **machine-readable** output (e.g. in CI), same information can be obtained with:

```bash
flutter test -r json
```

---

## 2. Run with coverage

Generate line coverage (produces `coverage/lcov.info`):

```bash
cd surepay_flutter
flutter test --coverage
```

View coverage (e.g. with Coverage Gutters in VS Code, or format lcov to console). To **enforce ≥80% line coverage** on the public API (lib/), use one of:

- **Option A**: `dlcov` — e.g. `dlcov -c 80 --lcov-gen="flutter test --coverage"` (filter to `lib/` if needed).
- **Option B**: Script that parses `coverage/lcov.info` for `lib/` and exits non-zero if line coverage &lt; 80%.

Add the chosen step to CI so the build fails when coverage drops below the threshold.

---

## 3. Add a new unit test

1. Create or open a test file under `surepay_flutter/test/` (e.g. `error_test.dart`, `client_test.dart`, or under `test/unit/`).
2. Use `flutter_test`:

   ```dart
   import 'package:flutter_test/flutter_test.dart';
   import 'package:surepay_sdk/surepay_sdk.dart';

   void main() {
     test('SurePayError.fromCode returns SurePayPosError for -2', () {
       final err = SurePayError.fromCode(-2);
       expect(err, isA<SurePayPosError>());
       expect(err.code, -2);
       expect(err.message, 'Cancel key pressed');
     });
   }
   ```

3. Run `flutter test -r expanded` to confirm the new test appears in the output.
4. Run `flutter test --coverage` and check that coverage still meets the 80% target for lib/.

---

## 4. Skip a test (with reason)

When a test cannot run (e.g. requires device or network), skip it with a reason so the run output includes skipped count and identification:

```dart
test('requires device', () { ... }, skip: 'Requires attached terminal');
```

Skipped tests will appear in the summary and in expanded output with the reason.

---

## 5. Test areas to cover

The spec requires at least one test per public behavior area (SC-003) and ≥80% line coverage (SC-003b). Ensure tests exist for:

- **Errors**: Known and unknown codes; POS and Integration subtypes; boundary codes.
- **Client**: Instantiation (host, port, timeout); connect/disconnect (via mock transport if needed).
- **Transactions**: Purchase, reversal, refund, authorization, etc.; success and failure parsing (mocks/fakes for I/O).
- **Reconciliation**: Request/response or result type parsing.
- **Terminal info**: Parsing of terminal info response.
- **Validation**: Valid amount, client reference, reference number, date, password, auth code; invalid inputs return expected error codes.
- **Protocol**: Frame build, payload extraction; response parsing for representative payloads; malformed input handling.
- **Edge/failure paths**: Malformed data, timeouts (simulated), unknown error codes.

Use mocks or fakes for `Socket`/transport so all tests run without a real terminal or network.

---

## 6. CI

- Run `flutter test -r expanded` (or `-r json`) so the same observable information (per-test, pass/fail/skipped summary) is available as locally.
- Run `flutter test --coverage` and then the chosen threshold check (e.g. dlcov or script) so the build fails if public API line coverage drops below 80%.

**Example GitHub Actions** (create `.github/workflows/test.yml` in the repo root to run tests on push/pull_request):

```yaml
name: Test
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.24.0'
          cache: true
      - run: cd surepay_flutter && flutter pub get && flutter test -r expanded
```
