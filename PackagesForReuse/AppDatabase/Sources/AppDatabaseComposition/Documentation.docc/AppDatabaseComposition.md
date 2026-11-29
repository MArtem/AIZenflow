# ``AppDatabaseComposition``

@Metadata {
    @DisplayName("AppDatabaseComposition")
}

## Overview

Intended mechanisms for resolving a consumer-selected database backend and database managers.

## Ownership

`AppDatabaseComposition` is reusable infrastructure. It must expose mechanisms and stable contracts, not app-specific product decisions.

## Boundary Rules

- The consumer owns backend selection and persistence policy; composition resolves the decisions supplied by that consumer.
- Composition must not import app navigation or feature policy.

## Testing

When an explicitly authorized package change adds or updates tests for this module or its adapters, keep them under `Tests/` in the same Swift package so the module can move with its test coverage.
