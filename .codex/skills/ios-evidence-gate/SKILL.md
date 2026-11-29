---
name: ios-evidence-gate
description: "Use this skill whenever an iOS completion claim needs validation: done, fixed, optimized, safe, secure, production-ready, no risk, or clean review. Trigger whenever the user challenges confidence, asks for proof, or wants assurance that issues were not missed."
---

# iOS Evidence Gate

## Workflow
1. Extract all claims made by the agent or implementation.
2. Match each claim to evidence that can actually support it (source, static check, build, test, manual observation, profiler, or CI/release result). Use only evidence available and authorized for this task; evidence not run, unavailable, stale, or out of scope remains a gap. Document remaining risk separately; a risk record does not prove the claim.
3. Reject unsupported claims.
4. Recommend the smallest verification currently authorized to address each unsupported claim; if needed evidence is unavailable or unauthorized, leave the claim unsupported and record the gap.

## Output
- Supported claims.
- Unsupported claims.
- Evidence gaps.
- Smallest currently authorized verification, or the specific gap when needed evidence is unrun, unavailable, or unauthorized.

## References
Resolve `DOC:` identifiers through the active task router in canonical
`reusable/baseline/docs/` or the project-root `docs/` mirror, not relative to this skill.
- `DOC:EVIDENCE_BASED_ENGINEERING_RULES.md`
- `DOC:DEFINITION_OF_DONE.md`
