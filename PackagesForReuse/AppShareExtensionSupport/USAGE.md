# AppShareExtensionSupport Usage Guide

## Purpose

Use this guidance when evaluating reusable mechanics for importing content shared through an iOS share extension and transferring accepted items to a containing app. Confirm the exact API and behavior in the selected package revision before using them.

## Input handling

Treat `NSItemProvider` results, URLs, and imported files as untrusted. Define and enforce accepted source, type, size, count, duration, dimensions, and encoding before persistence or downstream use. Reject unsupported or malformed items safely, and do not treat import success as permission for a product action.

## Ownership and handoff

The consuming app owns its App Group identifier and entitlements, persisted schema and compatibility policy, data protection, retention and cleanup, product models, authentication, publishing, and user experience. The extension and containing app must agree on serialization and on cross-process access, concurrent updates, retry, duplicate delivery, interruption, and removal semantics.

## Integration guidance

1. Confirm target support, required entitlements, public API, and dependencies in the chosen revision.
2. Use package APIs at the integration point that owns the relevant target and product policy.
3. Add app-local coordination only where a concrete lifecycle, target-composition, or ownership boundary requires it.
4. Keep generic, entity-agnostic behavior in the reusable package only when that behavior is supported by its public contract; keep product-specific behavior in the consuming app.
5. Define how incomplete writes, corrupt data, unavailable shared storage, and cleanup failures are surfaced. Do not expose an item as ready until the selected persistence contract confirms it is complete and available to the intended process.

## Verification

Inspect the exact selected revision and use only verification commands that are present, enabled, and safe. A disabled verifier or a documentation statement is not a verification result.
