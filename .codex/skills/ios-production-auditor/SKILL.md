---
name: ios-production-auditor
description: "Use for an explicitly broad production-readiness or cross-cutting production-domain review of iOS app code/features, or to assess a production-ready claim. Trigger only when that app-code scope is requested; documentation/KB/tooling audits and full-audit wording alone do not activate it."
---

# iOS Production Auditor

## Workflow
1. Follow active global bootstrap/router startup: read mandatory Level 0 once, then load only task-selected docs, the current task plan/handoff when present, and project-specific routes required for the approved app-code scope.
2. Apply the production readiness standard and review completeness gate.
3. Inspect relevant lifecycle, UI hot-path, state-ownership, persistence, network/sync, security/privacy, accessibility, observability, release, and verification risks within the approved app-code scope; mark unrelated areas not applicable with a reason.
4. Classify findings P0/P1/P2/P3.
5. Do not say production-ready unless every relevant area is checked or explicitly not applicable.

## Output
- Scope and exclusions.
- Gate coverage table.
- Findings with evidence, target state, remediation order, verification.
- Remaining risks.

## References
Resolve `DOC:` identifiers through the active task router in canonical
`reusable/baseline/docs/` or the project-root `docs/` mirror, not relative to this skill.
- `DOC:IOS_PRODUCTION_READINESS_STANDARD.md`
- `DOC:PRODUCTION_REVIEW_COMPLETENESS_GATE.md`
- `DOC:DEFINITION_OF_DONE.md`
