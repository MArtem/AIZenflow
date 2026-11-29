# AppValidationCore

## Purpose

A reusable capability area for product-neutral validation rules and issue aggregation. Concrete APIs, built-in rules, missing-value behavior, concurrency, and privacy guarantees are revision-bound; confirm them in the exact source revision before adoption.

## When it may fit

- Several domains need common validation mechanics that do not belong to one form or screen.
- The accepted input envelope, issue semantics, and owner of each policy can be made explicit.
- Asynchronous rules have clear cancellation, freshness, and failure behavior.

## When it may not fit

- Validation is tightly coupled to one form's state and presentation.
- The domain has not defined missing, malformed, unsupported, or cross-field behavior.
- A generic rule layer would hide authorization, sanitization, remote-service, or persistence decisions.

## Ownership boundary

The reusable mechanism may evaluate rules and aggregate issues. The consuming domain owns accepted values, validation policy, field meaning, authorization, persistence, remote checks, localized and accessible copy, and whether a result blocks an action.

Validation is not sanitization or authorization. Treat external and restored values as untrusted and validate them again at the trust boundary that performs the consequential action. Keep diagnostics free of raw input and sensitive host errors.

## Adoption checklist

Inspect exact APIs and targets in the chosen revision. Define input and rule-count limits, missing and malformed-value semantics, stable issue identifiers, async task ownership, cancellation, stale-result rejection, remote-check policy, error propagation, and diagnostic redaction. A disabled verifier or design statement is not a verification result.

## Related documentation

- [PackageContract.md](./PackageContract.md)
- [REUSE.md](./REUSE.md)
