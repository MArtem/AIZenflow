# AppGlassUI

## Intended role

AppGlassUI is intended to provide reusable SwiftUI glass-surface presentation and availability/fallback mechanics for app chrome. This documentation-only audit did not inspect the package manifest or implementation, so its exported APIs, target structure, platform availability, and behavior are unverified for any selected revision.

## When to consider it

Consider this package only when a consumer has a concrete need for reusable glass presentation mechanics. Confirm that the selected revision exports the required API and supports the consumer's deployment targets before adoption. Package presence alone does not mean a project uses or should use it.

Do not adopt it for product-specific layouts, semantic design tokens, content hierarchy, or one-off effects that are clearer in the consumer.

## Ownership boundary

The package's intended boundary is presentation mechanics. The consuming app owns semantic roles and colors, typography, spacing, layout, interaction behavior, accessibility labels and traits, contrast/readability, and the decision about which surfaces use a glass appearance. Glass is decorative and must not carry essential meaning or replace an interaction affordance. The consumer must provide a suitable fallback for the supported platform and appearance conditions.

## Adoption

Select an exact reviewed package revision, then follow the consuming project's package-adoption contract for source ownership, integration mode, target membership, rollback, and permitted verification. Check the selected revision's manifest, dependencies, exported symbols, and availability declarations before relying on any package capability. This guide does not prescribe a repository path, remote URL, project-file edit, or host-app verification command.

## Verification status

The verifier at Scripts/verify_package.sh, SHA-256 2c393fb9b8423c353f602923636e9e38b847272b79eeca1f675b0dc443d25f9a, is UNAVAILABLE. Static review confirms that it prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. The unreachable package-state cleanup and swift test tail were removed. Do not invoke this revision.

Future verification must be separately reviewed and explicitly authorized. It must use a fresh, uniquely owned scratch path, refuse to reuse existing state, and remove only the exact path it created after confirming containment.

## Further package guidance

- PackageContract.md describes the intended ownership and safety boundaries.
- REUSE.md describes consumer-governed adoption.
- USAGE.md summarizes the revision-specific adoption checks.
