# ``AppValidationCore``

@Metadata {
    @DisplayName("AppValidationCore")
}

## Overview

This package area concerns reusable, product-neutral validation rule evaluation and issue aggregation. Exact APIs, built-in rules, missing-value behavior, supported targets, and concurrency guarantees depend on the selected source revision and must be verified there.

## Input and rule boundaries

Treat user-provided, imported, restored, and backend values as untrusted. Define accepted source, type, size, count, duration, dimensions, and encoding where relevant, and bound rule count and expensive processing. Validation is not sanitization, authorization, or a substitute for checks at the trust boundary that performs a consequential action.

Define missing, malformed, unsupported, and cross-field semantics explicitly. Keep generic rules free of hidden persistence, network, file, logging, and analytics effects. Product-specific remote checks need an owning integration with explicit authorization, timeout, cancellation, retry, and failure behavior.

## Asynchronous results

Define the owner and cancellation trigger for asynchronous evaluation. Associate each result with the input or context revision that produced it, and prevent stale results from replacing newer state. `async` alone does not prove background execution or freshness.

## Privacy and presentation

Values may contain personal or secret data. Do not expose raw values, field content, or unsanitized host errors in descriptions or diagnostics. Keep localized and accessible messages, field labels, and decisions about whether an issue blocks an action in the consuming presentation and domain layers.

## Verification

Review the exact source revision and enabled verifier before relying on a behavior claim. A disabled verifier is unavailable, not a pass. Where authorized, verify input limits, missing and malformed values, duplicate/cross-field handling, async cancellation and stale-result rejection, failure propagation, and diagnostic redaction.
