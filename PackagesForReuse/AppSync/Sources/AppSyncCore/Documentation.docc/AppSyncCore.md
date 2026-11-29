# ``AppSyncCore``

@Metadata {
    @DisplayName("AppSyncCore")
}

## Overview

This module area concerns framework-neutral synchronization contracts and orchestration. Confirm the exact products, APIs, dependencies, and behavior in the selected source revision.

## Ownership

The consuming domain owns the local source of truth, entity and DTO mapping, backend semantics, authorization, conflict policy, retry and recovery, persistence schema, and user-visible decisions. A reusable core must not silently take over product-specific policy.

## Durable mutation boundary

For offline-capable mutations, define stable operation identity, deduplication, retry, failure, and conflict semantics. Persist the local change and its outbound operation atomically when possible; otherwise specify a recoverable protocol for every interruption boundary. Preserve pending deletes until remote acknowledgment, and make cursor advancement recoverable. Network reachability does not establish request success.

## Observation boundary

If the selected revision provides a status-reporting contract, keep it framework-neutral in the core. UI-facing storage and presentation belong in a separate observation boundary. Reported status must not replace the authoritative local data or become an authorization decision.

## Verification

Review the exact revision and enabled verifier before relying on any contract. A disabled verifier is unavailable, not a pass. Where authorized, cover replay, interruption, partial failure, cursor behavior, conflict handling, and status consistency.
