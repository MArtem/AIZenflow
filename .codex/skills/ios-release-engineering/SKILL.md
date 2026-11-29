---
name: ios-release-engineering
description: "Use for in-scope iOS release-readiness planning or review, TestFlight/App Store requirements, signing/provisioning, entitlements, App Groups, bundle IDs, archives, rollout/rollback, or release checklists. Trigger when release engineering is the requested task; incidental mentions alone do not activate this route."
---

# iOS Release Engineering

## Workflow
1. Check only signing, bundle IDs, entitlements, App Groups, and version/build number relevant to the requested release scope, using current authorized evidence.
2. Review archive/TestFlight/App Store requirements for the requested delivery target; treat review as planning/review, not execution permission.
3. Check privacy labels/manifests and dSYM/crash-reporting requirements where applicable.
4. Classify critical-flow smoke evidence and rollback readiness as applicable, existing, unrun, or blocked; do not run checks without current authority.
5. Give a release-readiness decision only when requested and supported by applicable evidence; use the active release verdict vocabulary and preserve unavailable/unrun items as gaps. Otherwise report only scope-specific blockers and risks.

## Authority
Release verification and delivery are user-triggered. This skill does not authorize builds, tests, archives, signing, TestFlight/App Store uploads, rollout, rollback, or submission; check current task authority for each action.

## Output
- Release blockers within scope.
- Remaining risks.
- Verification required, completed, and still unrun.
- Release-readiness decision only when requested, using the active verdict vocabulary and evidence limitations.

## References
Resolve `DOC:` identifiers through the active task router in canonical
`reusable/baseline/docs/` or the project-root `docs/` mirror, not relative to this skill.
- `DOC:IOS_RELEASE_CHECKLIST.md`
- `DOC:CI_CD_QUALITY_GATES.md`
