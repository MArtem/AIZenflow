# AppObservability Package Contract

This document describes intended reusable observability boundaries. The package manifest and implementation were not inspected in this documentation-only audit. Public APIs, privacy behavior, concurrency, event ordering, lifecycle guarantees, and recorder semantics must be verified against the exact selected revision.

## Intended role

AppObservability is intended to provide app-independent observability mechanisms such as spans, breadcrumbs, measurements, propagation context, and structured failure descriptions. It is not an analytics, crash-reporting, or remote-export policy.

## Consumer-owned policy

The consuming product owns event and span taxonomy, data classification, collection purpose, user consent where applicable, sink selection, redaction policy, fan-out, retention, access, export, deletion, alerting, and regulatory requirements. Package or recorder presence does not authorize collection or transmission.

Use stable, bounded, developer-defined names. Never derive event/span/breadcrumb names or attribute keys from user input, URLs, email addresses, credentials, raw identifiers, or other sensitive/high-cardinality values. Keep raw errors, emails, phone numbers, tokens, headers, query strings, and request/response bodies out of observability data.

Privacy labels and redactors are defense in depth, not proof that arbitrary values are safe. Classify and minimize values before recording; redact before every sink and fan-out. Do not assume a redactor recognizes every URL form or secret. Treat trace and correlation context as untrusted at external boundaries, bound its size, and propagate only approved fields. Correlation identifiers do not authorize requests or reveal identity by themselves.

## Lifecycle, concurrency, and resources

Before relying on a selected revision, verify span start/end behavior, repeated-end handling, duration clocks, failure and cancellation mapping, context propagation, recorder isolation, ordering, backpressure, and behavior under concurrent callers. Do not assume cancellation is a failure or that one API call is single-shot without evidence.

Bound in-memory recorder capacity, event and attribute counts, string lengths, and any queued/exported work. Keep diagnostic capture out of production sinks unless the consumer's reviewed policy explicitly allows it. Intended no-op defaults and local/test recorders must be checked against the selected revision before use.

## Optional integrations

Keep vendor SDKs, networking instrumentation, analytics mapping, crash reporting, and remote exporters in separately reviewed integration layers. Do not make a generic observability package depend on product services or vendor policy without a distinct ownership contract.

## Future verification guidance

When package verification is authorized, checks should cover privacy classification/redaction at each sink, bounded taxonomy and resource behavior, context propagation boundaries, balanced span lifecycle, duration/status behavior, cancellation semantics, and concurrent recording. This is a design checklist, not a claim that tests exist or pass. No tests or package verifier were run in this audit.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 71ae668e7f0b22e83f6bb8dc3bec4e78f2aa04ec6c00cc9237398dda9b781091 is UNAVAILABLE. Static review confirms it prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. Its unreachable fixed-scratch cleanup, logging, build, and test tail were removed.

Any future verifier must use a fresh uniquely owned scratch path, refuse to reuse existing state, and remove only the exact path it created after verifying containment and ownership. A future verifier requires review and explicit authorization in the active task.
