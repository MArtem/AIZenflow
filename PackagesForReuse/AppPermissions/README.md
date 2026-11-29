# AppPermissions

## Intended role

AppPermissions is intended to provide reusable models and coordination for checking or requesting platform permissions. Exact APIs, state mapping, platform coverage, and runtime behavior are revision-specific and must be verified against the selected revision.

## When to consider it

Consider the package when multiple consumers need a shared boundary around permission state. A single native permission flow may be simpler for one capability.

## Ownership boundary

The consumer owns feature purpose, request timing, rationale and UI copy, fallback, target entitlements and usage descriptions, and product authorization. A permission grant does not establish identity or authorize a domain action.

## Correctness and privacy

Permission states and request outcomes vary across capability families and can change in system settings. Recheck current state before using a protected capability. Do not assume a previous snapshot is a durable grant or that a request succeeds. Verify partial-access and composite-result behavior against the selected revision.

Treat permission choices and raw platform errors as sensitive. Keep diagnostics coarse and allowlisted; keep user-facing explanations, retention, and export with the consumer.

## Adoption

Select an exact package revision and inspect its manifest and public declarations. Follow the consumer's adoption contract for integration and permitted verification. This document does not prescribe SwiftPM, a repository path, or project-file edits.

## Verification status

Automated package verification is unavailable in this distribution because the package script is intentionally disabled. It provides no verification result. Validate the selected revision using the consuming project's approved process.
