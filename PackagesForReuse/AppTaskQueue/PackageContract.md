# AppTaskQueue Package Contract

## Purpose and revision scope

The intended capability area is generic local task-queue mechanics with explicit storage and execution boundaries. Confirm the exact public API, task states, supported payload types and limits, dependencies, and runtime guarantees in the selected source revision. This document defines requirements; it is not implementation or verification evidence.

## Ownership boundary

The reusable mechanism may coordinate task identity, queue state, scheduling, reservation, retry decisions, and executor results. The consuming domain owns task-kind meaning, payload schema and migration, durable storage, background scheduling, authorization, external effects, user-visible failure, and recovery policy. Keep product-specific workflows and task types outside the generic queue.

## Execution and reservation semantics

- Define task acceptance, due, reservation, execution, retry, cancellation, success, and failure states and the allowed transitions between them.
- Give tasks stable identities and define duplicate enqueue, deduplication, and replay behavior. Do not claim exactly-once execution unless both the store and external effects provide a proven transactional guarantee; otherwise design for at-least-once delivery with idempotent or deduplicated effects.
- Reservation and state updates must be atomic in the backing store when multiple runners or processes can see the queue. Actor isolation in one process does not establish cross-process exclusion.
- If reservations expire, define lease ownership, expiry, renewal, crash recovery, and what happens when an old runner returns after expiry.
- Define execution ownership and cancellation. Cancellation or process death does not undo a completed external effect.

## Durability, retry, and resource bounds

A store protocol or in-memory store does not itself provide durability. Claim durable queue behavior only when the selected backing store persists state and its commit, reservation, and recovery behavior are verified for the required failure model.

Retry attempts and delays must be finite and bounded. Define attempt counting, backoff and jitter, clock semantics, retryable versus terminal failures, and behavior after exhaustion. Bound payload bytes, queue depth, concurrent runners, and retained history as required by the consumer; specify how payload size is measured and enforced before storage or execution.

## Privacy and diagnostics

Treat task payloads and identifiers as potentially sensitive. Minimize diagnostic fields, redact payload content and secrets by default, and sanitize host errors before reporting them. Define retention and cleanup for completed, failed, and abandoned tasks.

## Revision-bound verification

Inspect the exact package revision and enabled verifier before relying on behavior claims. A disabled verifier is unavailable, not a pass. Where authorized, verify duplicate enqueue and replay, concurrent and cross-process reservation, cancellation, crash recovery, retry exhaustion, payload limits, lease expiry, and failure after an external effect for the selected architecture.
