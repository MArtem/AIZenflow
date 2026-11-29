---
name: ios-modular-architecture
description: Use this skill for iOS tasks that design, review, plan, or change module/package boundaries, dependency direction, shared ownership, or build impact in a large codebase. Trigger for direct modular-architecture guidance; ignore incidental mentions.
---

# iOS Modular Architecture

## Workflow
1. Map affected module boundaries and dependency direction from task-authorized evidence; do not scan unrelated modules.
2. Check for circular dependencies and app-specific logic leaking into shared modules.
3. Evaluate whether extraction solves a real current problem.
4. Assess build-time and developer-workflow impact from current evidence; label impact as measured or estimated, and do not run builds without current authorization.
5. Identify existing owners/reviewers for affected high-risk areas; do not invent team roles or review processes.

## Output
- Boundary findings.
- Dependency risks.
- Recommended module/API target state.
- Build/developer-experience impact, labeled as measured or estimated.

## References
Resolve `DOC:` identifiers through the active task router in canonical
`reusable/baseline/docs/` or the project-root `docs/` mirror, not relative to this skill.
- `DOC:MODULAR_ARCHITECTURE_STANDARD.md`
- `DOC:DEVELOPER_EXPERIENCE_STANDARD.md`
- `DOC:CODE_OWNERSHIP_AND_REVIEW_POLICY.md`
