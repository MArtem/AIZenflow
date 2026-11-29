# AppAnalyticsNavigationIntegration Contract

## Role and revision scope

This optional integration helper is intended to map an explicitly approved subset of navigation diagnostics into analytics events. Confirm actual products, targets, dependency constraints, and API behavior in the selected source revision. This contract describes requirements; it does not prove implementation or verification.

## Package independence and compatibility

AppAnalytics and AppNavigation must remain usable without this helper. Confirm compatible dependency versions and target composition for the selected revisions; do not infer compatibility from package names or repository layout.

## Data boundary and ownership

The mapping must preserve an explicit, reviewed allowlist of bounded, non-sensitive fields. Exclude route parameters, deep-link or URL contents, query strings, free-form text, user identifiers, request/response bodies, headers, token-bearing URLs, notification copy, and raw error descriptions by default. Any proposed field requires a documented purpose and privacy classification.

The consumer owns event taxonomy, consent and enablement, sampling, destination, access, retention, deletion, and data classification. This helper does not authorize collection or establish consent. Do not treat a mapping function as proof that emitted values are sanitized.

## Verification and evidence

Inspect the exact dependency revisions, targets, mapping behavior, and reachable telemetry sinks before relying on a privacy guarantee. Where authorized, verify that only allowlisted fields are emitted and that excluded sensitive values do not reach analytics. A disabled verifier is unavailable, not a pass; use verification only when it is enabled, safe, and authorized for the task.
