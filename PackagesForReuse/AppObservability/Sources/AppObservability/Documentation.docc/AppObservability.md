# AppObservability

Intended vendor-neutral observability mechanisms for operational diagnostics.

## Overview

This page describes intended scope only. The manifest and implementation were not inspected in this documentation-only audit. Confirm actual public APIs and behavior for recording, redaction, context propagation, span lifecycle, cancellation, concurrency, and recorder capacity against the selected revision.

The consumer owns collection purpose, taxonomy, classification, consent, sinks, exports, redaction, retention, access, and deletion. Adding observability does not authorize collecting or transmitting data.

## Privacy and lifecycle

Use stable, bounded names and allowlisted attributes. Do not record secrets, raw URLs, request/response bodies, raw errors, or user-derived high-cardinality values. Classify before recording and redact before every sink. Treat external trace/correlation context as untrusted and do not use it for authorization.

Verify cancellation and lifecycle semantics against the selected revision; do not assume cancellation is failure or that a span-end call is single-shot.
