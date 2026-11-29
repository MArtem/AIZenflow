# Reuse Guide — AppShareExtensionSupport

## Package identity

- Package name: `AppShareExtensionSupport`
- Intended area: reusable share-extension import and handoff mechanics.

Confirm the package manifest, public products, supported targets, and APIs in the exact source revision before integration. This guide does not establish that a particular revision is buildable or verified.

## Adoption

1. Identify the concrete share-extension flow and the owning extension and containing-app targets.
2. Review the selected package revision, its dependencies, public API, target requirements, and data flow.
3. Define the App Group identifier and entitlements, input limits, item schema and compatibility, data-protection level, retention, and failure behavior in the consuming app's architecture.
4. Confirm the extension and containing app agree on serialization, concurrent access, retries, duplicate delivery, interrupted writes, and removal.
5. Integrate only the needed package capabilities. Keep product-specific models, policy, routes, UI copy, authentication, and downstream actions in the consuming app.
6. Verify the selected revision with commands that are present, enabled, and safe. A disabled verifier is not evidence of success.

## When not to adopt

Do not integrate this package without a concrete share-extension or cross-process handoff need. Reassess the boundary if the required behavior depends on product-specific policy or if the revision cannot satisfy the app's platform, data-protection, or reliability requirements.
