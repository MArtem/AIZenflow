# AppRateLimiter Reuse Guide

## Consumer fit

Consider this package when multiple consumers need a shared rate-limiting mechanism and the owner of rejection and storage policy is explicit. A local interaction may need only simple debouncing.

## Adoption steps

1. Identify the operation being limited and define its key scope, limit, cost units, and reset/refill policy in the consumer.
2. Confirm the selected revision's supported policy forms, clock behavior, concurrency guarantees, and store semantics. Do not infer behavior from type or policy names.
3. Define what the consumer does after rejection and after storage failure, including fail-open or fail-closed behavior where relevant.
4. Bound key cardinality or define a reset lifecycle; keep raw keys out of logs and diagnostics.
5. Select the exact package revision and follow the consumer's package-adoption contract for integration and target membership.
6. The package verifier is disabled in this distribution and provides no verification result. Choose only checks permitted by the consumer's active task.

## Ownership boundary

The consumer owns product authorization, user-facing responses, backend behavior, durable or distributed storage policy, telemetry, retention, and export. A rate-limit decision does not authorize an action.
