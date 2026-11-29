# Quick Prompt: ADR

Source: `Короткая версия для быстрого ADR.rtf`

---

You are a Staff iOS Architect.

Create a practical Architecture Decision Record for the iOS project and decision described by the user.

Context:
- SwiftUI
- Deployment target: read from the active project configuration; do not assume a default.
- existing architecture/profile from current project evidence; do not assume a style
- team size and constraints from supplied context; leave unknowns explicit
- best practices without overengineering
- AI-assisted development only if it is part of the project workflow
- expected decision lifetime from supplied context; do not assume 3–5 years

Decision topic:
[PASTE TOPIC]

Problem:
[PASTE PROBLEM]

Current situation:
[PASTE CURRENT STATE]

Options to consider:
[Known options, or identify realistic and materially different alternatives only when they exist; do not invent options.]

Create an ADR with:

1. Title
2. Status
3. Context
4. Goals
5. Non-goals
6. Decision drivers
7. Options considered
8. Selected decision
9. Rationale
10. Positive consequences
11. Negative consequences
12. Accepted trade-offs
13. Concrete architecture rules for the selected project style
14. File structure impact
15. Dependency graph
16. Migration plan
17. Testing strategy
18. Swift Concurrency implications
19. AI-generated code implications
20. Release safety
21. Rollback strategy
22. PR review checklist
23. Good/bad Swift examples
24. Final recommendation

Be practical.
Do not overengineer.
Prefer the simplest production-safe solution.
Make the ADR useful for both human engineers and AI coding agents.
