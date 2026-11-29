# ``AppErrors``

@Metadata {
    @DisplayName("AppErrors")
}

`AppErrors` is intended to provide a compatibility-facing surface for generic error semantics. This page describes the package contract, not verified exports: the current manifest and implementation were not inspected in this audit.

## Architecture Boundary

The intended root-package boundary keeps reusable error semantics independent of networking and analytics. Source-specific mappings, including networking error adapters, belong in consumer composition or a separately governed integration helper. This audit does not verify whether a compatibility product re-exports any adapter; confirm that boundary against the selected revision before relying on it.

## Ownership

The package is intended to own generic error mechanisms and their reusable documentation. Consuming projects own product policy, final localized copy, support escalation, privacy choices, and feature-specific recovery.

## Verification Status

Static review on 2026-11-28 found `Scripts/verify_package.sh` at SHA-256 `2c393fb9b8423c353f602923636e9e38b847272b79eeca1f675b0dc443d25f9a` disabled before checks. This revision is `UNAVAILABLE`, was not executed, and provides no package-verification result. Do not run it. Future verification requires a reviewed available revision and explicit authorization in the active task.
