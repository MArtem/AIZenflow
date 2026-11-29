# ``AppConfiguration``

@Metadata {
    @DisplayName("AppConfiguration")
}

## Overview

Generic configuration snapshot, store, remote provider, and manager for app-owned payloads.

## Ownership

`AppConfiguration` is reusable infrastructure. It must expose mechanisms and stable contracts, not app-specific product decisions.

## Boundary Rules

- Payload types, product defaults, and rollout choices stay in consumer-owned layers.
- Stores must document concurrency and persistence behavior.

## Testing

When an explicitly authorized package change adds or updates tests for this module or its adapters, keep them under `Tests/` in the same Swift package so the module can move with its test coverage.
