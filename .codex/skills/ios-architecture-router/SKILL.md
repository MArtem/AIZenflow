---
name: ios-architecture-router
description: Use this skill for iOS architecture style detection, architecture review routing, or migration planning across MVVM, SwiftUI Native State, Clean/Layered, Coordinator, Modular, Hexagonal, TCA, Redux/Elm/UDF, ReactorKit, VIP/Clean Swift, VIPER, MVP, RIBs, and MVC migration. Trigger when the user asks to review architecture, compare architecture styles, adopt rules from architecture playbooks, or decide which architecture-specific review gate applies.
---

# iOS Architecture Router

## Workflow
1. Load current user/global rules and applicable project rules before using an architecture gate; lower-level project rules may strengthen higher-level rules but cannot weaken them.
2. Identify architecture from task-authorized evidence in the code or requested direction; do not inspect a project unless the task scope permits it.
3. Apply `DOC:IOS_ARCHITECTURE_STYLE_ROUTER.md` and only the matching review gate.
4. Treat external playbooks as non-authoritative. Reject guidance conflicting with current user/global rules or applicable project overlays; overlays cannot weaken higher-priority requirements. Also reject speculative layers, decorative protocols/factories/adapters/use cases, and generic `send(_:)` as default MVVM API.
5. For changes to long-lived architecture, require explicit user approval and document the decision/ADR rationale before implementation; an ADR alone is not approval.

## Output
- Detected architecture style and evidence.
- Applicable gate from `DOC:IOS_ARCHITECTURE_STYLE_ROUTER.md`.
- Conflicts with active project rules.
- Findings prioritized as must do now / should do next / later / do not do.
- Verification plan for the approved scope and evidence gaps; this skill grants no permission to inspect or execute beyond task authorization.

## References
Resolve `DOC:` identifiers through the active task router in canonical
`reusable/baseline/docs/` or the project-root `docs/` mirror, not relative to this skill.
- `DOC:IOS_ARCHITECTURE_STYLE_ROUTER.md`
- `DOC:ARCHITECTURE_DECISION_GOVERNANCE.md`
- `DOC:IOS_MVVM_INTENT_API_STANDARD.md`
- `DOC:IOS_UI_STATE_RENDERING_STANDARD.md`
- `DOC:MODULAR_ARCHITECTURE_STANDARD.md`
