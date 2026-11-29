# AppTaskQueue Reuse Guide

## Intended role

Evaluate this package for generic deferred task-queue mechanics. Confirm the package identity, products, public APIs, supported targets, task states, and behavior in the exact source revision.

## Adoption steps

1. Identify the owner of task creation, payload schema, storage, scheduling, and execution.
2. Define stable task identity, duplicate enqueue, replay, and idempotency or deduplication behavior.
3. Specify task state transitions, reservation ownership, cancellation, process-death recovery, and stale runner results.
4. Confirm atomic reservation for the actual store and all participating runners or processes. Treat leases, expiry, and crash recovery as explicit store policy.
5. Set finite retry and backoff limits, clock semantics, payload and queue bounds, concurrency, and retention.
6. Treat execution as at-least-once unless the selected store and effects prove stronger semantics. Make effects idempotent or deduplicated.
7. Use only verification that is present, enabled, safe, and authorized for the adoption task.

## Keep product policy outside the queue

The consuming domain owns task-kind meaning, payload schema, authorization, external effects, scheduler lifecycle, durable storage, recovery, and user-visible errors. Do not connect a generic queue without a concrete deferred-work flow and an identified store/executor owner.
