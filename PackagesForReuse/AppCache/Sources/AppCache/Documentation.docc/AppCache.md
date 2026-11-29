# ``AppCache``

@Metadata {
    @DisplayName("AppCache")
}

## Overview

Memory and file-backed generic cache support. The exact API, expiration, filesystem, and resource behavior must be verified against the selected package revision.

## Ownership

`AppCache` is reusable infrastructure. It must expose mechanisms and stable contracts, not app-specific product decisions.

## Boundary Rules

- Do not cache full-resolution media in UI rows.
- Cache expiry and storage policy must be explicit.
- File cleanup must be confined to cache-owned entries, avoid symbolic-link traversal, and leave unrelated files or directories untouched. Use a dedicated cache directory and verify the selected revision's actual behavior.

## Testing

Package-level tests for this module or its adapters must live under `Tests/` in the same Swift package so the module can be moved with its test coverage.
