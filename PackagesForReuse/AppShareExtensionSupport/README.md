# AppShareExtensionSupport

## Purpose

Reusable guidance and package capability area for importing content shared through an iOS share extension and handing accepted items to a containing app. The package is intended to keep generic import mechanics separate from product-specific decisions.

Treat every concrete API and behavior as revision-bound. Before depending on an importer, store, quarantine operation, or durability guarantee, inspect the exact package source revision and confirm its implementation and supported targets.

## Responsibility boundary

The reusable package may provide generic import and handoff mechanics. The containing app owns:

- App Group identifiers, entitlements, and access policy.
- Item schema, compatibility, and product mapping.
- Input limits and validation policy for the product's accepted content.
- User experience, authentication, publishing, and downstream actions.
- Data classification, file protection, retention, cleanup, and failure presentation.

Treat share-extension items, provider data, URLs, and imported files as untrusted. Validate their source, type, size, count, duration, dimensions, and encoding before persistence or use. A successful import does not grant permission to display, publish, or act on the content.

## When it may fit

- An app needs a share-extension flow that transfers accepted items to its containing app.
- The integration can define and enforce clear input, persistence, ownership, and cleanup rules.

## When it does not fit

- There is no share-extension or cross-process handoff requirement.
- The desired behavior is product-specific feed, card, or destination mapping that belongs in the containing app.
- The exact package revision cannot meet the app's target, data-protection, or failure-handling requirements.

## Adoption checklist

Before integrating a selected revision, confirm its public API, supported targets, required entitlements, accepted input types and limits, persisted schema and compatibility, cross-process behavior, interruption and retry semantics, cleanup, and failure reporting. Confirm that any verifier is enabled and safe before relying on it; a disabled verifier is not a pass.

## Related contract

See [PackageContract.md](./PackageContract.md) for trust, ownership, persistence, and failure requirements.
