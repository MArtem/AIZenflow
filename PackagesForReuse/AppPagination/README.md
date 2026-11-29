# AppPagination

## Intended role

AppPagination is intended to provide reusable pagination values and coordination mechanics for cursor, offset, or page-number requests. Exact APIs and guarantees vary by revision; verify them against the selected revision before relying on them.

## When to consider it

Consider the package when multiple consumers need a shared pagination-state boundary. A consumer with one simple local list may not need a reusable coordinator.

## Ownership boundary

The consumer owns query identity, endpoint and cursor meaning, DTO mapping, refresh and stale-result policy, deduplication, persistence, retry/auth behavior, and user-facing loading/error recovery. Keep page state scoped to account/session, filters, and sort order so results from an older query cannot replace newer state.

## Correctness and privacy

Verify cursor progression, offset/page bounds, merge behavior, concurrent requests, cancellation, and failure cleanup against the selected revision. Do not assume exactly-once loading, durable storage, or previous-page behavior. Treat cursors, query filters, IDs, and page contents as potentially sensitive; do not log raw values.

## Adoption

Select an exact package revision and inspect its manifest and public declarations. Follow the consumer's adoption contract for integration and permitted verification. This document does not prescribe SwiftPM, a repository path, or project-file edits.

## Evidence boundary

Verifier availability and behavior depend on the selected revision. This README is not a package-verification receipt. Select permitted checks through the active task route and permission gates, then record results against the exact package revision and target.
