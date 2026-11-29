# AppRateLimiter

## Summary

AppRateLimiter is intended to provide reusable rate-limiting decisions. The supported policies, public API, time and cost units, store behavior, and resource bounds are revision-specific; confirm them against the exact selected package revision.

## When to use it

- Multiple consumers need a shared rate-limiting boundary with explicit policy.
- Rejection behavior and store-failure policy have an owner in the consumer.

## When not to use it

- A local interaction only needs simple debouncing.
- The product has not defined what rate-limit rejection means.
- The feature needs authorization; rate limiting does not grant permission to perform an action.

## Ownership boundary

The consumer owns key scope, limits and costs, rejection behavior, fail-open or fail-closed policy, storage durability, user-facing copy, and diagnostic collection.

## Privacy and resources

Keep raw keys out of textual descriptions, logs, and diagnostics. Bound key cardinality or define a reset lifecycle when state can grow with input. Confirm the selected revision's memory, persistence, concurrency, and eviction behavior.

## Adoption

Select an exact package revision and use the consumer's package-adoption contract for distribution, integration mode, target membership, and rollback. This document does not prescribe SwiftPM, repository paths, project edits, or source-only integration.

## Basic usage

Verify the module and product names against the selected revision before importing the package.

## Verification

Automated package verification is disabled in this distribution and provides no result. Do not treat invoking `Scripts/verify_package.sh` as a check. Select permitted verification for the exact revision through the consumer's package-adoption contract.

## More documentation

- `PackageContract.md`
- `REUSE.md`
