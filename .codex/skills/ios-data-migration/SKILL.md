---
name: ios-data-migration
description: Use this skill for iOS persistence migrations involving SwiftData, Core Data, UserDefaults, files, app-group compatibility, schema changes, destructive migrations, old-data fixtures, relaunch checks, rollback, or durability. Trigger for an iOS task that reviews or changes persisted-data compatibility/migration or when the user directly asks for guidance on it; do not trigger for incidental mentions of schema, migration, relaunch, or app-group data.
---

# iOS Data Migration

## Workflow
1. Identify source-of-truth vs cache data.
2. Check schema/version compatibility and decode behavior.
3. Decide migration vs destructive reset; require explicit user acceptance for destructive behavior.
4. Define applicable old-data and relaunch verification; include only currently authorized checks and record unrun checks as gaps.
5. Review rollback and app-group/extension consumers only when they share affected state; never infer downgrade safety from a successful forward migration.

## Output
- Data inventory.
- Migration risks P0-P3.
- Target migration policy.
- Verification plan, permitted evidence, and recovery gaps; this skill grants no permission to mutate stores or run migrations.

## References
Resolve `DOC:` identifiers through the active task router in canonical
`reusable/baseline/docs/` or the project-root `docs/` mirror, not relative to this skill.
- `DOC:IOS_DATA_MIGRATION_STANDARD.md`
