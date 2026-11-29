# ``AppStateMachine``

@Metadata {
    @DisplayName("AppStateMachine")
}

## Overview

This package area concerns reusable, product-neutral state-machine mechanics. Exact public APIs, target support, storage behavior, and concurrency guarantees depend on the selected source revision and must be verified there.

## State ownership and event ordering

Assign one clear isolation owner to mutable machine state. Actor isolation protects that state but does not make a multi-step operation atomic across `await`. Define whether concurrent events queue, reject, merge, or supersede one another, and prevent a transition from silently committing against a stale snapshot. Specify duplicate-event, retry, cancellation, and stale-result behavior.

## Persistence and effects

Keep persistence and external effects explicit. Define the ordering among guards, durable commits, and effects, and distinguish a rejected transition from execution or persistence failure. If an effect can succeed while its state commit fails, require idempotency, compensation, or another recovery contract. If durable state commits before an effect, define pending-effect delivery and replay behavior.

Persisted snapshots need an explicit version, compatibility rule, and recovery or migration path. Time-based transitions need a defined clock source and a policy for clock changes.

## Privacy and failure behavior

Keep diagnostics data-minimizing and sanitize host errors before exposing them. Do not assume identifiers or metadata are safe to log. Failures must not be reported as successful transitions, and cancellation must not be described as undoing an already committed side effect.

## Revision-bound verification

Review the exact package revision and its enabled verifier before relying on any API or guarantee. A disabled verifier is unavailable, and a design statement is not implementation evidence. Where authorized, verification should cover concurrent and reentrant events, duplicate/stale delivery, cancellation, effect and persistence failure ordering, snapshot compatibility, and diagnostic redaction.
