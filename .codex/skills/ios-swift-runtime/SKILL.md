---
name: ios-swift-runtime
description: Use for Swift language, compiler, ARC, ownership, generics, protocols, existentials, macros, unsafe memory, interoperability, public API, ABI, module stability, or binary compatibility work. Trigger when the task depends on Swift semantics rather than only app architecture.
metadata:
  version: "1.0"
  last_reviewed: "2026-11-29"
  provenance: Local governed skill in AIZenflowDocumentation; upstream text is reference data, not local authority.
---

# iOS Swift Runtime

## Required Context
Follow active global bootstrap/router startup: read mandatory Level 0 once, then only task-relevant routes.
Resolve `DOC:` identifiers through the active task router in canonical
`reusable/baseline/docs/` or the project-root `docs/` mirror, not relative to this skill.
- `DOC:IOS_PLATFORM_SCOPE_AND_KNOWLEDGE_POLICY.md`
- `DOC:knowledge/global/ios/SWIFT_LANGUAGE_RUNTIME_AND_API_DESIGN.md`
- `DOC:IOS_CONCURRENCY_RUNTIME_STANDARD.md` when concurrency, isolation, sendability, or compiler diagnostics are in scope
- affected module build settings and public interfaces only when the semantic/API question depends on them and project scope permits inspection

## Workflow
1. Record compiler version/language mode when behavior or diagnostics depend on them, SDK/deployment target for availability, and module/distribution boundary for compatibility.
2. Identify the semantic question: value/reference identity, ownership, dispatch, generic/existential behavior, unsafe memory, interoperability, macro expansion, or compatibility.
3. When a real design choice remains, compare the smallest viable designs and state call-site, evolution, performance, and ownership tradeoffs.
4. Inspect actual consumers and generated interfaces/expansion when relevant.
5. Implement only when current task authority includes the code change and relevant invariants and compatibility expectations are explicit.
6. Select only claim-relevant compile, consumer-build, memory, benchmark, or binary evidence permitted by the current task; distinguish required-but-unrun or unavailable evidence.

## Guardrails
- Do not infer allocation or dispatch from syntax alone.
- Do not add protocols or type erasure without a real boundary.
- Follow the strict canonical ownership rule: do not use `@unchecked Sendable`, `nonisolated(unsafe)`, `@preconcurrency`, warning suppressions, or blanket/fake `@MainActor`. Existing occurrences block migration until replaced with real isolation or immutable `Sendable` values.
- Do not expose implementation types or compiler-specific attributes casually.
- Distinguish source, semantic, module, and ABI compatibility.

## Output
Report the semantic model; alternatives when a real design choice exists; ownership/compatibility risks; affected in-scope consumers; and evidence requirements/status.
