# SurePay SDK for Flutter

Pure Dart TCP SDK for SurePay POS payment terminals. No native code or method channels required.

## Platform Support

| Platform | Supported |
|----------|-----------|
| Android  | ✓         |
| iOS      | ✓         |
| Windows  | ✓         |
| Linux    | ✓         |
| macOS    | ✓         |
| Web      | ✗ (no TCP in browser) |

## Quick Start

```dart
import 'package:surepay_sdk/surepay_sdk.dart';

void main() async {
  final client = SurePayClient(
    host: '192.168.1.100',
    port: 7070,
    timeout: Duration(seconds: 90),
    verbose: true,
  );

  await client.connect();

  final result = await client.checkConnection();
  if (result is CheckConnectionSuccess) {
    final tx = await client.performPurchase('10.00');
    switch (tx) {
      case TransactionSuccess(:final response):
        print('Approved: ${response.referenceNo}');
      case TransactionFailure(:final error):
        print('Declined: ${error.message}');
    }
  }

  await client.disconnect();
}
```

## Supported Operations

- `connect()` / `disconnect()` — manage TCP connection
- `checkConnection()` — verify terminal connectivity
- `reinitialize()` — reinit and reconnect
- `performPurchase(amount)` — purchase
- `performPurchaseWithClientReference(amount, clientReference)` — purchase with client ref
- `getLastTransaction()` — retrieve last transaction
- `performReversal()` — reverse last transaction
- `performRefund(...)` — refund (amount, referenceNo, date)
- `performRefundWithClientReference(...)` — refund with client ref
- `performRefundWithPassword(...)` — refund with password
- `performRefundWithClientReferenceAndPassword(...)` — refund with both
- `performReconciliation()` — end-of-day reconciliation
- `getTerminalInfo()` — terminal model, ID, serial, SIM MNC
- `performAuthorization(amount)` — auth-only
- `performAuthorizationVoid(...)` — void authorization
- `performAuthorizationExtension(...)` — extend auth
- `performPurchaseAdvicePartial(...)` — partial advice
- `performPurchaseAdviceFull(...)` — full advice

## Configuration

| Option   | Description                          | Default        |
|----------|--------------------------------------|----------------|
| `host`   | Terminal IP or hostname              | required       |
| `port`   | TCP port                             | required       |
| `timeout`| Default timeout for operations       | 90 seconds     |
| `verbose`| Log requests/responses (masked only) | `false`        |
| `logSink`| Custom log callback                  | `null`         |

Timeout can be overridden per call via the optional `timeout` parameter on each operation.

## POS Setup

- **Linux POS**: Ensure TCP server is listening on port 7070.
- **Android POS**: USB connection is not supported by this SDK; use TCP over network instead.

## Error Handling

Errors are represented by `SurePayError` (and subclasses `SurePayPosError`, `SurePayIntegrationError`) with `code` and `message`:

```dart
try {
  await client.performPurchase('10.00');
} on SurePayError catch (e) {
  print('Error ${e.code}: ${e.message}');
}
```

Transaction and reconciliation results use sealed types (`TransactionSuccess`/`TransactionFailure`, etc.) instead of throwing. The connection is closed automatically on failure.

## Example App

See the [example/](example/) directory for a full demo application.

## Testing

Run the unit test suite with per-test visibility (each test name and result in the output):

```bash
cd surepay_flutter
flutter test -r expanded
```

For machine-readable output (e.g. in CI), use:

```bash
flutter test -r json
```

To generate line coverage (produces `coverage/lcov.info`):

```bash
flutter test --coverage
```

**Coverage threshold**: The project aims for at least 80% line coverage of the public API (`lib/`). To enforce this in CI, run `flutter test --coverage` then either:
- Use a script that parses `coverage/lcov.info` and exits non-zero if line coverage for `lib/` is below 80%, or
- Use a tool such as `dlcov` (e.g. `dlcov -c 80 --lcov-gen="flutter test --coverage"`) with an appropriate path filter for `lib/`.

Skipped tests must use `skip: 'reason'` so the run output shows a distinct skipped count and identifies each skipped test by name or reason (see project quickstart for examples).
