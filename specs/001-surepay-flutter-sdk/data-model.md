# Data Model: SurePay Flutter SDK

**Feature**: 001-surepay-flutter-sdk  
**Date**: 2025-03-02

## Overview

The SDK uses value objects and sealed types for configuration, requests, responses, and errors. No persistent storage in the SDK; the app may persist configuration or last result.

---

## 1. Connection / Client configuration

| Concept       | Type / shape     | Validation / rules |
|---------------|------------------|--------------------|
| Host          | `String`         | Non-empty; IP or hostname |
| Port          | `int`            | 1–65535 |
| Timeout       | `Duration`       | Positive; default 90s |
| Verbose       | `bool`           | Default false |

**Lifecycle**: One active connection per `SurePayClient` instance. Connecting with a new host/port (or calling connect again) disconnects or replaces the previous connection. On send/receive failure or timeout, the client closes the connection and clears state; app must call `connect` again to retry.

---

## 2. Transaction request parameters

| Parameter        | Type     | Length/format        | Used by functions |
|------------------|----------|----------------------|-------------------|
| Amount           | String   | 12 digits zero-padded| 0005, 0006, 0004, 0009, 0011, 0012, 0014, 0015, 0017, 0018 |
| Client reference | String   | ≤20 chars            | 0006, 0009, 0018 |
| Reference number | String   | 12 digits           | 0004, 0009, 0012, 0013, 0014, 0015, 0017, 0018 |
| Date             | String   | 8 digits DDMMYYYY   | 0004, 0009, 0012, 0013, 0014, 0015, 0017, 0018 |
| Auth code        | String   | 6 chars             | 0012, 0013, 0014, 0015 |
| Password         | String   | 5 chars             | 0017, 0018 |

**Validation**: SDK validates before building the frame; on failure returns integration error (e.g. invalid amount, invalid date) and does not send a malformed request.

---

## 3. Transaction response (success)

Parsed from pipe-separated response body (between STX and ETX). Order per spec.

| Field          | Type   | Description |
|----------------|--------|-------------|
| status         | int    | 0 approved, 1 declined, 2 void |
| maskedPan      | String | e.g. 506968******1986 |
| schemeName     | String | e.g. mada |
| dateTime       | String | e.g. 220328162707 |
| authCode       | String | 6 chars; empty if declined |
| responseCode   | String | e.g. 000 |
| referenceNo    | String | e.g. 162657000078 |
| merchantId     | String | e.g. 201075999568 |
| amount         | String | e.g. 0.01 |
| terminalId     | String | e.g. 2386300060647280 |

**Identity**: No server-side id; each response is the result of one request.  
**State**: Immutable value; no transitions.

---

## 4. Reconciliation response

| Field              | Type   | Description |
|--------------------|--------|-------------|
| status             | int    | 0 success, else error |
| matchedCode        | String | e.g. 003 |
| matchedText        | String | e.g. In Balance |
| notMatchedCode     | String?| e.g. 004 (when not matched) |
| notMatchedText     | String?| e.g. OUT Of Balance |

---

## 5. Terminal information

| Field          | Type   | Description |
|----------------|--------|-------------|
| modelName      | String | e.g. VEGA3000, MP200, UPT1000 |
| terminalId     | String | |
| serialNumber   | String | |
| simMnc         | int    | -1 if not GPRS; 01/03/04/06 for operators |

---

## 6. Errors

**Integration errors** (SDK-side):  
Code range per doc (e.g. -1000 to -1011). Examples: connection failed, port not opened, send/receive failure, invalid amount, invalid date, invalid reference, invalid auth code, invalid client reference, invalid timeout, invalid character set.

**POS errors** (terminal-side):  
Code range per doc (e.g. -1 to -59). Examples: wrong parameters, cancel key, cancel swipe/insert, timeout swipe/insert, function not supported, no records, no reversal available, etc.

**Representation**: Sealed type or base class `SurePayError` with:
- `code`: int (documented value)
- `message`: String (optional, safe for display)
- No full PAN or raw card data in any variant.

**State transition**: After any error that is a send/receive failure or timeout, connection is closed; next use requires connect again.

---

## 7. Function ID enumeration

| ID   | Name (summary)           | Request params (besides ID) |
|------|--------------------------|----------------------------|
| 0001 | Check connection         | — |
| 0002 | Get last transaction    | — |
| 0003 | Reversal                 | — |
| 0004 | Refund                   | amount, referenceNo, date |
| 0005 | Purchase                 | amount |
| 0006 | Purchase + client ref    | amount, clientRef |
| 0007 | Reinitialization        | — |
| 0008 | Reconciliation           | — |
| 0009 | Refund + client ref      | amount, referenceNo, date, clientRef |
| 0010 | Terminal information    | — |
| 0011 | Authorization            | amount |
| 0012 | Authorization void       | amount, referenceNo, date, authCode |
| 0013 | Authorization extension  | referenceNo, date, authCode |
| 0014 | Purchase advice partial  | amount, referenceNo, date, authCode |
| 0015 | Purchase advice full     | amount, referenceNo, date, authCode |
| 0017 | Refund with password     | amount, referenceNo, date, password |
| 0018 | Refund + client ref + pwd| amount, referenceNo, date, clientRef, password |

---

## 8. Relationship summary

- One **SurePayClient** has at most one active **Connection** (implicit; no separate entity stored).
- Each **Transaction request** produces one **Transaction response** or one **SurePayError** (or reconciliation/terminal response).
- **Terminal info** and **Reconciliation** responses are separate shapes; **Transaction response** is reused for purchase, refund, reversal, get last transaction, auth, and purchase advice.
