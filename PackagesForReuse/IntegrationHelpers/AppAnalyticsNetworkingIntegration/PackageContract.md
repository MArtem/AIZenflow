# AppAnalyticsNetworkingIntegration Contract

## Role and revision scope

This optional integration helper is intended to map an explicitly approved subset of network outcome metrics into analytics events. Confirm actual products, targets, dependency constraints, and API behavior in the selected source revision. This contract states requirements; it does not prove implementation or verification.

## Package independence and compatibility

AppAnalytics and AppNetworking must remain usable without this helper. Confirm compatible dependency versions and target composition for the selected revisions; do not infer compatibility from package names or repository layout.

## Transport boundary

The helper must observe network diagnostics without changing request execution, retry or backoff, cancellation, authentication refresh, offline replay, or error propagation. Analytics delivery failure must not block or replace the network result, trigger a retry of the original request, or create duplicate side effects. Verify these properties in the selected revision before relying on them.

## Data boundary and ownership

Map only an explicit, reviewed allowlist of bounded, non-sensitive metrics. Exclude raw error descriptions, request/response bodies, headers, tokens, full URLs and their path/query/fragment, user identifiers, and free-form server text by default. Any proposed field requires a documented purpose and privacy classification.

The consumer owns event taxonomy, endpoint classification, consent and enablement, sampling, destination, access, retention, deletion, and data classification. The helper must enforce its mapping boundary; consumer redaction policy alone does not establish that emitted values are safe. This integration does not authorize telemetry collection or establish consent.

## Verification and evidence

Inspect the exact dependency revisions, targets, diagnostic mapping, and reachable analytics sinks before relying on privacy or transport-isolation claims. Where authorized, verify allowlisted output, absence of excluded values, and that analytics failures do not alter network outcomes. A disabled verifier is unavailable, not a pass; use verification only when enabled, safe, and authorized for the task.
