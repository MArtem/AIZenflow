# AppFeatureFlags Package Contract

This document defines the intended package contract. The current manifest and implementation were not inspected in this documentation-only audit, so the listed APIs, platform support, and behavior are not verified for a selected revision. Confirm integration-critical claims against that revision before relying on them.

## Intended standalone requirements

`AppFeatureFlags` must remain a single-folder standalone package.

It must not contain:

- sibling path dependencies;
- imports of other SDK packages;
- product-specific feature keys;
- UI strings;
- analytics/networking/configuration dependencies.

## Public responsibility

The intended package surface is limited to generic feature-flag evaluation primitives:

- keys;
- values;
- snapshots;
- local overrides;
- percentage rollout;
- weighted variants;
- evaluation diagnostics;
- snapshot validation before runtime activation;
- persistence for snapshots and local overrides (the mechanism is revision-dependent and not verified here).

## Integration policy

Remote configuration, analytics, logging, diagnostics, and session-specific flag contexts belong in consumer composition or separately governed optional integration helpers.

## Privacy policy

Evaluation diagnostics must not include raw user data. A stable cohort key is permitted only as input for deterministic bucketing; use an opaque, privacy-approved value, and do not export it through evaluation diagnostics or telemetry by default. Feature flags are not authorization, entitlement, payment, or other security controls.

## Persistence policy

Persisted snapshots and local overrides must contain no secrets or raw user data. The consumer owns app/environment/account namespace, precedence, staleness, expiry, and reset behavior so stored values cannot silently cross consumer or identity boundaries. Verify the selected revision follows this policy before relying on persistence.

## Validation policy

- Empty keys are rejected for local overrides and snapshots.
- Snapshot dictionary keys must match their contained `FeatureFlag.key`.
- Rollout percentages outside `0...100` are rejected instead of silently clamped.
- A consumer may provide an opaque, privacy-approved stable cohort identifier only when deterministic distribution is required; never use it as authorization or export it by default.


## Iteration Standards Hardening

This package follows the hardened single-folder standalone rules:

- DocC is source-owned: `Sources/AppFeatureFlags/Documentation.docc/`.
- Any future authorized verifier must create a fresh unique scratch path inside the consuming worktree and outside the package; it may remove only the exact owned path after confirming containment, and must fail closed if ownership is uncertain.
- The package has no sibling path dependencies and no imports of sibling SDK modules.
- Multi-target package layouts are allowed only when every target, test, fixture, script, and documentation file remains inside this package folder.
- Swift source and package metadata must not contain unresolved template placeholders.


## Current verification status

Static review on 2026-11-28 of `Scripts/verify_package.sh` at SHA-256 `960e8d11ccfd646734d515ccb96015345b9be59fe79ae21248f9af27bc05e5b8` confirms that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; it was not executed and no package-verification result exists. Its unreachable fixed scratch cleanup and test tail were removed. Do not invoke this revision. Any future verification requires a reviewed available verifier and explicit authorization in the active task.
