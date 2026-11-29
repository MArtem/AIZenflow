---
name: ios-network-resilience
description: "Use this skill for iOS transport reliability: timeout, retry/backoff, cancellation, auth refresh, pagination under unreliable networks, uploads/downloads, and partial transport failure. Trigger when the task contains one of these reliability risks; generic API schema work belongs to ios-api-contracts."
---

# iOS Network Resilience

## Workflow
1. Map affected endpoint classes and mobile failure modes from supplied or currently authorized evidence; do not infer server behavior.
2. For affected operations, assess applicable timeout, retry/backoff, cancellation, idempotency, offline, and partial-success behavior.
3. Review auth refresh/session-expiration ownership only when the affected flow depends on authenticated sessions.
4. Review DTO/domain/UI boundaries and logging redaction at boundaries touched by the affected risk.
5. Report findings with remediation and the smallest currently authorized verification; distinguish source-level mapping from server/runtime evidence and keep unrun paths as gaps.

## Guardrails
- This skill grants no permission to contact services, send/replay requests, mutate backend state, or inspect credentials; use supplied or task-authorized evidence only.

## References
Resolve `DOC:` identifiers through the active task router in canonical
`reusable/baseline/docs/` or the project-root `docs/` mirror, not relative to this skill.
- `DOC:IOS_NETWORK_RESILIENCE_STANDARD.md`
- `DOC:API_CONTRACT_AND_INTEGRATION_RULES.md`
