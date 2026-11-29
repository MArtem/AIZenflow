# ``AppAnalyticsNavigationIntegration``

Optional cross-package integration helper.

## Intended purpose

This helper is intended to map a reviewed subset of navigation diagnostics into analytics events. Exact products, targets, dependencies, APIs, and emitted values depend on the selected source revisions. This page states requirements; it does not establish that any value is sanitized.

## Compatibility and ownership

Confirm compatible AppAnalytics and AppNavigation revisions and target composition before adoption. Both root packages must remain usable without this optional helper. The consumer owns event taxonomy, consent and enablement, sampling, destination, retention, deletion, and data classification.

## Privacy requirements

Map only explicit, reviewed, bounded, non-sensitive fields. Exclude route parameters, deep-link and URL contents, query strings, free-form text, user identifiers, request/response bodies, headers, token-bearing URLs, notification copy, and raw error descriptions by default. Any proposed field needs a documented purpose and privacy classification. Do not assume that a helper, event adapter, or analytics SDK sanitizes values.

## Verification

Inspect the exact dependency revisions and follow emitted values to their telemetry sink. Where authorized, verify that only allowlisted fields are emitted and excluded sensitive values do not reach analytics. A disabled verifier is unavailable, not a pass.
