# AppSync

## Purpose

A reusable capability area for synchronization mechanics and, where useful, a separate boundary for observing sync status. Treat concrete APIs, products, and guarantees as revision-bound; confirm them in the exact source revision before adoption.

## When it may fit

- A domain needs explicit synchronization orchestration across local and remote state.
- Durable mutations need stable operation identity, replay, retry, conflict handling, and recovery.
- UI or diagnostics need sync status without coupling synchronization logic to a presentation framework.

## When it may not fit

- The product has no synchronization requirement.
- Local source of truth, backend semantics, mutation identity, or conflict ownership are undefined.
- The selected revision cannot meet the required durability, recovery, privacy, or platform constraints.

## Ownership boundary

The consuming domain owns entity and DTO mapping, the local source of truth, backend and authorization contracts, conflict policy, retry and recovery policy, schema application, retention, and user-visible decisions. A status observation layer must remain distinct from persistence and business authority.

## Durable sync checklist

Define local, pending, acknowledged, failed, and conflicted states as needed. Give operations stable identity and a deduplication strategy. Use an outbox or equivalent for mutations that must survive relaunch and process death; commit the local change and outbound operation atomically where possible or specify a recoverable protocol. Preserve pending deletes, make cursor advancement recoverable, and define conflict resolution per entity or field. Reachability is only a hint to attempt a request.

## Adoption checklist

Inspect the selected revision's manifest, products, public APIs, dependencies, target support, and failure behavior. Trace interruptions, duplicate replay, retries, partial push/pull, local apply failure, cancellation, and status publication. Use only verification that is present, enabled, safe, and authorized for the task. A disabled verifier or design statement is not a result.

## Related documentation

- [PackageContract.md](./PackageContract.md)
- [REUSE.md](./REUSE.md)
- [USAGE.md](./USAGE.md)
