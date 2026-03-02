# Public API Contract: surepay_sdk

**Feature**: 001-surepay-flutter-sdk  
**Date**: 2025-03-02

This document defines the public interface of the `surepay_sdk` package. All types and members listed are part of the supported API. Implementation details under `lib/src/` are not part of this contract.

---

## 1. Barrel export

**File**: `lib/surepay_sdk.dart`

- Exports all public types and the main client so that `import 'package:surepay_sdk/surepay_sdk.dart';` is sufficient for consumers.

---

## 2. Client: SurePayClient

**Purpose**: Single entry point for connection and all POS operations. One active connection per instance.

### Construction / configuration

- **SurePayClient({ String host, int port, Duration timeout, bool verbose })**
  - `host`: POS IP or hostname (required for connect).
  - `port`: TCP port (e.g. 7070).
  - `timeout`: Request/response timeout; default 90s. Overridable per call if supported.
  - `verbose`: When true, log request/response (masked only) to a sink (e.g. debugPrint or configurable callback). No full PAN.

### Connection lifecycle

- **Future\<void\> connect()**  
  Establishes TCP connection to host:port. If a connection already exists, disconnects or replaces it first. Throws or returns error if connection fails.

- **Future\<void\> disconnect()**  
  Closes the connection and clears state. Idempotent.

- **Future\<CheckConnectionResult\> checkConnection()**  
  Sends function 0001. Returns success (e.g. connection ok) or error (integration or POS code).

- **Future\<void\> reinitialize()**  
  Sends function 0007; closes and reopens connection. Returns success or error.

### Transactions

- **Future\<TransactionResult\> performPurchase(String amount)**  
  Amount: 12-digit zero-padded string. Sends 0005. Returns parsed transaction response or error.

- **Future\<TransactionResult\> performPurchaseWithClientReference(String amount, String clientReference)**  
  Client reference ≤20 chars. Sends 0006.

- **Future\<TransactionResult\> getLastTransaction()**  
  Sends 0002. Returns last transaction or error (e.g. no records).

- **Future\<TransactionResult\> performReversal()**  
  Sends 0003.

- **Future\<TransactionResult\> performRefund({ required String amount, required String referenceNo, required String date })**  
  Date DDMMYYYY. Sends 0004.

- **Future\<TransactionResult\> performRefundWithClientReference({ required String amount, required String referenceNo, required String date, required String clientReference })**  
  Sends 0009.

- **Future\<TransactionResult\> performRefundWithPassword({ required String amount, required String referenceNo, required String date, required String password })**  
  Password 5 chars. Sends 0017.

- **Future\<TransactionResult\> performRefundWithClientReferenceAndPassword({ required String amount, required String referenceNo, required String date, required String clientReference, required String password })**  
  Sends 0018.

- **Future\<TransactionResult\> performAuthorization(String amount)**  
  Sends 0011.

- **Future\<TransactionResult\> performAuthorizationVoid({ required String amount, required String referenceNo, required String date, required String authCode })**  
  Sends 0012.

- **Future\<TransactionResult\> performAuthorizationExtension({ required String referenceNo, required String date, required String authCode })**  
  Sends 0013.

- **Future\<TransactionResult\> performPurchaseAdvicePartial({ required String amount, required String referenceNo, required String date, required String authCode })**  
  Sends 0014.

- **Future\<TransactionResult\> performPurchaseAdviceFull({ required String amount, required String referenceNo, required String date, required String authCode })**  
  Sends 0015.

### Reconciliation and terminal

- **Future\<ReconciliationResult\> performReconciliation()**  
  Sends 0008. Returns matched/not-matched code and text.

- **Future\<TerminalInfo\> getTerminalInfo()**  
  Sends 0010. Returns model, terminalId, serialNumber, simMnc.

### Result type (transactions)

All transaction-returning methods return **Future\<TransactionResult\>** where:

- **TransactionResult** is a sealed type or abstract base with:
  - **Success** variant: holds **TransactionResponse** (status, maskedPan, schemeName, dateTime, authCode, responseCode, referenceNo, merchantId, amount, terminalId).
  - **Failure** variant: holds **SurePayError** (code, message; no full PAN).

### Other result types

- **CheckConnectionResult**: Success (connection ok) or SurePayError.
- **ReconciliationResult**: Success (matchedCode, matchedText, optional notMatchedCode/notMatchedText) or SurePayError.
- **TerminalInfo**: Value object (modelName, terminalId, serialNumber, simMnc) or method returns TerminalInfo on success and throws/returns error on failure.

### Error handling

- **SurePayError** (or equivalent): Exposes `int code` and `String? message`. Subtypes or tags for integration vs POS if desired. All documented POS and integration codes are representable. On send/receive failure or timeout, the client closes the connection; next call must use a new connect().

### Threading / isolate

- All methods are async. Callers may use from the main isolate. SDK uses dart:io Socket (no background isolate required for single connection). If implementation uses a single socket from one isolate, that is an implementation detail.

---

## 3. Value types (public)

- **TransactionResponse**: Immutable; fields as in data-model (status, maskedPan, schemeName, dateTime, authCode, responseCode, referenceNo, merchantId, amount, terminalId).
- **TerminalInfo**: Immutable; modelName, terminalId, serialNumber, simMnc.
- **ReconciliationResult** (success): matchedCode, matchedText, notMatchedCode?, notMatchedText?.
- **SurePayError**: code, message; no full PAN.

---

## 4. Optional: timeout override per call

If the design supports per-call timeout override:

- Methods may accept an optional `Duration? timeout` parameter. If provided, it overrides the client default for that call only.

---

## 5. Platform support

- Supported: Android, iOS, Windows, Linux, macOS (platforms where dart:io Socket is available).
- Not supported: Web (no TCP in browser). Document in package README.

---

## 6. Changelog / compatibility

- Breaking changes to this contract require a major version bump of the package.
- New optional parameters or new methods are minor/additive.
