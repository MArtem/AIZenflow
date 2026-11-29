# AppStateMachine Reuse Guide

## Intended role

Evaluate this package for generic state-machine mechanics when explicit states, events, guards, transition ordering, and persistence or effect boundaries improve domain clarity. Confirm the package identity, public products, supported targets, and APIs in the exact source revision.

## Adoption steps

1. Name the domain owner for state, events, authorization, persistence, and external effects.
2. Review the selected revision's manifest, dependencies, public API, state ownership, and failure behavior.
3. Define concurrent-event, duplicate-delivery, stale-result, cancellation, retry, and transition-ordering semantics.
4. Decide how durable commit and external effects recover from failure, including idempotency or replay requirements.
5. Define snapshot compatibility and migration if state is persisted, and minimize diagnostic data.
6. Use only verification that is present, enabled, safe, and authorized for the adoption task.

## Keep domain policy outside the package

The consuming domain owns concrete state/event taxonomies, authorization, product decisions, user experience, persistence schema and migration, side-effect idempotency, and recovery policy. Add an integration layer only when it has a concrete ownership or composition responsibility.

## When not to adopt

Do not add a state-machine package until a concrete domain needs explicit transition ownership. Do not use this abstraction to conceal unresolved product rules or persistence and side-effect failure semantics.
