# AppValidationCore Reuse Guide

## Intended role

Evaluate this package for product-neutral rule evaluation and issue aggregation. Confirm exact package identity, products, APIs, and supported targets in the selected source revision.

## Adoption steps

1. Identify which layer owns the input and the consequential action that depends on validation.
2. Define accepted source, type, size, count, duration, dimensions, and encoding where relevant.
3. Specify missing, malformed, unsupported, and cross-field behavior and use stable, non-sensitive issue identifiers.
4. Keep remote validation, authorization, persistence, sanitization, and product policy in their owning integration layers.
5. For asynchronous checks, define task ownership, cancellation, error handling, and a freshness rule that prevents stale results from replacing current input state.
6. Keep localized and accessible user-facing copy with the consuming presentation layer; do not expose raw values in diagnostics.
7. Use verification only when it is present, enabled, safe, and authorized for the adoption task.

## When not to adopt

Do not add a generic validation layer when a form-specific controller already owns the complete behavior and there is no second reusable consumer. Do not treat a validation result as authorization or as proof that content is sanitized.

## Verification status

The checked-in `Scripts/verify_package.sh` is fail-closed and exits without performing package verification. Its status is unavailable, not pass; no package verification result is claimed.
