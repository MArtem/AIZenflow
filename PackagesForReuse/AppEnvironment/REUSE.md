# AppEnvironment Reuse Guide

## Adoption Preconditions

1. Confirm a concrete need for shared, generic environment/runtime context and select this package only through the consumer's current package-adoption contract.
2. Verify product names, platform availability, API surface, and behavior against the selected package revision; this guide does not inspect package source or its manifest.
3. Keep environment definitions, URLs, credentials, feature flags, release decisions, and product fallbacks in the consuming project.
4. Pass only allowlisted, non-secret fields into shared snapshots. Do not expose complete process environments, argument lists, bundle dictionaries, credentials, tokens, cookies, backend secrets, or raw diagnostic dumps.
5. Follow the consumer's approved package location, target-membership, and project-file workflow. The reusable vault location does not select those choices.

## Fit

Use the intended contract for generic, allowlisted build/runtime/locale snapshots. Do not use it as configuration, networking, session, or feature-flag policy.

## Verification Status

Static review on 2026-11-27 found `Scripts/verify_package.sh` at SHA-256 `960e8d11ccfd646734d515ccb96015345b9be59fe79ae21248f9af27bc05e5b8` disabled before checks. This revision is `UNAVAILABLE`, was not executed, and provides no verification result. Do not invoke it. A future verification requires a reviewed available verifier revision and explicit authorization in the active task.
