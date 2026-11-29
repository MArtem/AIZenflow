---
name: ios-build-system
description: Use for Xcode build graphs, targets, schemes, xcconfig, build settings, modules, linker or dyld failures, SwiftPM, plugins, macros, XCFrameworks, binary distribution, build performance, dependency supply chain, licenses, or SBOM work.
---

# iOS Build System

## Required Context
Resolve `DOC:` identifiers through the active task router in canonical
`reusable/baseline/docs/` or the project-root `docs/` mirror, not relative to this skill. Read only references relevant to the actual subtask:
- `DOC:DEPENDENCY_POLICY.md` for dependency adoption, update, removal, or supply-chain/SBOM work.
- `DOC:CI_CD_QUALITY_GATES.md` for workflow or CI verification changes.
- `DOC:knowledge/global/ios/XCODE_BUILD_BINARY_AND_SUPPLY_CHAIN.md` for build graph, settings, binary, linking, dependency, or performance work.
For authorized project-level diagnosis or changes, identify the exact project/workspace and affected target/configuration/destination from the task scope and supplied evidence. Do not inspect unrelated project state; unavailable or unnecessary facts remain UNKNOWN.

## Workflow
1. For authorized project-level diagnosis or change, record relevant Xcode/toolchain, target, configuration, destination, architecture, package resolution, and signing context; omit unrelated facts and keep unavailable values UNKNOWN.
2. Trace the affected build-graph edge for project diagnosis or change: source, resource, generated output, script, module, library, embed, sign, or package product.
3. For a proposed change, compare viable corrections and material structural/dependency/toolchain tradeoffs; do not invent unrelated alternatives.
4. Inspect effective settings and artifact contents only for the affected target/configuration and only when authorized; do not rely on Xcode UI state alone.
5. Review affected executable dependency surfaces, licenses, privacy manifests, advisories, and transitive changes when dependency or supply-chain risk is in scope.
6. Verify clean/incremental build, archive, consumer, or artifact properties only when authorized and required.

## Guardrails
- Keep DerivedData, caches, logs, and temporary artifacts inside the approved sandbox.
- Do not expose secrets through settings dumps or logs.
- Do not resolve build failures by broad target membership, duplicate embedding, or disabling safety checks without cause.
- Do not add a dependency before ownership and removal cost are justified.
- Do not resolve/fetch dependencies or toolchains, or run build, test, archive, signing, or device actions unless separately authorized by the current task.

## Output
Report the supported cause or remaining uncertainty, selected fix/recommendation, material alternatives, applicable compatibility/supply-chain impact, and exact verification scope including unrun, excluded, or unknown evidence.
