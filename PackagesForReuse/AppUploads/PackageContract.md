# AppUploads Package Contract

## Role and revision scope

The intended capability area is reusable upload request and transfer mechanics. Confirm exact products, public APIs, target support, memory behavior, transport behavior, and failure semantics in the selected source revision. This document defines requirements; it is not implementation or verification evidence.

## Untrusted input and file ownership

Treat file URLs, provider values, filenames, metadata, and server responses as untrusted. Before reading or sending an item, define and enforce accepted source, type, size, count, duration, dimensions, and encoding. Do not rely on a declared MIME type or filename alone when content safety depends on the actual bytes. Use app-owned safe names and destinations; never trust a provider path as an output path.

Define the temporary-file location, file protection, ownership, retention, cleanup, and behavior for corrupt, unsupported, oversized, interrupted, or partially read files. A partial read or upload must not be reported as complete.

## Request, transport, and response boundaries

Define endpoint and scheme policy, method, headers, authentication owner, timeout, request and response limits, accepted status and content types, redirects, and semantic response validation. Use HTTPS and platform trust evaluation by default; never disable production trust checks or allow a redirect to bypass endpoint policy. Do not put credentials in URLs or logs. Keep credential injection and session refresh with the consuming transport owner.

A successful HTTP response is not sufficient evidence of semantic upload success. Validate status, headers, response size, content type, decoding, and the endpoint's business result before accepting completion.

## Resource and concurrency limits

Set explicit byte limits before buffering or encoding. Stream large files and bodies instead of materializing them in memory. If a selected revision buffers uploads, define a strict maximum payload size and its measurement point, and reject inputs over that limit before unbounded allocation. Bound concurrent transfers and retained temporary data. `async` alone does not prove that file reads or encoding avoid the caller's executor.

## Retry, cancellation, and partial failure

Define timeout and cancellation behavior for each transfer class. Retry only classified transient failures when request replay is safe through idempotency or a documented server contract. Bound total attempts and time with backoff and jitter, respect server retry hints where applicable, and verify that the body is replayable. Cancellation must stop retry waiting and the next attempt; it must not be silently converted into a generic retryable failure. Progress is approximate unless the protocol supplies a trustworthy total.

## Privacy and diagnostics

Minimize upload identifiers, local paths, filenames, field values, URLs, headers, payloads, and host errors in descriptions, logs, and failure reports. Redact credentials and personal data by default. Do not claim redaction behavior without reviewing the selected implementation and all relevant error paths.

## Revision-bound verification

Inspect the exact package revision and enabled verifier before relying on behavior claims. A disabled verifier is unavailable, not a pass. Where authorized, cover malformed, unsupported, and oversized inputs; partial reads and uploads; cancellation; safe replay and duplicate effects; response validation; memory/storage pressure; temporary-file cleanup; and credential redaction.
