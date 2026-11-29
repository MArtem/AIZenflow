# AppGlassUI Usage Guide

## Purpose

AppGlassUI is intended for reusable SwiftUI glass-surface presentation and availability/fallback mechanics. Its actual manifest, exports, platform support, and runtime behavior are revision-specific and were not verified in this documentation-only audit.

## Consumer adoption

1. Start with a concrete consumer requirement; the package's presence in a repository is not an adoption decision.
2. Select an exact package revision and inspect its manifest, dependencies, source, exported API, and availability declarations.
3. Follow the consumer's package-adoption contract for source ownership, integration mode, target membership, rollback, and permitted checks.
4. Keep semantic roles, design tokens, layout, content hierarchy, accessibility, contrast/readability, interaction behavior, and product decisions in the consuming app.
5. Treat glass as decorative presentation. Preserve essential information and interaction affordances when glass or its fallback is unavailable.

Do not infer package paths, project-file edits, remote publishing instructions, or host-app verification commands from this guide.

## Verification status

Scripts/verify_package.sh at SHA-256 2c393fb9b8423c353f602923636e9e38b847272b79eeca1f675b0dc443d25f9a is UNAVAILABLE; it prints a disabled notice and exits before checks. It was not executed, and no package-verification result exists. Do not invoke this revision. Any future verification needs a reviewed available verifier and explicit authorization for the active task.
