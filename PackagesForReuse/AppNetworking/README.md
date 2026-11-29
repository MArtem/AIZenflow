# AppNetworking

## Intended role

AppNetworking is intended to provide reusable HTTP transport mechanics such as request execution, retry, cancellation, authentication refresh, upload/download, and offline queue primitives. The manifest and implementation were not inspected in this documentation-only audit, so exact APIs and guarantees are unverified for a selected revision.

## When to consider it

Consider the package when multiple consumers need a shared transport boundary. A single direct platform request may be simpler for one local operation.

## Ownership boundary

The consumer owns endpoints, allowed origins, DTO/domain mapping, credential storage and authorization policy, account/session scope, idempotency, offline persistence and replay rules, user-facing errors, telemetry, and privacy classification. A transport helper does not establish permission to make a request or replay a mutation.

## Correctness and security

Inspect the selected revision's retry, timeout, cancellation, redirect, body replay, authentication refresh, and queue behavior before relying on it. Bound attempts, time, body sizes, concurrency, and durable queue storage. Retry only operations whose semantics permit repetition. Cancellation cannot guarantee that the server did not act. Queue APIs do not imply ordering, exactly-once delivery, or safe behavior across logout/account changes.

Treat URLs, responses, interceptors, and diagnostics as security-sensitive. Restrict destinations to approved origins, do not forward credentials across origin changes, and keep credentials, raw bodies, and sensitive query values out of logs and exports.

## Adoption

Select an exact package revision and inspect its manifest and public declarations. Follow the consumer's adoption contract for integration and verification. This document does not prescribe SwiftPM, a repository path, or project-file edits.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 604bbad652beaf9dac8fac3e890833e990bcaa2c9b36b9d9fa76f974bdb38345 is UNAVAILABLE. It prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. Its unreachable package-state cleanup and Swift test tail were removed. Do not invoke this snapshot.
