---
name: ios-platform-capabilities
description: "Use for scoped iOS platform-capability design, review, implementation, or direct guidance involving notifications, background tasks, widgets, Live Activities, App Intents, Siri, Shortcuts, Spotlight, associated domains, App Groups, share/document extensions, entitlements, provisioning, and system-service availability. Incidental mentions alone do not trigger this route."
---

# iOS Platform Capabilities

## Required Context
Read:

Resolve `DOC:` identifiers through the active task router in canonical
`reusable/baseline/docs/` or the project-root `docs/` mirror, not relative to this skill.
- `DOC:APPLE_PLATFORM_CAPABILITIES_STANDARD.md`
- `DOC:IOS_APP_LIFECYCLE_BACKGROUND_STANDARD.md`
- `DOC:knowledge/global/ios/APPLE_CAPABILITIES_AND_EXTENSIONS.md`
- framework-specific official documentation for the capability

## Workflow
1. Resolve product behavior, supported iPhone/iPad versions, and fallback from current requirements and task context; preserve unknowns rather than guessing.
2. Identify the applicable framework and target, entitlement/provisioning, identifiers/domains, App Group, account/server, and privacy prerequisites for the selected capability.
3. Assign app/extension/shared-data ownership and lifecycle.
4. Classify applicable static, permitted iPhone Simulator, service, and distribution evidence. Apply `DOC:CURRENT_USER_OVERRIDES.md`: omit iPad, physical-device and actual VoiceOver checks from plans and gates; retain excluded evidence as `OMITTED_BY_USER`, never PASS. Do not remove supported-platform implementation requirements.
5. When a real design choice remains, compare viable native capability alternatives and explain UX, scheduling, privacy, reliability, and maintenance tradeoffs.
6. Review applicable stale/missing data, denied permission, disabled capability, relaunch, and system-controlled scheduling. Execute runtime, service, build or test checks only with current authorization; otherwise report them as not run and retain the evidence gap.

## Guardrails
- Compiling an API does not prove capability configuration.
- Push and background scheduling are hints, not guaranteed execution.
- Extension targets must remain bounded and independently lifecycle-safe.
- External routes and payloads are untrusted input.
- Do not simulate device/service evidence and label it real.

## Output
Report scope-relevant behavior, supported versions/fallback, prerequisites, target/data ownership, lifecycle, evidence classes, and blocked external requirements. Include alternatives only when a design choice remains and a capability matrix when multiple targets, capabilities, or evidence classes need comparison.
