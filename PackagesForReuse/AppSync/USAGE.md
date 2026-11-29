# AppSync Usage Guide

## Purpose

Use this guidance when evaluating reusable synchronization orchestration or a separate sync-status observation boundary. Confirm concrete APIs, products, dependencies, and behavior in the selected source revision.

## Define the data flow

1. Identify the local source of truth and who owns each mutation.
2. Define stable operation identity, deduplication, retry, cancellation, and failure behavior.
3. Represent pending, acknowledged, failed, and conflicted work distinctly where those differences affect recovery or user decisions.
4. Persist a local mutation and its outbound operation atomically when possible. Otherwise define and verify a durable recovery protocol for interruption at every boundary.
5. Preserve pending deletes until acknowledgment, and make remote-apply and cursor-advance ordering recoverable.
6. Choose conflict behavior per entity or field. Treat reachability only as a hint to attempt synchronization.
7. Keep UI observation separate from the source of truth and authorization policy.

## Ownership

The consuming domain owns entity and DTO mapping, backend contracts, local schema and migrations, conflict and retry policy, authorization, recovery, and user-visible status. Keep reusable sync mechanics independent of those product decisions.

## Verification

Inspect the exact revision and use only verification that is present, enabled, safe, and authorized for the task. A disabled verifier or a design statement is not a verification result.
