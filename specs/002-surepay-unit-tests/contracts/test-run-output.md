# Contract: Test Run Output

**Feature**: 002-surepay-unit-tests  
**Date**: 2026-03-02

This contract defines what the test suite run **must** expose in its output so that stakeholders can verify execution and diagnose failures without opening source files. The same **information** must be available in both local and CI runs; output **format** may differ (per spec clarification).

---

## 1. Required information

The test run output MUST include the following so that acceptance criteria (SC-001, SC-002, SC-005, SC-006) are met:

| Requirement | Description |
|-------------|-------------|
| **Per-test visibility** | For each test case that **ran** (not skipped), there MUST be an identifiable entry in the output (e.g. test name, test description, or unique identifier) so that every executed scenario is observable. |
| **Pass count** | The number of tests that passed MUST be derivable from the output (e.g. explicit count or summary line). |
| **Fail count** | The number of tests that failed MUST be derivable from the output. |
| **Skipped count** | When one or more tests are skipped, the number of skipped tests MUST be reported. |
| **Skipped identification** | When any test is skipped, each skipped test MUST be identifiable (e.g. by name or by reason string) in the output. |
| **Failure detail** | For each failing test, the output MUST include enough information (e.g. test name and assertion message or exception) to identify the failing test and the reason within one minute of reading the logs. |

---

## 2. Implementation notes (non-normative)

- **Flutter/Dart**: Using `flutter test -r expanded` provides per-test lines; the default or `compact` reporter may not show every test name. Using `skip: 'reason'` on `test()` ensures skipped tests and reasons appear in the runner output.
- **CI**: The same information can be provided via `-r json` and parsed (e.g. for pass/fail/skipped counts and per-test entries); format may differ from local expanded output.
- **Coverage**: Line coverage (e.g. 80% threshold) is produced separately via `flutter test --coverage` and lcov/threshold tooling; it is not part of the “test run output” contract above but is required by FR-011 / SC-003b.

---

## 3. Out of scope

- Exact wording or layout of console output.
- A specific log file format (e.g. JSON vs plain text) as long as the required information is present.
- Truncation or summarization strategy for very large output (spec only requires that output “remain usable”).
