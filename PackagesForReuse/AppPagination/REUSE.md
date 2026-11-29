# AppPagination Reuse Guide

## Consumer adoption

1. Identify a concrete shared pagination need and select an exact package revision.
2. Define complete query identity, including account/session and every filter/sort dimension that changes results.
3. Inspect actual APIs and verify cursor progression, offset/page bounds, refresh behavior, merge/deduplication, stale-result handling, concurrency, cancellation, and failure cleanup.
4. Keep backend cursor meaning, query semantics, persistence, retries/authentication, and user-visible recovery with the consumer.
5. Bound page sizes, item counts, cursor/input lengths, in-flight requests, and stored state.
6. Keep raw cursors, filters, identifiers, and page contents out of logs and exports.

This guide does not select a repository path, SwiftPM/source integration mode, backend policy, or project edit.

## Evidence boundary

Verifier availability and behavior depend on the selected revision. This reuse guide does not establish package verification. Select permitted checks through the active task route and permission gates, then record results against the exact package revision and target.
