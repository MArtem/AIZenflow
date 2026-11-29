# AppGlassUI Package Contract

This document defines the intended package contract. The current package manifest and implementation were not inspected in this documentation-only audit, so package structure, exports, platform availability, and fallback behavior are unverified for a selected revision. Confirm integration-critical claims against that revision before relying on them.

## Intended Package Role

`AppGlassUI` is intended to provide reusable SwiftUI glass-surface and availability/fallback mechanics for app chrome. It does not own product layouts, semantic color tokens, content hierarchy, or decisions about which surfaces should use a glass appearance.

## Intended Standalone Requirements

The package is designed for one-folder reuse with its own sources, documentation, tests, and scripts. Verify the selected revision's manifest and dependencies before adopting it; this audit does not verify standalone packaging.

## Dependency And Composition Boundary

Do not add sibling-package dependencies or product-specific policy to the root package. If a consumer composes glass presentation with another reusable package, place that composition in consumer code or a separately governed optional integration helper outside this package. This contract does not prescribe a repository path or project-file edit.

## Consumer-Owned Presentation

The consumer owns semantic roles, colors, typography, spacing, layout, interaction behavior, accessibility labels, contrast/readability, and the decision to use glass at all. Glass is decorative presentation and must not replace semantic information or an essential interaction affordance. Provide an appropriate fallback when the selected revision or platform cannot supply the intended effect.

## Current Verification Status

Static review on 2026-11-28 of `Scripts/verify_package.sh` at SHA-256 `2c393fb9b8423c353f602923636e9e38b847272b79eeca1f675b0dc443d25f9a` confirms that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; it was not executed and no package-verification result exists. Its unreachable cleanup of package `.swiftpm`/`.build` state and `swift test` tail were removed. Do not invoke this revision.

Any future verifier must use a fresh, uniquely owned scratch path outside the package, refuse to reuse an existing target, and remove only the exact path it created after confirming containment. It must fail closed if ownership is uncertain. A future verification requires a reviewed available verifier and explicit authorization in the active task.
