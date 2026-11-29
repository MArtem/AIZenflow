# ``AppShareExtensionSupport``

@Metadata {
    @DisplayName("AppShareExtensionSupport")
}

## Overview

This package area concerns reusable share-item import and handoff from an extension to its containing app. The exact public API, supported inputs, persistence format, and guarantees depend on the selected source revision and must be verified there.

## Ownership

Reusable infrastructure may provide generic import and handoff mechanics. The containing app owns its App Group identifier and entitlements, item schema and compatibility, input policy, data classification and protection, retention, user experience, product mapping, and downstream authorization.

## Boundary rules

- Treat provider values, URLs, and imported files as untrusted input. Validate source, type, size, count, duration, dimensions, and encoding before persistence or use.
- Define safe destination naming, partial-write handling, cross-process access, retry, duplicate delivery, interruption, removal, and cleanup semantics.
- Do not infer same-identifier replacement, revision history, claim/ack behavior, atomicity, or corruption recovery from an API or type name. Confirm those guarantees in the exact revision and document the contract for both extension and containing app.
- If a revision supports quarantine, define its access control, privacy, retention, and recovery behavior; quarantine is not a substitute for input validation.
- Keep product-specific models and decisions outside the reusable package.

## Verification guidance

Package-level verification should exercise the import limits, persistence contract, cross-process behavior, and failure cases claimed by the selected revision. Confirm that the relevant test target and verification commands exist and are enabled before relying on their results.
