# Feature Specification: SurePay Flutter SDK and Example App

**Feature Branch**: `001-surepay-flutter-sdk`  
**Created**: 2025-03-02  
**Status**: Draft  
**Input**: User description: "Convert SurePay SDK Java to Flutter package and example app; pure Dart TCP payment; no native method channels; documentation from Configure POS Integration Settings PDF and message flow/function specs."

## Clarifications

### Session 2025-03-02

- Q: What is the maximum acceptable wait time for a purchase response (or connection) before the SDK should treat it as a timeout? → A: Single default for all operations (e.g. 60–120 seconds), overridable per call or at connection setup.
- Q: Must the SDK support only one active connection per app instance, or multiple terminals/connections? → A: One active connection per app instance; connecting again disconnects or replaces the previous connection.
- Q: Should the SDK provide hooks for logging (e.g. request/response for debugging) or remain silent? → A: Built-in optional verbose mode (e.g. flag) that logs request/response to console or similar when enabled.
- Q: After a failed send/receive, should the SDK automatically close the connection or leave it to the app? → A: SDK closes the connection on send/receive failure; app must open a new connection to retry.
- Q: With verbose mode, should the SDK avoid ever logging or exposing full card data? → A: SDK never handles or logs full PAN; only masked PAN appears in responses and in verbose logs.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Connect to POS and Verify Connection (Priority: P1)

A developer integrating the SDK needs to establish a TCP connection to a SurePay POS terminal (Linux POS with TCP/IP on port 7070, or equivalent) and verify that the connection is established before performing any payment operations.

**Why this priority**: Connection is the foundation for all terminal operations; without it no transactions can be performed.

**Independent Test**: Can be fully tested by connecting to a POS with integration enabled and calling "check connection"; the system returns success when the connection is established and the port is opened.

**Acceptance Scenarios**:

1. **Given** a POS with TCP integration enabled and known IP/port (e.g. 7070), **When** the app initiates a check-connection request, **Then** the system returns a success indicator (e.g. "0") when the connection is established.
2. **Given** the POS is unreachable (wrong IP, port closed, or network down), **When** the app initiates a check-connection request, **Then** the system returns a clear error so the user or developer can act (e.g. check network or POS settings).
3. **Given** a successful connection, **When** the developer or user triggers "reinitialize," **Then** the system closes and reopens the connection and returns success when done.

---

### User Story 2 - Perform Purchase and Get Transaction Result (Priority: P1)

A merchant or cashier needs to perform a card purchase for a given amount. The app sends the amount to the POS; the customer completes the transaction on the terminal (swipe/insert/tap); the app receives the result including approval/decline, masked card number, scheme, auth code, reference number, and amount.

**Why this priority**: Purchase is the primary payment flow and must match the behavior and response format of the existing Java SDK/documentation.

**Independent Test**: Can be tested by performing a purchase for a small amount; the app displays approval or decline and the documented response fields (masked PAN, scheme, date/time, auth code, response code, reference, merchant ID, amount, terminal ID).

**Acceptance Scenarios**:

1. **Given** a connected POS and a valid amount (e.g. 12-digit zero-padded, e.g. 000000000001 for 0.01), **When** the user requests a purchase, **Then** the system sends the correct request format (STX, function ID 0005, amount, ETX) and returns a pipe-separated response indicating approved (0), declined (1), or void (2) plus all documented fields.
2. **Given** the same conditions, **When** the user requests a purchase with a client reference (e.g. SUREPAY-000123456789, up to 20 chars), **Then** the system uses function 0006 and returns the same response format.
3. **Given** any transaction response, **When** the result is displayed or stored, **Then** masked PAN, scheme name, date/time, auth code, response code, reference number, merchant ID, amount, and terminal ID are available and correctly parsed.

---

### User Story 3 - Refund, Reversal, and Get Last Transaction (Priority: P2)

A merchant needs to perform refunds (with optional client reference and/or password), reversal of the last transaction, and retrieve the last transaction details without initiating a new payment.

**Why this priority**: Refunds and reversals are required for daily operations and customer service; "last transaction" supports reconciliation and receipts.

**Independent Test**: Can be tested by performing a purchase, then calling "get last transaction" and comparing with the purchase result; then performing a refund or reversal and verifying the response format matches the documentation.

**Acceptance Scenarios**:

