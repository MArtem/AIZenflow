# ``AppSwiftDataDatabase``

@Metadata {
    @DisplayName("AppSwiftDataDatabase")
}

## Overview

SwiftData-backed database adapter for projects that choose SwiftData.

## Ownership

`AppSwiftDataDatabase` is reusable infrastructure. It must expose mechanisms and stable contracts, not app-specific product decisions.

## Boundary Rules

- SwiftData-specific behavior stays isolated in this adapter.

## Testing

When an explicitly authorized package change adds or updates tests for this module or its adapters, keep them under `Tests/` in the same Swift package so the module can move with its test coverage.
