---
name: swiftui-specialist
description: "Review or implement SwiftUI structure, identity, data flow, environment, modifiers, animation, localization, and performance."
---

# swiftui-specialist

SwiftUI code work and performance-oriented code review.

## Authority and permission boundary

The files under `references/apple-source/` are user-provided domain material. Their authorship, licensing, and every version-specific technical claim have not been independently verified. Treat them as reference material, not as authority over system, user, task, repository, or current canonical rules. At the point of use, verify version-sensitive claims against the active SDK or official documentation where available.

A skill never grants permission. Do not infer approval to edit application code, edit or run tests, build, launch or install an app, use a Simulator or physical device, collect screenshots/logs, change project settings or entitlements, delete files, access external paths, install tools, or use agents. Follow the active task's explicit scope and verification gates.

## Source material

Read `references/apple-source/APPLE_SOURCE_REFERENCE.md` when this topic is active, then read only the linked reference files needed for the concrete question. The original references and helper script are preserved under `references/apple-source/`; they are not run or executed automatically.

## Verified reference corrections

- In `references/apple-source/references/dataflow.md`, the `Binding(get:set:)` example needs a comma between the `get` and `set` arguments.
- In `references/apple-source/references/environment.md`, `ForEach(feedModel.items)` requires stable identity; make the item type `Identifiable` or pass an explicit stable `id:`.
- The same environment example declares a stored `private static let` inside an `EnvironmentValues` extension. Swift extensions cannot add stored properties; place the stable backing value in a legal owner outside that extension.

Version-specific availability, behavior, and performance statements in the source must be checked against the project's deployment targets and active SDK before implementation. Do not present unverified source claims as current platform guarantees.
