# AppNetworking Reuse Guide

## Consumer adoption

1. Identify a concrete shared transport need and select an exact package revision.
2. Define consumer-owned endpoint/origin policy, authorization and session scope, DTO mapping, error UX, and privacy boundaries.
3. Inspect actual APIs and verify request limits, timeout behavior, redirects, retry eligibility, body replay, cancellation, refresh races, and any queue persistence/replay semantics.
4. Retry only operations that are safe to repeat; define idempotency for mutations. Treat cancellation as a signal, not proof that the server took no action.
5. If offline queueing is present, specify retention, size limits, account binding, ordering, replay rules, and logout/account-switch behavior in the consumer contract.
6. Redact credentials, raw response bodies, and sensitive request data before every diagnostic sink.

This guide does not select a repository path, SwiftPM/source integration mode, endpoint policy, or project edit.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 604bbad652beaf9dac8fac3e890833e990bcaa2c9b36b9d9fa76f974bdb38345 is UNAVAILABLE and must not be invoked. It was not run; this snapshot has no package-verification result. Choose permitted checks through the active task route and permission gates.
