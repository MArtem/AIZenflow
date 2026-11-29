# AppStateMachine

## Purpose

A reusable capability area for modeling product-neutral states, events, guarded transitions, and explicit persistence or side-effect boundaries. Treat concrete APIs and behavior as revision-bound; confirm them in the exact package source revision before adoption.

## When it may fit

- A domain has explicit states and events with transition rules that benefit from one named owner.
- Concurrent or asynchronous transitions need a documented ordering and failure contract.
- Persistence and external effects can remain explicit at the consuming-domain boundary.

## When it may not fit

- The behavior is ordinary local UI state and a state-machine abstraction would add indirection without clarifying ownership or transitions.
- Domain states, events, authorization, and transition rules are not yet defined.
- The selected revision cannot meet the domain's concurrency, persistence, recovery, or privacy requirements.

## Ownership boundary

The reusable mechanism may own transition evaluation and generic snapshots. The consuming domain owns state and event meaning, authorization, persisted schema and migration, event idempotency, product effects, recovery policy, and user-visible behavior.

## Adoption checklist

Before integration, inspect the selected revision's manifest, targets, APIs, and failure behavior. Define who owns mutable state; how concurrent, duplicate, stale, and cancelled events behave; when guards, durable commits, and external effects occur; how retries and partial failure recover; how snapshots evolve; and what diagnostics may contain. Actor isolation alone does not prove serialization across suspension points.

Use verification only when the selected revision provides an enabled, safe verifier and the task authorizes the relevant checks. A disabled verifier or planned check is not a result.

## Related documentation

- [PackageContract.md](./PackageContract.md)
- [REUSE.md](./REUSE.md)
