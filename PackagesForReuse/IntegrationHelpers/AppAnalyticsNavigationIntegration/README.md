# AppAnalyticsNavigationIntegration

## Purpose

An optional integration helper intended to map selected navigation diagnostics into analytics events while keeping the root packages decoupled. Confirm the selected revision's products, targets, API contract, and actual mapping before adoption.

## When it may fit

- A consumer intentionally uses compatible AppNavigation and AppAnalytics revisions.
- The consumer has defined which navigation events and fields may be collected.
- The mapping can remain bounded, explicit, and free of product-specific policy.

## When it may not fit

- The consumer does not collect navigation telemetry or cannot define its privacy boundary.
- The selected dependency revisions are incompatible or the helper would make either root package depend on this optional integration.
- Product-specific authorization, consent, routing, or analytics policy would need to move into the helper.

## Ownership and privacy

The consumer owns event taxonomy, consent and enablement, sampling, destinations, retention, deletion, and data classification. Map only reviewed, bounded, non-sensitive fields. Exclude route parameters, deep-link and URL contents, query strings, free-form text, user identifiers, request/response bodies, headers, token-bearing URLs, notification copy, and raw error descriptions by default. A mapping is not evidence that emitted values are sanitized.

## Adoption and verification

Check exact dependency revisions, targets, API compatibility, and the integration mode supported by that revision. Inspect the reachable event flow and sink before relying on privacy claims. Where authorized, verify that allowlisted fields are emitted and excluded sensitive values do not reach analytics. A disabled verifier is unavailable, not a pass.

## Related documentation

- [PackageContract.md](./PackageContract.md)
- [REUSE.md](./REUSE.md)
