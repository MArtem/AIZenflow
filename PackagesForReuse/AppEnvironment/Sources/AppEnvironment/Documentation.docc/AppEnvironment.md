# ``AppEnvironment``

`AppEnvironment` is intended to provide privacy-conscious snapshots of generic build, runtime, and locale context. This page describes the intended contract; the current manifest and implementation were not inspected in this documentation-only audit. Confirm exports, availability, and behavior against the selected package revision before relying on this page.

## Overview

The intended reusable surface includes:

- ``EnvironmentKind`` for development, staging, production, or custom classification;
- ``AppBuildInfo`` for selected allowlisted build metadata;
- ``AppRuntimeFlags`` for generic simulator, test, UI-test, and preview context;
- ``AppLocaleContext`` for locale, time-zone, and calendar identifiers;
- ``AppEnvironmentSnapshot`` as the composed value.

The package contract does not assign API base URLs, feature flags, or product-specific behavior to this package. Keep those decisions in consumer composition or a separately governed integration layer.

## Standalone Intent

The package is designed for one-folder reuse. Confirm the selected revision's manifest and dependencies before adopting it; this documentation does not verify standalone packaging.

## Privacy Boundary

The intended contract limits snapshots and diagnostics to allowlisted values. Do not expose or store complete process environment variables, process arguments, bundle information dictionaries, credentials, tokens, cookies, backend secrets, or raw diagnostic dumps. Verify the selected revision enforces these limits before relying on them.

## Synchronous Launch Usage

The intended API includes a synchronous route for generic runtime flags when an app entry point cannot `await` during initialization. The example is illustrative; confirm exact names and availability against the selected package revision.

```swift
let flags = ProcessRuntimeFlagsProvider.makeRuntimeFlags()
```

Use generic runtime flags only; product-specific launch switches remain consumer-owned.

## Verification Status

Static review on 2026-11-27 found `Scripts/verify_package.sh` at SHA-256 `960e8d11ccfd646734d515ccb96015345b9be59fe79ae21248f9af27bc05e5b8` disabled before checks. This revision is `UNAVAILABLE`, was not executed, and provides no package-verification result. Do not run it. A future verifier run requires a reviewed available revision and explicit authorization in the active task.
