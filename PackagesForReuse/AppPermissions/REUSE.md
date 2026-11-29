# AppPermissions Reuse Guide

## Consumer adoption

1. Identify a concrete shared permission-state need and select an exact package revision.
2. Define the feature purpose, request timing, rationale, fallback, and product authorization in the consumer.
3. Verify the actual state and request semantics for each capability, including partial access, denied/restricted states, and changes made in system settings.
4. Confirm target-specific framework availability, entitlements, and privacy usage descriptions for the consuming app.
5. Recheck current permission state before capability use; do not treat an earlier snapshot or request outcome as a durable grant.
6. Keep platform error mapping, user education, diagnostics, retention, and export policy with the consumer.

This guide does not select a repository path, SwiftPM/source integration mode, permission copy, or project edit.

## Verification status

Automated package verification is unavailable in this distribution because the script is intentionally disabled. Do not treat invoking it as evidence of verification; select checks for the exact package revision under the consuming project's approved process.
