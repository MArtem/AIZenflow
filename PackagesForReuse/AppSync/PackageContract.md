# AppSync Package Contract

## Role and revision scope

The intended capability area is reusable synchronization orchestration with an optional boundary for observing sync status. Confirm the exact package products, targets, APIs, dependencies, and runtime behavior in the selected source revision. This document states design requirements; it is not implementation or verification evidence.

## Component ownership

Keep transport and synchronization mechanics separate from product policy. The consuming domain owns entity and DTO mapping, local source of truth, backend contract, field-level conflict policy, authorization, retry policy, schema application, and user-visible decisions. If the selected revision separates a framework-neutral core from a UI-observation product, keep UI dependencies and presentation state outside the core.

## Durable mutation and replay requirements

When a consuming system supports offline or durable mutations:

- Read offline-capable UI data from the local source of truth and synchronize it with the backend.
- Represent local mutation, pending operation, server acknowledgment, failure, and conflict as distinct states when the product needs those distinctions; do not compress meaningful lifecycle into one `isSynced` flag.
- Give every operation a stable identity and idempotency or deduplication strategy, retry policy, and explicit failure state.
- Use a durable outbox or equivalent for operations that must survive relaunch, process death, duplicate replay, and partial backend failure.
- Persist the local mutation and outbound operation atomically when they share a transactional store. Otherwise define a recoverable protocol for every interruption boundary; static review alone does not prove crash durability.
- Preserve remote deletes with tombstones or durable pending-delete operations until the delete is acknowledged.
- Apply remote changes and advance their cursor atomically where possible, or define equivalent recoverable ordering.
- Choose conflict resolution explicitly for each entity or field.

## Status and failure semantics

Keep reachability as a hint to attempt synchronization, not evidence that the backend is reachable or a mutation succeeded. Define cancellation, partial push/pull failure, local-apply failure, cursor progress, retry exhaustion, and recovery without losing unsynced data. An observation layer reports state; it does not become the source of truth or the authorization boundary.

## Revision-bound verification

Inspect the exact package revision and its enabled verifier before relying on behavior claims. A disabled verifier is unavailable, not a pass. Where authorized, verification should cover duplicate replay, interruption at persistence boundaries, delete recovery, conflict behavior, partial push/pull failure, cursor advancement, and status accuracy for the selected architecture.
