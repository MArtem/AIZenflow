# AppPagination

Intended reusable values and coordination mechanics for pagination.

## Overview

This page describes intended scope only; it does not establish package APIs or behavior. Confirm cursor/offset/page requests, page transitions, merging, concurrency, cancellation, and persistence against the exact selected revision.

The consumer owns query identity, backend semantics, stale-result policy, deduplication, persistence, retry/authentication, and user-facing recovery. Scope pagination state to the full query and session so an old result cannot replace newer data.

## Safety and privacy

Treat cursors, collection IDs, filters, and page contents as untrusted and potentially sensitive. Verify cursor progress and size bounds; do not log raw values. Loading, merge, and persistence failures must leave consumer state recoverable without masking the original error.
