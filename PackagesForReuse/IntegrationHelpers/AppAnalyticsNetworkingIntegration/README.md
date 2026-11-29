# AppAnalyticsNetworkingIntegration

## Purpose

An optional integration helper intended to map selected network outcome metrics into analytics events while keeping the root packages decoupled. Confirm the selected revision's products, targets, API contract, and actual mapping before adoption.

## When it may fit

- A consumer intentionally uses compatible AppNetworking and AppAnalytics revisions.
- The consumer has defined which network outcomes and fields may be collected.
- The mapping can remain bounded and observe requests without changing transport behavior.

## When it may not fit

- The consumer cannot define the privacy boundary for request diagnostics.
- The selected dependency revisions are incompatible or this optional helper would become a root-package requirement.
- Product-specific authorization, retry, session, or analytics policy would need to move into the helper.

## Transport and ownership

The helper must not change request execution, retries, cancellation, authentication refresh, offline replay, or error propagation. Analytics failure must not change the request result or trigger a request retry. Confirm these requirements in the selected revision.

The consumer owns event taxonomy, endpoint classification, consent and enablement, sampling, destination, access, retention, deletion, and data classification. The helper must enforce its mapping boundary; redaction policy alone is not proof that values are safe.

## Privacy

Map only reviewed, bounded, non-sensitive metrics. Exclude raw error descriptions, request/response bodies, headers, tokens, full URLs and their path/query/fragment, user identifiers, and free-form server text by default. Any proposed field needs a documented purpose and privacy classification.

## Adoption and verification

Check exact dependency revisions, targets, API compatibility, and supported integration modes. Inspect the diagnostic flow to its analytics sink before relying on privacy or transport-isolation claims. Where authorized, verify allowlisted fields, absence of excluded values, and that analytics failure does not alter network outcomes. A disabled verifier is unavailable, not a pass.

## Related documentation

- [PackageContract.md](./PackageContract.md)
- [REUSE.md](./REUSE.md)
