# AppFeatureFlags Reuse Guide

## Adoption Preconditions

1. Confirm a consumer need for runtime evaluation or rollout and select this package only through the consumer's current package-adoption contract.
2. Check product, target, API, persistence, and evaluation semantics against the selected package revision; this guide does not inspect its manifest or implementation.
3. Never use client-side flags as authorization, entitlement, payment, or other security enforcement. Keep authoritative checks in the server or platform policy.
4. Use a privacy-approved opaque cohort key when deterministic bucketing is needed. Do not export the stable identifier through diagnostics or telemetry by default.
5. Treat stored snapshots and overrides as non-secret, potentially stale state. The consumer must choose namespace, environment/account scope, precedence, expiry, and reset behavior.
6. Keep the catalog, remote source, kill-switch policy, user-facing behavior, analytics, and cleanup dates in the consuming project.

## Fit

Use the intended generic evaluation and rollout mechanisms for optional product behavior. Keep permanent behavior and product-specific policy outside the reusable package.

## Local Integration

Follow the consumer's approved package location, integration mode, target membership, and project-file workflow. Presence in a reusable vault does not select or authorize adoption.

## Verification Status

Static review on 2026-11-28 found `Scripts/verify_package.sh` at SHA-256 `960e8d11ccfd646734d515ccb96015345b9be59fe79ae21248f9af27bc05e5b8` disabled before checks. This revision is `UNAVAILABLE`, was not executed, and provides no verification result. Do not invoke it. A future verification requires a reviewed available verifier revision and explicit authorization in the active task.
