# ``AppBranding``

@Metadata {
    @DisplayName("AppBranding")
}

## Overview

Brand theme and token contracts for UI composition.

## Ownership

`AppBranding` is reusable infrastructure. It must expose mechanisms and stable contracts, not app-specific product decisions.

## Boundary Rules

- Product-specific brand variants stay in consumer-owned modules unless a documented package-promotion decision adds a reusable contract.

## Testing

When an explicitly authorized package change adds or updates tests for this module or its adapters, keep them under `Tests/` in the same Swift package so the module can move with its test coverage.
