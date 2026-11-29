# ``AppFeatureFlags``

`AppFeatureFlags` is intended to provide generic feature evaluation, local override, rollout, and variant mechanisms. This page describes the intended contract; the current manifest and implementation were not inspected. Verify exact exports and behavior against the selected package revision before relying on them.

## Overview

The intended package surface supports runtime toggles, kill switches, local overrides, percentage rollouts, weighted variants, and snapshot validation without product-specific flag names or copy.

Feature flags are client-side behavior controls, not security boundaries. Do not use them to grant authorization, entitlements, payment access, or other protected capabilities; enforce those through authoritative server or platform policy.

## Cohort Privacy

When deterministic rollout bucketing is needed, the consumer may provide an opaque, privacy-approved stable cohort key. Do not expose that key through evaluation diagnostics or telemetry by default. The consumer owns whether an account-derived value is appropriate under its privacy policy.

## Persisted State

Snapshots and local overrides are intended to be non-secret and may become stale. The consumer owns their namespace, environment/account scope, precedence, expiry, and reset behavior. Do not persist credentials or raw user data. Verify the selected revision's persistence behavior before relying on it.

## Ownership

The package contract covers generic evaluation mechanics. Consumers own the flag catalog, remote configuration source, kill-switch policy, user-facing behavior, security decisions, telemetry, and cleanup dates. Source-specific integrations belong in consumer composition or separately governed helpers.

## Verification Status

Static review on 2026-11-28 found `Scripts/verify_package.sh` at SHA-256 `960e8d11ccfd646734d515ccb96015345b9be59fe79ae21248f9af27bc05e5b8` disabled before checks. This revision is `UNAVAILABLE`, was not executed, and provides no package-verification result. Do not run it. Future verification requires a reviewed available revision and explicit authorization in the active task.
