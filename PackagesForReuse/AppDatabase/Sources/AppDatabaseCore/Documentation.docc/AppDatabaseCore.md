# ``AppDatabaseCore``

@Metadata {
    @DisplayName("AppDatabaseCore")
}

## Overview

Database backend/configuration/operation contracts shared by database adapters.

## Ownership

`AppDatabaseCore` is reusable infrastructure. It must expose mechanisms and stable contracts, not app-specific product decisions.

## Boundary Rules

- Feature repositories own queries and mapping.
- Avoid hidden umbrella dependencies.

## Testing

When an explicitly authorized package change adds or updates tests for this module or its adapters, keep them under `Tests/` in the same Swift package so the module can move with its test coverage.
