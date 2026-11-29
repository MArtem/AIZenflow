# AppRateLimiter Package Contract

This document describes intended reusable boundaries. The exact revision's public API, supported policies, cost and time units, concurrency guarantees, persistence behavior, failure semantics, and resource bounds must be verified before relying on them.

## Intended responsibility

AppRateLimiter is intended to provide reusable decisions about whether bounded work may proceed under a rate policy. It does not own product authorization, request execution, user-facing responses, or backend policy.

## Consumer-owned policy

The consumer owns key taxonomy and scope, limits and costs, what happens after rejection, fail-open or fail-closed behavior, persistent or distributed storage, telemetry, retention, and user-facing copy. A rate-limit decision is not authorization to perform an action.

Keys can contain stable or user-related identifiers. Text descriptions, logs, and diagnostics must not reveal raw keys; use bounded, reviewed categories if diagnostics are needed.

## Policy semantics

Verify the selected revision's algorithms, clock source, boundary behavior, reset/refill rules, cost units, and retry semantics. Do not infer these from policy names. If a revision exposes an over-cost outcome, keep it distinct from a request that may proceed after waiting; a cost greater than the configured cap is not made valid by delay alone.

## Concurrency, storage, and resources

Do not infer actor isolation, atomicity, `Sendable`, or process-wide coordination from this contract. Confirm the selected revision's concurrency and store guarantees. Keep persistence failures explicit so the consumer can apply its policy. Treat in-memory state as process-local and potentially unbounded unless the selected revision establishes otherwise; bound key cardinality or define a reset lifecycle.

Durable or distributed state requires an explicitly selected store boundary and consumer-owned recovery, retention, and privacy policy.

## Package boundaries

Keep product-specific entities and integrations outside the reusable rate-limiting mechanism unless an explicitly reviewed integration contract assigns them there. Verify package dependencies and distribution layout against the exact selected revision.

## Verification status

The package verifier is intentionally disabled in this distribution and provides no package-verification result. Do not treat invoking it as a check. Any future verifier must establish exclusive ownership and containment of temporary state before cleanup and be reviewed before enablement.
