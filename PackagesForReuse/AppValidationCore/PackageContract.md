# AppValidationCore Package Contract

## Role and revision scope

The intended role is product-neutral validation rule evaluation and issue aggregation. Confirm the package identity, public APIs, supported targets, dependencies, and runtime behavior in the exact source revision. This document defines requirements; it is not implementation or verification evidence.

## Input and rule boundaries

Treat user-provided, imported, restored, and backend-provided values as untrusted. Define accepted source, type, size, count, duration, dimensions, and encoding where relevant, and enforce resource limits before expensive decoding or rule evaluation. Validation is not sanitization, authorization, or proof that a value is safe for every downstream use; recheck at the trust boundary that acts on the value.

Define the semantics for missing, malformed, unsupported, and cross-field values. Keep rules deterministic and free of hidden persistence, network, file, logging, or analytics side effects. If a product needs remote validation, the consumer owns the endpoint, authorization, timeout, cancellation, retry, and partial-failure policy.

## Asynchronous freshness and ownership

For asynchronous rules, define the task owner, cancellation trigger, error path, and result-application rule. Associate each result with the input/context revision that produced it and prevent an obsolete result from replacing a newer one. `async` alone does not establish background execution or prevent stale publication.

The consuming domain owns validation policy, field meaning, stable issue-code mapping, localized and accessible messages, and whether an issue blocks an action. Keep presentation and product policy outside the generic evaluator.

## Privacy and diagnostics

Values may contain secrets or personal data. Do not expose raw values, field contents, or host errors through descriptions, logs, analytics, or issue diagnostics by default. Prefer stable, non-sensitive issue identifiers and let the consumer map them to user-facing copy.

## Distribution and verification

If distributed as a standalone package, declare its dependencies and do not rely on undeclared sibling paths. Inspect the exact package revision and verifier before relying on any behavior. A disabled verifier is unavailable, not a pass. Where authorized, verify missing and malformed inputs, duplicate and cross-field handling, size limits, async cancellation and stale-result rejection, failure propagation, and diagnostic redaction.
