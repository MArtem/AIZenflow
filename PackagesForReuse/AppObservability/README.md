# AppObservability

## Intended role

AppObservability is intended to provide reusable, vendor-neutral observability mechanisms for operational diagnostics such as spans, breadcrumbs, measurements, and structured failure descriptions. The manifest and implementation were not inspected in this documentation-only audit, so exact APIs and guarantees are unverified for a selected revision.

## When to consider it

Consider the package when multiple consumers need a shared mechanism for recording bounded operational signals. It does not define what a product is allowed to collect or where data is sent.

## Ownership boundary

The consumer owns event taxonomy, collection purpose and consent, data classification, sink/export selection, redaction, retention, access, deletion, alerting, and compliance. Analytics, crash reporting, networking instrumentation, and remote export require separately reviewed consumer-owned integration.

## Privacy and reliability

Use stable, bounded names and allowlisted attributes. Do not record credentials, raw emails or phone numbers, raw URLs/query values, request or response bodies, raw error strings, or user-derived high-cardinality values. Privacy labels and redactors do not make unclassified input safe; minimize and classify before recording, then redact before every sink.

Verify trace/correlation context, lifecycle, cancellation, concurrency, ordering, backpressure, and memory limits against the exact revision. Do not infer that spans end once, cancellation maps to a particular status, or recording is asynchronous merely from this document.

## Adoption

Select an exact package revision and inspect its manifest and public declarations. Follow the consumer's adoption contract for integration and permitted verification. This document does not prescribe SwiftPM, a repository path, or project-file edits.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 71ae668e7f0b22e83f6bb8dc3bec4e78f2aa04ec6c00cc9237398dda9b781091 is UNAVAILABLE. It prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. Its unreachable fixed-scratch cleanup, logging, build, and test tail were removed. Do not invoke this snapshot.
