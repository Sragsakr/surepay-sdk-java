# surepay_tcp

A production-grade Flutter implementation of the **SUREPAY TCP/IP POS Integration Protocol**.

---

## Architecture

```
lib/
├── device/surepay/
│   ├── surepay_constants.dart        # Protocol constants & function IDs
│   ├── surepay_errors.dart           # POS & integration error enums
│   ├── surepay_message_builder.dart  # Request frame builder
│   ├── surepay_response_parser.dart  # Response parser & result models
│   ├── surepay_tcp_client.dart       # Raw TCP socket client
│   └── surepay_terminal_service.dart # High-level terminal API
├── domain/
│   ├── repositories/payment_terminal_repository.dart  # Abstract contract
│   └── usecases/terminal_usecases.dart                # Business logic
├── data/
│   └── repositories/surepay_terminal_repository.dart  # Concrete impl
└── surepay_tcp.dart                                    # Barrel export
```

---

## Quick Start

### 1. POS Terminal Setup

**Linux POS:**  
`Backspace/F2 → Admin Menu (145636987) → Integration Settings → Enable → Media → TCP/IP`

Get terminal IP: `F1 → Internet → TIP section`  
Port: **7070**

**Android POS:**  
`Admin Menu (35789) → E-Receipt → Enable → Media → USB`

---

### 2. Basic Usage

```dart
import 'package:surepay_tcp/surepay_tcp.dart';

final repository = SurePayTerminalRepository(
  host: '192.168.1.100',  // terminal IP from TIP section
  port: 7070,
);

// Connect
await repository.connect();

// Purchase
final result = await repository.purchase(amount: 25.50);

switch (result) {
  case SurePaySuccess<TransactionResponse>(:final data):
    if (data.isApproved) {
      print('Approved! Auth: ${data.authCode} | Ref: ${data.referenceNo}');
    } else {
      print('Declined: ${data.responseCode}');
    }
  case SurePayFailure<TransactionResponse>(:final message):
    print('Error: $message');
}
```

---

### 3. Use Cases (Clean Architecture)

```dart
final purchaseUseCase = PerformPurchaseUseCase(repository);
final result = await purchaseUseCase(
  amount: 100.00,
  clientReference: 'ORDER-000123',  // max 20 chars
);
```

---

## Supported Functions

| Function | Method |
|---|---|
| Check Connection | `repository.connect()` |
| Purchase | `repository.purchase(amount: x)` |
| Purchase + Client Ref | `repository.purchase(amount: x, clientReference: y)` |
| Refund | `repository.refund(amount, referenceNo, date)` |
| Reversal | `repository.reversal()` |
| Get Last Transaction | `repository.getLastTransaction()` |
| End-of-day Reconciliation | `repository.reconciliation()` |
| Get Terminal Info | `repository.getTerminalInfo()` |
| Authorization (preauth) | `repository.authorize(amount: x)` |
| Void Authorization | `repository.voidAuthorization(...)` |

---

## Error Handling

All methods return `SurePayResult<T>` — a sealed class:

```dart
sealed class SurePayResult<T> {}
class SurePaySuccess<T> extends SurePayResult<T> { final T data; }
class SurePayFailure<T> extends SurePayResult<T> { final String message; final int? errorCode; }
```

Error codes map to `SurePayPosError` (-1 to -59) and `SurePayIntegrationError` (-1000 to -1011).

---

## Amount Encoding

Amounts are sent as **12-digit zero-padded integers in halalas/fils** (smallest currency unit):
- `25.50 SAR` → `000000002550`
- `0.01 SAR` → `000000000001`

This is handled automatically by the builder.
