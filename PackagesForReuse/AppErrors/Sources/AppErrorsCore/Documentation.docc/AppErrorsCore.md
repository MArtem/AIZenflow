# ``AppErrorsCore``

@Metadata {
    @DisplayName("AppErrorsCore")
}

## Evidence Boundary

This page describes the intended reusable contract. The current package manifest and implementation were not inspected in this documentation-only audit; verify exact exports and behavior against the selected revision.

## Overview

The intended core includes reusable error descriptors, categories, severity/reporting metadata, message-catalog boundaries, and manager contracts without source-specific networking dependencies.

## Ownership

`AppErrorsCore` is intended to expose mechanisms and stable contracts, not product decisions. Consuming projects own final copy, escalation policy, telemetry, and feature-specific recovery.

## Boundary Rules

- Use a separately governed adapter for source-specific error mapping.
- UI should consume approved presentable descriptors rather than raw transport errors.
- Do not include sensitive response data or raw error descriptions in shared diagnostics by default.

## Testing

When an active task explicitly authorizes package test work, keep tests inside the selected package's test target so they can travel with the package. This guidance does not authorize adding or running tests.

## Verification Status

Static review on 2026-11-28 found the package verifier at SHA-256 `2c393fb9b8423c353f602923636e9e38b847272b79eeca1f675b0dc443d25f9a` disabled before checks. It was not executed and provides no verification result. Do not run this revision; future verification requires a reviewed available verifier and explicit authorization in the active task.
