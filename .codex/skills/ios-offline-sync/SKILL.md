---
name: ios-offline-sync
description: "Use this skill for durable offline mutation and synchronization: outbox/replay, pending operations, conflicts, idempotency across relaunch, app-group/widget/extension data, and optimistic failure recovery. Trigger when durable local state or reconciliation is in scope; a generic offline error state does not activate this route alone."
---

# iOS Offline Sync

## Workflow
1. Identify source of truth and mutation ownership per affected data type.
2. Separate local, pending, acknowledged, failed, and conflicted states for affected mutations.
3. For each affected sync operation, check stable identity/deduplication and retry/failure semantics; check replay and crash/relaunch behavior when durable work must survive retry, process exit, or interruption.
4. If shared app-group/container, extension, or widget paths participate, check ownership, atomic writes, quarantine/corruption handling, and cleanup.
5. Report remaining risks; distinguish necessary manual/relaunch checks from checks already run, and keep verification within current task authorization.

## References
Resolve `DOC:` identifiers through the active task router in canonical
`reusable/baseline/docs/` or the project-root `docs/` mirror, not relative to this skill.
- `DOC:IOS_OFFLINE_SYNC_STANDARD.md`
- `DOC:IOS_DATA_MIGRATION_STANDARD.md`
