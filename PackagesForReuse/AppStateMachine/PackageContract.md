# AppStateMachine Package Contract

## Role and revision scope

The intended role is to provide generic, product-neutral mechanisms for modeling states, events, guarded transitions, snapshots, and explicit persistence or effect boundaries. Confirm the package manifest, public API, supported targets, and actual runtime guarantees in the exact source revision before relying on them. This document defines requirements; it is not implementation or verification evidence.

## Distribution and ownership boundaries

If distributed as a standalone package, it must declare its required dependencies and must not rely on undeclared sibling paths. Any remote dependency must be explicit and compatible with the reuse policy for the selected revision.

The reusable package owns generic transition mechanics. The consuming domain owns its state and event taxonomy, authorization, persistence backend and schema, user-facing behavior, and product-specific effects. Keep domain models and policy outside the reusable mechanism.

## State and transition correctness

- Assign one clear isolation owner to mutable machine state. Actor isolation protects that state, but does not make a multi-step operation atomic across `await` or prevent actor reentrancy.
- Define how concurrent events are queued, rejected, merged, or superseded. A transition must evaluate against the state revision it is allowed to change and must not silently commit from a stale snapshot.
- Define event identity, duplicate delivery, retry, cancellation, and stale-result behavior. Cancellation does not undo a committed state change or external side effect.
- Make guard, persistence, and effect ordering explicit. Distinguish a rejected transition from an execution or persistence failure; do not report success when durable state was not committed.
- If an external effect can occur before a durable commit, require idempotency, compensation, or another recovery contract. If state is committed before an effect, define durable pending-effect delivery and replay behavior.
- Version persisted snapshots and define compatibility, recovery, and migration behavior when durable state is supported.

## Time and diagnostics

Define whether time-based rules use wall-clock or monotonic time, who owns the clock, and how clock changes affect pending transitions. Keep descriptions and diagnostics data-minimizing: do not expose domain identifiers, state, event, metadata, or host errors unless their classification and purpose allow it.

## Verification boundary

Inspect the exact package revision and verifier before relying on API or behavior claims. A disabled verifier is unavailable, not a pass; planned checks are not results. Authorized package verification should cover concurrent and reentrant events, duplicate and stale events, cancellation, guard/effect failures, persistence failure around side effects, snapshot compatibility, and diagnostic redaction where those behaviors are supported.
