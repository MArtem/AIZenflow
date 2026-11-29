# ``AppAnalyticsCore``

@Metadata {
    @DisplayName("AppAnalyticsCore")
}

## Overview

Event, domain, collector, and in-memory/no-op analytics contracts without navigation, networking, or push dependencies.

## Ownership

`AppAnalyticsCore` is reusable infrastructure. It must expose mechanisms and stable contracts, not app-specific product decisions.

## Boundary Rules

- Adapters depend on core, never the reverse.
- Attribute names and values must follow the package-owned contract. Emitted data must follow the consuming app's approved consent, privacy, and redaction policy; never send secrets or raw user payloads.

## Testing

When an explicitly authorized package change adds or updates tests for this module or its adapters, keep them under `Tests/` in the same Swift package so the module can move with its test coverage.
