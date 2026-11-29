# AppTaskQueue

## Purpose

A reusable capability area for generic local task-queue mechanics with explicit storage and execution boundaries. It does not imply that a particular revision provides durable storage or exactly-once execution. Confirm APIs and behavior in the exact source revision before adoption.

## When it may fit

- Several task kinds need a common queue lifecycle, reservation, or retry policy.
- Work must be deferred and its ownership, execution, and failure states can be defined.
- The consumer can provide a store and executor that satisfy its durability and recovery needs.

## When it may not fit

- One short-lived operation is enough and a queue would obscure its lifecycle.
- The domain has not defined task identity, duplicate handling, retryable failures, or recovery.
- The required durability, reservation, or cross-process guarantees are unavailable in the selected revision or backing store.

## Ownership boundary

The consuming domain owns task kinds, payload schema and migration, durable storage, scheduler and lifecycle policy, authorization, external effects, recovery, and user-facing errors. A task-queue mechanism must not silently perform product workflows or network, file, database, analytics, or logging work.

## Adoption checklist

Define accepted payload size and encoding, queue and concurrency limits, stable task identity, duplicate enqueue and replay behavior, reservation atomicity, cancellation, crash recovery, retry and backoff bounds, and terminal states. Treat execution as at-least-once unless stronger semantics are proven end to end; make external effects idempotent or deduplicated. An in-memory store is not durable, and a store protocol alone does not establish durability.

Inspect the selected revision and use only verification that is present, enabled, safe, and authorized for the task. A disabled verifier or design statement is not a result.

## Related documentation

- [PackageContract.md](./PackageContract.md)
- [REUSE.md](./REUSE.md)
