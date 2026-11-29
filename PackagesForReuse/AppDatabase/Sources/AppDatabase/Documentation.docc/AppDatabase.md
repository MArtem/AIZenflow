# ``AppDatabase``

@Metadata {
    @DisplayName("AppDatabase")
}

## Overview

Compatibility umbrella for database targets only.

## Ownership

`AppDatabase` is reusable infrastructure. It must expose mechanisms and stable contracts, not app-specific product decisions.

## Boundary Rules

- Do not add unrelated re-exports.

## Testing

When an explicitly authorized package change adds or updates tests for this module or its adapters, keep them under `Tests/` in the same Swift package so the module can move with its test coverage.
