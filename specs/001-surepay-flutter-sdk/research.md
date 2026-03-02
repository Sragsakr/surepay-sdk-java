# Research: SurePay Flutter SDK

**Feature**: 001-surepay-flutter-sdk  
**Date**: 2025-03-02

## 1. TCP in Dart/Flutter without native code

**Decision**: Use `dart:io` `Socket.connect(host, port)` and `Socket` streams for read/write. No plugins or method channels.

**Rationale**: The spec requires pure Dart TCP and no method channels. `dart:io` provides `Socket` on all non-web platforms (Android, iOS, Windows, Linux, macOS). This matches the Java SDK’s use of `java.net.Socket` and keeps the implementation portable and testable with mocks.

**Alternatives considered**:
- **Web support**: TCP is not available in browser; `dart:io` is not available on web. Deferred: target only platforms where TCP is available (desktop + mobile), document web as out of scope.
- **Socket package (pub)**: Unnecessary; `dart:io` is sufficient and avoids extra dependencies.

---

## 2. Flutter package layout and naming

**Decision**: Single package `surepay_sdk` (snake_case for pub). Public API under `lib/surepay_sdk.dart`; implementation under `lib/src/`. Example app in `example/` with path dependency on the package.

**Rationale**: Follows [official Flutter package layout](https://dart.dev/tools/pub/package-layout). Single package keeps the surface small; `lib/src` hides protocol and connection internals. Example app demonstrates all operations and validates the API.

**Alternatives considered**:
- Multiple packages (e.g. `surepay_sdk_core` + `surepay_sdk_flutter`): Rejected; no platform-specific UI in the SDK, so one package is enough.
- Nested example inside package: Accepted; standard is `packages/surepay_sdk/example` or repo root `example` with path dependency.

---

## 3. Async API style (Future vs callback)

**Decision**: Expose all operations as `Future<T>` (or `Future<Either<SurePayError, T>>` if using Dartz). Optional callback/listener for verbose logging only.

**Rationale**: Dart/Flutter idiom is async/await and `Future`. Callbacks (as in the Java `OnMessageReceived`) can be wrapped in a `Completer` internally. This keeps the public API simple and testable.

**Alternatives considered**:
- Callback-only API: Rejected; less ergonomic than async/await for Flutter apps.
- Stream-based responses: Deferred; single request/response per call is sufficient for the protocol.

---

## 4. Default timeout value

**Decision**: Default timeout **90 seconds** for all request/response operations, overridable at client construction or per call.

**Rationale**: Spec allows 60–120s. 90s is a middle ground: long enough for cardholder interaction (insert/swipe, PIN), not excessively long for connection or quick operations. Can be overridden for slow networks or strict UX.

**Alternatives considered**:
- 60s: Risk of timeouts during PIN entry or slow terminals.
- 120s: Acceptable but longer wait on real failures.
- Per-operation defaults: Spec clarified single default; 90s applied to all unless overridden.

---

## 5. Request/response encoding (STX/ETX, ASCII)

**Decision**: Build frames as byte lists: STX = `0x02`, ETX = `0x03`. Function IDs and fields sent as ASCII (UTF-8). No BOM. Parse response by stripping STX/ETX and splitting on `|` for transaction responses.

**Rationale**: Matches the documented message format and the Java implementation (ByteArrayOutputStream write(2), write(operation bytes), write(3)). ASCII/UTF-8 covers the documented character set; validation rejects invalid characters if needed.

**Alternatives considered**:
- Binary encoding of numeric fields: Spec and doc use ASCII; keep ASCII for compatibility with POS.
- Different delimiter: Protocol specifies pipe; no change.

---

## 6. Error representation (POS + integration)

**Decision**: Single sealed type (or base class) `SurePayError` with variants for integration errors (e.g. `ConnectionClosed`, `Timeout`, `InvalidAmount`) and POS errors (with code, e.g. -2 cancel, -26 timeout). Expose code and optional message; no full PAN in any error.

**Rationale**: Spec requires all documented POS and integration error codes to be recognizable. Sealed type or tagged variants allow exhaustive handling and clear mapping from protocol responses.

**Alternatives considered**:
- Exceptions only: Rejected; explicit error type fits async API and avoids uncaught exceptions for expected cases (cancel, timeout).
- Separate types for POS vs integration: Acceptable; can be two sub-types of `SurePayError` (e.g. `SurePayIntegrationError`, `SurePayPosError`).

---

## 7. Verbose logging (masked only)

**Decision**: When verbose mode is enabled, log request bytes (no card data) and response string after replacing any PAN-like pattern with masked form (or log only the already-masked response from POS). No full PAN ever logged.

**Rationale**: Spec requires optional verbose mode and “SDK never handles or logs full PAN.” POS responses in the doc are already masked; if any future response contained unmasked data, SDK would not log it. Log to `debugPrint` or a configurable sink (e.g. `void Function(String)? verboseLog`).

**Alternatives considered**:
- No logging: Spec requires optional verbose mode.
- Log full response as-is: Rejected; could contain sensitive data; only masked output allowed.

---

## 8. Connection lifecycle and failure

**Decision**: On any send or receive failure (timeout, disconnect, IOException), close the socket and clear internal state so the connection is “closed.” Next operation requires a new `connect()`. No automatic reconnect inside the SDK.

**Rationale**: Spec: “SDK closes the connection on send/receive failure; app must open a new connection to retry.” Single active connection; replacing or reconnecting is the app’s responsibility.

**Alternatives considered**:
- Auto-reconnect: Spec says app opens new connection.
- Leave socket open on timeout: Spec says close so connection is in a known state.

---

## 9. Testing strategy

**Decision**: Unit tests for frame encoding/decoding, validation rules, and error mapping. Integration tests (or manual tests) against a real or mocked TCP server that echoes STX/ETX protocol. Example app used as smoke test and reference.

**Rationale**: Protocol logic is deterministic and testable without hardware. Mock socket (or a small test server) validates request format and response parsing. Example app validates full flow with real POS when available.

**Alternatives considered**:
- Only manual testing: Insufficient for regression on parsing and validation.
- Full POS in CI: Optional; test server is enough for CI; POS for release verification.

---

## 10. Reference: Java SDK alignment

**Decision**: Use the Java TCP client and spec PDF as the source of truth for function IDs and frame layout. Flutter API need not mirror Java method names; prefer Dart naming (e.g. `checkConnection`, `performPurchase`). Response model aligns with pipe-separated spec fields (status, masked PAN, scheme, dateTime, authCode, responseCode, referenceNo, merchantId, amount, terminalId).

**Rationale**: Java `TcpClient` uses STX(2) + function ID bytes + payload + ETX(3). Some Java methods (e.g. `closeConnection` sending 0009) conflict with the PDF (0009 = Refund with client reference; 0007 = Reinitialization). Flutter implementation follows the PDF for function IDs and semantics.

**Alternatives considered**:
- Copy Java API exactly: Rejected; Dart naming and async style preferred.
- Ignore Java: Rejected; Java is the reference for protocol behavior.
