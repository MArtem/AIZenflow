# ``AppTaskQueue``

@Metadata {
    @DisplayName("AppTaskQueue")
}

## Overview

This package area concerns reusable deferred task-queue mechanics. Exact APIs, task states, limits, storage behavior, and execution guarantees depend on the selected source revision and must be verified there.

## Identity and payloads

Define stable task identity, duplicate enqueue, deduplication, replay, payload schema, encoding, and accepted size before using a queue. Treat payloads and identifiers as potentially sensitive. Enforce payload limits before storage or execution and redact diagnostics by default.

## Storage and reservation

An in-memory store is not durable, and a store protocol alone does not establish persistence or recovery. For durable use, define commit and crash-recovery behavior. Reservation must be atomic across all runners and processes that can observe the queue. If leases or expiry are used, specify renewal, ownership, stale results, and recovery after process death.

## Execution, cancellation, and retry

Assume at-least-once execution unless the store and external effects prove stronger semantics end to end. Make effects idempotent or deduplicated. Define cancellation and process-death behavior without implying rollback of an effect that already occurred. Retry attempts and delays must be bounded, with explicit attempt counting, clock, backoff, terminal-failure, and exhaustion rules.

## Privacy and verification

Do not expose payload content, secrets, or raw host errors in descriptions or diagnostics. Review the exact selected revision and its enabled verifier before relying on guarantees. Where authorized, verify duplicate enqueue and replay, concurrent reservation, cancellation, crash recovery, retry exhaustion, payload limits, and effect failure boundaries.
