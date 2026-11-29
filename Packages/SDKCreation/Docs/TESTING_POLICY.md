# Testing Policy

## Authorization

Creating, changing, or running tests requires explicit authorization for the current task. Creating
a package does not grant that authorization. The package generators omit the test target and test
source by default; use `--with-tests` only when test creation is authorized. Do not claim source or
behavior verification from a structural check alone.

## Verification scope

Define evidence from the package change contract, supported platforms, failure modes,
privacy/concurrency risks, and current permissions. A fixed test-count quota is not evidence of
quality and must not block stronger targeted coverage or a documented unavailable check. When
tests are not authorized, record the missing test evidence as unverified and use only permitted
static checks.

## Package verifier safety

A verifier must keep structural evidence separate from build and test evidence. A structural-only
run may report `STRUCTURE PASS`; it must not claim that the package builds, tests, or is fully
verified. If a required lane is unavailable, unauthorized, or skipped, report `NOT RUN` or
`INCOMPLETE`, and return a nonzero status. Exit status zero is reserved for every check requested
by that invocation completing successfully.

Before any build/test-capable verifier is enabled, its contract must specify:

- **Scratch ownership:** require an explicit caller-approved writable scratch root. Create one unique
  per-invocation child exclusively; never default to the package, repository, global caches, or an
  uncontrolled temporary directory.
- **Containment:** canonicalize and validate the scratch root and every cleanup target. Reject
  symlinked cleanup targets and paths outside the invocation-owned child. When scanning or
  normalizing package contents, define symlink handling and never follow a link outside the
  declared package root.
- **Cleanup:** remove only the exact child created by the current invocation, after rechecking its
  identity and containment. Preserve the caller's root and all pre-existing package, build, cache,
  result, and temporary state, including after failure.
- **Resource bounds:** state the allowed inputs, time, and output/log limits before execution. Do not
  silently fall back to broader paths or unbounded output when a bound cannot be applied.
- **Failure reporting:** distinguish invalid/unsafe setup, a failed check, and an unavailable or
  unauthorized lane. Never convert a skipped check or cleanup failure into PASS.

A verifier that lacks this contract remains disabled. Static checks such as syntax or structure
inspection do not establish safe cleanup behavior; scenario verification of both success and failure
paths is required before an executable verifier can be restored.

## Test types

When test creation and execution are authorized, relevant coverage may include:

- happy path tests;
- failure path tests;
- edge case tests;
- concurrency/cancellation tests where applicable;
- privacy/sanitization tests where applicable;
- corrupted data tests for storage/cache packages;
- platform fallback tests for Apple-only packages.

## Avoid weak tests

Weak tests:

```swift
XCTAssertNotNil(manager)
```

Useful tests:

```swift
func test_refreshFailure_preservesCurrentSnapshotAndStoresSanitizedFailure() async throws { }
```

## Test doubles

When tests need doubles, keep the required doubles with that package:

```text
MemoryStore
MockProvider
NoopReporter
FakeClock
FailingTransport
```

Test targets must not import test helpers from sibling packages.

## Integration helper tests

When tests for a production helper package are authorized, cover relevant cases such as:

- mapping correctness;
- sensitive data redaction;
- edge cases;
- no raw error string leakage.