1. **Given** a connected POS, **When** the user requests "get last transaction," **Then** the system sends function 0002 and returns the last transaction in the same pipe-separated format as a purchase response (or an error if no record).
2. **Given** a connected POS and a previous transaction, **When** the user requests a reversal, **Then** the system sends function 0003 and returns approval/decline in the documented format.
3. **Given** amount, reference number, and date (e.g. 12-digit amount, 12-digit reference, 8-digit date DDMMYYYY, **When** the user requests a refund, **Then** the system sends function 0004 (or 0009 with client reference, or 0017/0018 with password) and returns the standard transaction response format.
4. **Given** invalid refund parameters (e.g. invalid date, invalid reference), **When** the user submits a refund, **Then** the system returns a clear integration error (e.g. invalid date, invalid reference number) without sending a malformed request.

---

### User Story 4 - Reconciliation, Terminal Info, and Reinitialization (Priority: P2)

A merchant or support user needs to run reconciliation to verify transaction totals match, obtain terminal information (model, terminal ID, serial number, SIM MNC), and reinitialize the connection when needed.

**Why this priority**: Reconciliation supports end-of-day checks; terminal info supports support and configuration; reinitialization recovers from connection issues.

**Independent Test**: Can be tested by calling reconciliation (function 0008) and verifying the response includes "transactions totals matched" code and text (e.g. "003", "In Balance") or "not matched" (e.g. "004", "OUT Of Balance"); and by calling terminal info (0010) and verifying model, terminal ID, serial number, and MNC are returned.

**Acceptance Scenarios**:

1. **Given** a connected POS, **When** the user requests reconciliation, **Then** the system sends function 0008 and returns the matched/not-matched code and text (e.g. "0", "003", "In Balance" or "004", "OUT Of Balance").
2. **Given** a connected POS, **When** the user requests terminal information, **Then** the system sends function 0010 and returns model name, terminal ID, serial number, and SIM MNC (or -1 if not GPRS).
3. **Given** a connected POS, **When** the user requests reinitialization, **Then** the system sends function 0007 and returns success when the connection has been closed and reopened.

---

### User Story 5 - Authorization, Auth Void, Auth Extension, and Purchase Advice (Priority: P3)

A merchant using pre-authorization flows needs to perform authorization (0011), authorization void (0012), authorization extension (0013), and purchase advice partial (0014) or full (0015) with amount, reference, date, and auth code as required by the protocol.

**Why this priority**: These are advanced flows used in specific merchant scenarios; core purchase/refund/reversal are higher priority.

**Independent Test**: Can be tested by running each operation with the documented parameters and verifying the request format (STX, function ID, fields, ETX) and response format match the specification.

**Acceptance Scenarios**:

1. **Given** a connected POS and an amount, **When** the user requests authorization (0011), **Then** the system sends the correct request and returns the standard transaction response format.
2. **Given** reference number, date, and auth code, **When** the user requests auth void (0012) or auth extension (0013), **Then** the system sends the correct request (with amount for 0012) and returns the standard transaction response.
3. **Given** amount, reference number, date, and auth code, **When** the user requests purchase advice partial (0014) or full (0015), **Then** the system sends the correct request and returns the standard transaction response.

---

### User Story 6 - Consume SDK as a Reusable Package from an Example App (Priority: P1)

A developer wants to add SurePay TCP payment support to their Flutter app. They need a published package that exposes the same capabilities as the Java SDK (connection, purchase, refund, reversal, reconciliation, terminal info, etc.) and an example app that demonstrates each operation so they can integrate quickly without native code or platform channels.

**Why this priority**: The main deliverable is a portable SDK and a reference app; both must be usable without platform-specific implementations.

**Independent Test**: Can be tested by adding the package as a dependency to a new Flutter project, connecting to a POS, and performing at least check connection and one purchase; and by running the example app and verifying it can perform the same operations as the Java app.

**Acceptance Scenarios**:

1. **Given** a Flutter project, **When** the developer adds the SurePay SDK package as a dependency, **Then** they can import and use the SDK to configure host/port, connect, and call all documented operations (check connection, purchase, refund, reversal, get last transaction, reconciliation, terminal info, reinitialize, authorization flows, purchase advice, refund with password/client reference) without writing any native or platform-channel code.
2. **Given** the example app, **When** a user runs it and configures POS IP and port (e.g. 7070), **Then** they can perform the same operations as the Java example app (connection check, purchase, refund, reversal, last transaction, reconciliation, terminal info, etc.) with results displayed clearly.
3. **Given** any SDK operation, **When** the POS or network returns an error, **Then** the SDK exposes the error code (POS error codes and integration error codes as documented) so the app can show a clear message or take corrective action.

---

### Edge Cases

- What happens when the TCP connection drops mid-transaction? The system should surface a connection error (e.g. integration error for send/receive failure), close the connection so it is in a known closed state, and allow the user to open a new connection and retry or perform reversal if applicable.
- What happens when the user cancels on the POS (e.g. cancel key, cancel swipe/insert)? The system should return the documented POS error (e.g. cancel key pressed, cancel swipe/insert) so the app can show "Cancelled" and not treat it as a generic failure.
- What happens when amount or other parameters are invalid (e.g. amount not 12 digits, client reference too long, invalid date format)? The system should validate before sending and return the appropriate integration error (invalid amount, invalid client reference, invalid date, etc.) without sending a malformed request.
- What happens when the POS returns "no records" for get last transaction or "no available reversal"? The system should return the documented error code so the app can display a clear message (e.g. "No last transaction" or "No reversal available").
- What happens when the response is truncated or malformed (e.g. missing ETX, wrong delimiter)? The system should treat it as an error and expose a receive/parse error rather than returning partial or incorrect data.
- What happens when a timeout occurs (e.g. customer does not complete swipe/insert in time)? The system should return the documented timeout error so the app can prompt to retry.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The system MUST communicate with the SurePay POS over TCP using the documented message format: STX (0x02), payload, ETX (0x03), with no use of platform-native code or method channels for the protocol implementation.
- **FR-002**: The system MUST support Check Connection (function 0001): send request, interpret response "0" as success and any other value as error.
- **FR-003**: The system MUST support Perform Purchase (0005) with a 12-digit zero-padded amount and return the full pipe-separated response (status, masked PAN, scheme, date/time, auth code, response code, reference, merchant ID, amount, terminal ID).
- **FR-004**: The system MUST support Perform Purchase with Client Reference (0006) with 12-digit amount and up to 20-character client reference, returning the same response format.
- **FR-005**: The system MUST support Get Last Transaction (0002), Perform Reversal (0003), Perform Reinitialization (0007), Perform Reconciliation (0008), and Get Terminal Information (0010) with request/response formats as documented.
- **FR-006**: The system MUST support Perform Refund (0004) with amount (12 digits), reference number (12 digits), and date (8 digits DDMMYYYY); and Refund with Client Reference (0009) and Refund with Password (0017, 0018) with the documented field lengths.
- **FR-007**: The system MUST support Perform Authorization (0011), Authorization Void (0012), Authorization Extension (0013), Purchase Advice Partial (0014), and Purchase Advice Full (0015) with the documented parameters and response format.
- **FR-008**: The system MUST map and expose all documented POS error codes (e.g. wrong parameters, cancel, timeout, no connection, no reversal, etc.) and integration error codes (e.g. port not opened, send/receive failure, invalid amount/date/reference/auth code/client reference, invalid timeout/character set) so that the application can present clear messages or handle them programmatically.
- **FR-009**: The system MUST be delivered as a reusable package consumable by any Flutter application and MUST include an example application that demonstrates connection, purchase, refund, reversal, get last transaction, reconciliation, terminal info, reinitialization, and (where applicable) authorization and purchase advice flows.
- **FR-010**: The system MUST allow configuration of POS host (IP) and port (e.g. 7070 for Linux POS TCP/IP) and MUST NOT require native code or method channels for TCP communication or message encoding/decoding. The system MUST support only one active connection per app instance; establishing a new connection MUST disconnect or replace the previous connection.
- **FR-011**: The system MUST parse pipe-separated transaction responses into structured fields (status, masked PAN, scheme, date/time, auth code, response code, reference number, merchant ID, amount, terminal ID) and reconciliation responses into matched/not-matched code and text.
- **FR-012**: The system MUST validate request parameters (amount length/format, client reference length, reference number, date format, auth code length, password length) before building the request and MUST return the appropriate integration error when validation fails.
- **FR-013**: The system MUST use a single configurable default timeout for all request/response operations (e.g. 60–120 seconds) and MUST allow the timeout to be overridden per operation or at connection setup; when the timeout is exceeded, the system MUST surface a timeout error (e.g. documented POS timeout or integration receive failure), MUST close the connection so it is in a known closed state, and MUST NOT leave the connection in an undefined state. On any send or receive failure (e.g. connection drop, timeout), the system MUST close the connection so the app can open a new connection to retry.
- **FR-014**: The system MUST support an optional verbose mode (e.g. a flag or setting) that, when enabled, logs request and response data (e.g. to console or a configurable sink) for debugging; when disabled, the SDK MUST NOT produce such log output by default. The SDK MUST NOT handle or log full PAN; only masked PAN MUST appear in responses and in any verbose log output.

### Key Entities

- **Connection/Session**: Represents the single active TCP connection to the POS (host, port). Only one connection is active per app instance; starting a new connection disconnects or replaces the previous one. Used to send requests and receive responses; can be checked (0001), reinitialized (0007), and closed.
- **Transaction Request**: A request to the POS with a function ID (0001–0018) and optional parameters (amount, reference number, date, auth code, client reference, password). Encoded as STX + function ID + parameters + ETX per documentation.
- **Transaction Response**: Success case: status (0 approved, 1 declined, 2 void), masked PAN, scheme name, date/time, auth code, response code, reference number, merchant ID, amount, terminal ID. Error case: error code (POS or integration). Reconciliation response: status, transactions-totals-matched code and text (or not-matched).
- **Terminal Information**: Model name, terminal ID, serial number, SIM MNC (-1 or network code).
- **Error**: POS errors (e.g. cancel, timeout, no connection, no reversal) and integration errors (e.g. port not opened, invalid parameters); each identifiable by code for the app to handle.

## Assumptions

- The existing Java SDK and the "Configure POS Integration Settings" PDF define the authoritative protocol (message format, function IDs, field lengths, error codes). The Flutter implementation will match this behavior.
- Linux POS uses TCP/IP on port 7070; the example app will allow the user to enter host and port. Android POS may use USB; the scope of the example app is TCP-only to align with "pay via TCP" and the documented TCP message flow. [If Android USB support is required for the example app, it would be a separate scope.]
- The example app is for demonstration and testing; it does not need to implement full POS admin flows (e.g. entering admin password on the device) — those are performed on the POS itself as per the PDF.
- "No native code or method channels" means all TCP communication and message construction/parsing are implemented in Dart (e.g. using Dart TCP sockets and string/byte handling). No platform-specific code (Kotlin/Java, Swift/Objective-C) is required for the SDK or example app to achieve the documented behavior.
- Character set for the protocol is ASCII as implied by the documentation (function IDs and fields in ASCII/hex). Invalid character set is listed as an integration error; the SDK will use a consistent encoding (e.g. UTF-8/ASCII) for request/response.
- The SDK never handles or logs full PAN; only masked PAN appears in protocol responses and in verbose logging.
- Timeouts for send/receive can be configurable; the SDK MUST use a single configurable default timeout for all request/response operations (e.g. 60–120 seconds), overridable per operation or at connection setup.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A developer can add the SurePay Flutter package to a new Flutter app and perform a successful check connection and one purchase (with amount and optional client reference) within 30 minutes using only Dart/Flutter code and the example app as reference.
- **SC-002**: The example app supports all documented operations (check connection, purchase, purchase with client ref, get last transaction, reversal, refund variants, reconciliation, terminal info, reinitialization, authorization, auth void, auth extension, purchase advice partial/full, refund with password/client ref) and displays success or error results clearly for each.
- **SC-003**: When connected to a POS configured per the documentation (TCP enabled, correct IP and port), the system completes check connection, purchase, get last transaction, reversal, and refund (where applicable) with response data matching the documented format (pipe-separated fields and error codes).
- **SC-004**: All documented POS and integration error codes are recognizable by the application (mapped and exposed by the SDK) so that the app can show user-friendly messages or handle retry/reversal logic; no silent failures for known error conditions.
- **SC-005**: The SDK and example app run and communicate over TCP without requiring any native code or method channels for the payment protocol, so that the same code can be used on all supported Flutter platforms (e.g. Android, iOS, Windows, Linux, macOS) where TCP is available.
