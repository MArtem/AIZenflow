# ``AppAppleAuthentication``

@Metadata {
    @DisplayName("AppAppleAuthentication")
}

## Overview

Normalized Sign in with Apple authorization and credential-state contracts.

## Ownership

`AppAppleAuthentication` is reusable infrastructure. It must expose mechanisms and stable contracts, not app-specific product decisions.

## Boundary Rules

- Server verification, account linking, and session policy stay in the consuming app/auth layer.

## Testing

When an explicitly authorized package change adds or updates tests for this module or its adapters, keep them under `Tests/` in the same Swift package so the module can move with its test coverage.
