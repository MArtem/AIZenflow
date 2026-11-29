---
name: ios-api-contracts
description: "Use this skill for iOS API contract work: DTO/domain/persistence mapping, schema/version compatibility, decode failures, API error taxonomy, and request/response contract review. Trigger when the task reviews or changes a backend contract or mapping; add network-resilience or offline-sync only for those separate risks."
---

# iOS API Contracts

## Workflow
1. Map only the boundaries involved (transport/DTO, domain, persistence, and UI); make ownership at each mapping explicit.
2. Use the versioned backend contract and available evidence to define optionality, unknown values, versioning, and decode failure; state uncertainty instead of guessing.
3. Assess error taxonomy, retry/backoff, idempotency, pagination, offline behavior, auth refresh, and cancellation only where relevant; route deeper network or offline work to the corresponding skill.
4. Review logging and metrics at applicable boundaries without recording sensitive payloads.

## Output
- Contract risks P0-P3.
- Target contract state.
- Remediation order.
- Verification plan limited to currently authorized checks, evidence sources, and gaps; this skill grants no environment or execution permission.

## References
Resolve `DOC:` identifiers through the active task router in canonical
`reusable/baseline/docs/` or the project-root `docs/` mirror, not relative to this skill.
- `DOC:API_CONTRACT_AND_INTEGRATION_RULES.md`
