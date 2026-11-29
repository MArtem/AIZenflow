# Reuse Guide — AppSync

## Intended role

Evaluate this package for generic sync orchestration and optional status observation. Confirm exact products, targets, APIs, and behavior in the selected source revision before integration.

## Adoption steps

1. Identify the local source of truth and the owner of each mutation.
2. Define pending, acknowledged, failed, and conflicted states needed by the domain.
3. Set stable operation identity, idempotency or deduplication, retry, cancellation, and recovery rules.
4. Choose a durable outbox or equivalent for mutations that must survive relaunch; define atomic commit or a recoverable protocol across every interruption boundary.
5. Define delete tombstones, cursor advancement, and conflict resolution for each relevant entity or field.
6. Keep backend policy, domain mapping, authorization, persistence schema, and user-visible decisions in their owning layers.
7. Confirm that any status observation layer reports state without replacing the local source of truth or becoming an authorization mechanism.
8. Use only verification that is present, enabled, safe, and authorized for the adoption task.

## When not to adopt

Do not integrate a sync abstraction before the domain has a concrete synchronization need and an identified owner for local data, backend semantics, conflicts, and recovery. Do not treat network reachability as proof of request success.
