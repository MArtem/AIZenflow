# AppPagination Package Contract

This document describes intended reusable boundaries; it is not a verified package API. Inspect the manifest and selected revision before relying on public APIs, cursor/offset semantics, merge behavior, concurrency, persistence, or failure guarantees.

## Intended role

AppPagination is intended to provide reusable pagination values and coordination mechanics. It does not own backend endpoint semantics, DTO mapping, request execution, persistence durability, or user-visible loading and error behavior.

## Consumer-owned query and state policy

The consumer owns the meaning and identity of a paginated query, including account/session, filters, sort order, and endpoint parameters. Keep page state scoped to that full query identity. When the query changes or refresh begins, ensure an older in-flight result cannot overwrite newer state.

The consumer also owns deduplication and merge policy where records can change between pages, how missing/expired cursors are recovered, whether previous-page navigation is available, how totals are interpreted, retry/authentication policy, durable storage, and UI recovery. Do not infer an exact backward anchor or ordering guarantee from a generic pagination value.

## Cursor, offset, and request safety

Treat cursors and collection identifiers as opaque, untrusted values. Validate supported size/index bounds before requesting. For cursor paging, verify that a response advances in the requested direction; repeated or cyclic cursors can otherwise create unbounded requests. Do not invent progress when the backend supplies no next/previous position.

Before relying on a selected revision, inspect page transitions, refresh behavior, state merge, duplicate handling, empty-page behavior, concurrent requests, cancellation, and stale-result rejection. A cancelled request may already have completed remotely.

## Failure and resource boundaries

Failures from loading, merge, or persistence must not leave a consumer's visible loading state stuck. Preserve the original failure if cleanup also fails, and map transport/persistence failures to consumer-owned recovery behavior.

Bound page size, item count, cursor/identifier length, in-flight requests, and stored pagination state for the product's workload. Pagination primitives do not imply durable persistence or permission to log backend data.

## Privacy and diagnostics

Collection IDs, cursors, query filters, page contents, and backend responses may contain sensitive or high-cardinality data. Do not put raw values into descriptions, logs, analytics, or exports. Use only reviewed, allowlisted diagnostic fields and classify/redact before every sink.

## Package layout and verification

Any standalone/dependency-free or DocC layout statement is an intended package constraint and must be checked against the exact revision; it is not evidence that the current folder has that structure.

Verifier availability and behavior depend on the selected revision. This contract is not a verification receipt. Select permitted checks through the active task route and permission gates, then record results against the exact package revision and target.

Any future verifier must use a fresh uniquely owned scratch path, refuse to reuse existing state, and remove only the exact path it created after verifying containment and ownership. A future verifier requires review and explicit authorization in the active task.
