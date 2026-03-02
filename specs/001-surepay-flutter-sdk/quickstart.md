# Quickstart: SurePay Flutter SDK

**Feature**: 001-surepay-flutter-sdk  
**Date**: 2025-03-02

## 1. Add the package

In your Flutter app’s `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  surepay_sdk:
    path: ../packages/surepay_sdk   # or pub.dev version when published
```

Then run:

```bash
flutter pub get
```

## 2. Import

```dart
import 'package:surepay_sdk/surepay_sdk.dart';
```

## 3. Create client and connect

```dart
final client = SurePayClient(
  host: '192.168.1.100',  // POS IP (e.g. from Linux POS F1 → Internet → TIP)
  port: 7070,
  timeout: Duration(seconds: 90),
  verbose: false,  // set true for request/response logging (masked only)
);

await client.connect();
```

Only one connection is active per app instance; calling `connect()` again replaces the previous connection.

## 4. Check connection

```dart
final result = await client.checkConnection();
if (result.isSuccess) {
  // Connection OK; proceed with transactions
} else {
  // result.error has .code and .message (e.g. port not opened, no connection)
}
```

## 5. Perform a purchase

```dart
// Amount as 12-digit zero-padded string (e.g. 000000000001 = 0.01)
final result = await client.performPurchase('000000000100');  // 1.00

result.when(
  success: (response) {
    // response.status: 0 approved, 1 declined, 2 void
    // response.maskedPan, response.schemeName, response.authCode,
    // response.referenceNo, response.merchantId, response.amount, response.terminalId
  },
  failure: (error) {
    // error.code (POS or integration code), error.message
    // On timeout or connection failure, client closes connection; call connect() again to retry
  },
);
```

## 6. Other operations (same pattern)

- **Get last transaction**: `await client.getLastTransaction()`
- **Reversal**: `await client.performReversal()`
- **Refund**: `await client.performRefund(amount: '...', referenceNo: '...', date: '07112022')`
- **Reconciliation**: `await client.performReconciliation()` → ReconciliationResult
- **Terminal info**: `await client.getTerminalInfo()` → TerminalInfo
- **Reinitialize**: `await client.reinitialize()`

## 7. Disconnect

```dart
await client.disconnect();
```

## 8. Error handling and reconnection

On timeout or send/receive failure, the SDK closes the connection. To retry:

1. Call `await client.connect()` again (or create a new client).
2. Optionally call `checkConnection()` before the next transaction.

All documented POS and integration error codes are exposed so the app can show messages or handle cancel/timeout/no-reversal etc.

## 9. Example app

The `example/` app in the repository demonstrates:

- Configuring host and port
- Connect, check connection, reinitialize
- Purchase (and purchase with client reference)
- Get last transaction, reversal, refund variants
- Reconciliation, terminal info
- Display of success and error results

Run it with:

```bash
cd example && flutter run
```

Use a SurePay Linux POS with TCP integration enabled (port 7070) and the terminal’s IP configured in the example app.

## 10. POS setup reminder

- **Linux POS**: Admin Menu → Integration Settings → Enable → Media → TCP/IP; get IP via F1 → Internet → TIP; port 7070.
- **Android POS**: E-Receipt → USB in this doc; SDK and example are TCP-only (no USB in scope).
