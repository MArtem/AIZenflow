---
name: ios-product-governance
description: "Use for in-scope iOS product-requirement review, acceptance criteria, non-goals, feature definition, ADR/RFC decisions, or unresolved product ambiguity. Trigger when the user requests this work; incidental mentions alone do not activate the skill."
---

# iOS Product Governance

## Workflow
1. Check product requirements before implementation.
2. Identify missing acceptance criteria, states, edge cases, analytics, accessibility, localization, rollout, and non-goals that apply to the requested feature; mark other fields not applicable rather than inventing them.
3. Apply ARCHITECTURE_DECISION_GOVERNANCE: record an ADR/RFC for a decision class it requires, or document why an ADR is not needed. A proposed or accepted ADR does not grant implementation authority.
4. Recover known answers from current user decisions and verified task context. Ask only for missing product decisions that block dependent work; record unknowns and proceed with independent work where safe.

## Output
- Requirements gaps, including fields that are not applicable.
- Blocking questions, if any.
- ADR/RFC need under the active governance standard.
- Implementation blockers and risks.

## References
Resolve `DOC:` identifiers through the active task router in canonical
`reusable/baseline/docs/` or the project-root `docs/` mirror, not relative to this skill.
- `DOC:PRODUCT_REQUIREMENTS_STANDARD.md`
- `DOC:ARCHITECTURE_DECISION_GOVERNANCE.md`
