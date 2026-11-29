---
name: ios-incident-ops
description: "Use this skill for an actual iOS production incident or a task explicitly planning or reviewing incident response, rollout/rollback, hotfix, kill switch, SLO, product health, or risk acceptance. Trigger for direct guidance requests on these topics; ignore incidental mentions."
---

# iOS Incident Ops

## Workflow
1. Classify severity from supplied or currently authorized evidence; keep unknown impact explicit.
2. Identify the response owner and propose bounded mitigations such as rollback, kill switch, hotfix, or backend mitigation. Execution and owner assignment require explicit authority.
3. Check SLO/observability only from supplied or currently authorized evidence; missing signals remain unknown.
4. Update risk or tech-debt registers only after explicit user/product-owner acceptance.
5. Verify recovery and define stopping criteria within the currently authorized scope; record unrun evidence.
6. Prepare a postmortem for SEV0/SEV1 incidents under the incident-response standard. Prepare status communications as drafts; send only with explicit authorization.

## Output
- Severity with supporting evidence and uncertainty.
- Proposed mitigation, decision owner, and approval needed.
- SLO/observability evidence and gaps.
- Recovery criteria and verification scope, including unrun checks.
- Risk/debt and postmortem follow-ups.
- Communication state (draft or sent with authorization).

## References
Resolve `DOC:` identifiers through the active task router in canonical
`reusable/baseline/docs/` or the project-root `docs/` mirror, not relative to this skill.
- `DOC:INCIDENT_RESPONSE_STANDARD.md`
- `DOC:FEATURE_FLAGS_AND_ROLLOUTS.md`
- `DOC:PRODUCT_HEALTH_SLO.md`
- `DOC:RISK_REGISTER.md`
- `DOC:TECH_DEBT_REGISTER.md`
