# AppRateLimiter

@Metadata {
    @DisplayName("AppRateLimiter")
}

## Overview

AppRateLimiter is intended to provide a reusable boundary for rate-limiting decisions. The exact public API, supported policies, cost/time units, concurrency behavior, persistence, failure semantics, and resource bounds must be confirmed against the selected package revision.

## Consumer-owned policy

The consumer owns key scope and taxonomy, limit values, rejection behavior, fail-open or fail-closed policy, user-facing responses, and whether a decision authorizes any product action. Rate limiting is not authorization.

## Correctness and state

Verify the selected revision's algorithm, clock source, window/refill boundaries, cost rules, retry behavior, and store contract before relying on a decision. If the public API distinguishes ordinary throttling from a request whose cost exceeds the configured cap, preserve that distinction.

Confirm whether state is process-local, bounded, persistent, or coordinated across processes. Keep storage failures explicit so the consumer can choose its recovery policy.

## Privacy and resources

Keys may reveal stable or user-related identifiers. Do not expose raw keys through textual descriptions, logs, or diagnostics. Bound cardinality or define a reset lifecycle when state can grow with input.

## Verification status

The package verifier is disabled in this distribution and provides no package-verification result. This page does not authorize execution; follow the consumer's approved checks for the exact revision.
