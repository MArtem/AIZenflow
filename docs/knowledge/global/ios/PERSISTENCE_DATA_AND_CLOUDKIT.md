# Persistence, Data, And CloudKit

## Load When
Use for SwiftData, Core Data, files, UserDefaults, Keychain boundaries, SQLite, schema migration, import/export, backup, shared containers, CloudKit, offline behavior, or sync.

## Choose By Contract
| Need | Default candidate | Main cautions |
|---|---|---|
| Small preferences | UserDefaults | Not a database, secret store, or large-blob store |
| Credentials/keys | Keychain | Lifecycle and accessibility differ from ordinary files |
| Structured object graph | SwiftData/Core Data | Schema, context isolation, migration, fetch cost |
| App-owned documents/media | Files | Atomicity, protection, backup, coordination, cleanup |
| Relational/query control | SQLite-backed layer | Schema/API ownership and migration burden |
| Cross-device Apple sync | CloudKit or supported integration | Account state, conflicts, quotas, partial failure |

Select from access patterns, durability, query needs, data volume, sharing, migration, privacy, backup, and recovery. Framework familiarity is not a sufficient reason.

## Preferences And Derived Caches
Non-sensitive preferences have typed key/default contracts, migration and the intended app-group
scope; they do not store credentials. Derived caches define keys, TTL/validators/version, eviction,
disk bounds and stale-while-revalidate consumer behavior against their actual source of truth.
A cache reset is safe only when rebuildability and affected consumers are established.

## Data Ownership

When persistent schema shapes would couple actual domain consumers to storage changes, keep an
explicit model/DTO-to-domain mapping at that real boundary. Preserve nullability, identifiers,
migration and failure semantics through the mapping. Reuse an existing seam; this is not a
requirement for a new layer, protocol or one-wrapper-per-model design.

Define canonical data, derived data, caches, temporary files, user-exported data, shared-container data, and remotely authoritative data. Each class needs retention, deletion, backup, protection, migration, and corruption behavior.

Bound file/memory/disk/background work and make partial writes, corruption or unavailable storage
explicit failure/recovery states. If further writes could destroy corruption evidence, recommend
scoped containment to the responsible owner; this does not authorize freezing writes.

## SwiftData And Core Data
- Keep model/context work on its isolation owner.
- Do not pass live managed objects across actors or contexts; pass stable identifiers or immutable snapshots.
- Resolve identifiers on the receiving context/isolation owner and define missing/deleted-object
  behavior; an identifier does not transfer ownership of a live object.
- Fetch only required rows/properties, use predicates/sort descriptors, and bound unfiltered queries.
- Review indexing and fetch shape against actual volume/access patterns and the supported
  toolchain; do not adopt a new model API merely because it exists.
- Understand faulting, relationship loading, uniqueness semantics, delete rules, and save boundaries.
- UI observation is not a substitute for a transaction boundary or merge policy.
- Batch and background operations require explicit merge and user-visible refresh behavior.
- Persistent history and store change observation need token durability and pruning policy.

## Files
- Write to a sibling temporary file, synchronize when durability requires it, then atomically replace.
- Validate imported size, type, content, and filename independently of extension.
- Use app-generated opaque names for untrusted or colliding input.
- Apply the intended file-protection and backup-exclusion policy after creation and replacement.
- Coordinate access when documents can be edited through document providers or multiple processes.
- Clean temporary files on success, failure, cancellation, and recovery startup.

## Migration
Inventory every existing schema and stored representation. Define compatible source versions, mapping/defaults, relationship and uniqueness changes, file moves, interrupted-migration recovery, disk-space requirements, rollback, and user-facing failure.

- Never silently destroy the only copy of user data.
- Copy/backup before an irreversible transform when feasible.
- Make steps idempotent or checkpointed.
- Test old-data fixtures and relaunch after migration.
- Treat CloudKit-backed schema evolution as a separate constraint from local-only migration.

Distinguish schema compatibility from business transformations: identifier remapping, optionality,
relationship/cardinality/delete rules, uniqueness and locale/timezone assumptions. Enumerate supported
historical paths and old/partial/large stores. A clean install is not upgrade evidence; forward
success does not prove interrupted retry or supported downgrade readability. Validate counts/domain
invariants and reopen before irreversible cleanup; deletion/reset needs explicit product authority.
For permitted verification, cover supported upgrade paths, interrupted/disk-full recovery and rollback
with representative old stores. Framework migration stages alone do not establish preservation.

## CloudKit
- Model private, shared, and public database semantics deliberately.
- Handle no account, restricted account, quota, network loss, partial failure, server-record change, zone deletion, and permission changes.
- Use change tokens and subscriptions with durable recovery; a push is a hint, not the data itself.
- Define conflict resolution per field/entity rather than relying on last-writer-wins by accident.
- Do not assume CloudKit provides end-to-end encryption for every data class; verify the current service and field behavior.
- Test development and production schema promotion and container/environment selection.

On account/identity change, re-evaluate the active account and rebind account-scoped cached data,
change tokens and pending operations under an explicit recovery policy. Prevent stale completions
or replay from a previous account crossing into the new account. Preserve user data and unresolved
operations according to the approved contract; account notification alone is not deletion authority.

## CloudKit Recovery Example
Keep database/zone change tokens and account identity scoped to their actual owner. A record
conflict needs the server, client and ancestor versions under the entity's merge policy;
merging into a stale change-tag version can repeat the conflict. Token expiry needs an owned
reconciliation path rather than retrying the same unusable cursor forever.

Where CKSyncEngine is actually adopted, persist its latest serialized state alongside app
data and restore that state on initialization. Its account-change handling resets internal
state, including pending database/zone changes. The engine's queue is therefore not proof
that user work survives account switching: preserve/reconcile owned local work under the
product's account-isolation and deletion policy. Do not replay account A's writes into B or
silently delete local data because an account event arrived. No sync-engine adoption or data
mutation is authorized by this example.
Primary theory: [CKSyncEngine state](https://developer.apple.com/documentation/cloudkit/cksyncengine-5sie5/state-swift.class),
[account changes](https://developer.apple.com/documentation/cloudkit/cksyncengine-5sie5/event/accountchange),
and [record conflicts](https://developer.apple.com/documentation/cloudkit/ckerror/serverrecordchanged).

## Offline And Sync
Represent pending operations durably with stable identifiers, ordering/dependency, attempts, idempotency key, payload version, and terminal/retryable failure. Reconcile remote and local changes through explicit conflict policy. UI must distinguish queued, syncing, synced, conflicted, and failed states when users need that truth.

For a durable offline delete, preserve a tombstone or pending-deletion record before removing the
only local copy. Duplicate replay after relaunch and clock/order assumptions need the entity's
conflict contract; an optimistic UI change is not server acknowledgment.

## Import, Export, And Deletion
- Export from a stable snapshot and record format/schema version.
- Avoid unbounded in-memory archives; stream large content.
- Validate import before mutating canonical state and stage files transactionally.
- Account deletion and delete-all must cover databases, files, shared containers, caches, credentials, pending work, and remote data as promised.
- Interrupted deletion needs startup recovery or an honest partial-failure state.

## Interrupted Mutation Example
Suppose a durable delete is queued offline and the app terminates before the server replies.
Removing the sole local record without durable pending intent loses the ability to reconcile.
Retain the product's tombstone/outbox identity until acknowledgment or an explicit terminal
resolution. A replay after relaunch must follow the server's duplicate/conflict contract,
not assume that an identical local payload guarantees one remote effect.

For a background Core Data import, keep managed objects on their context queue and resolve
identifiers on the destination owner. A source context's successful save is not proof that a
second context/UI has merged the change. Select old-store/relaunch and merge observations for
actual adoption; a clean-install fixture or this trace alone does not establish data durability.
Primary theory: [Using Core Data in the background](https://developer.apple.com/documentation/coredata/using-core-data-in-the-background)
and the adopted backend's versioned mutation contract.

## Evidence
- Fresh install, upgrade from every supported schema, relaunch, low disk, corruption, cancellation, and interrupted write/migration.
- Large realistic data volume and bounded memory/query behavior.
- File protection, backup policy, import validation, export round-trip, and deletion recovery.
- Multi-context/actor merge, duplicate identity, conflict, offline queue, and account-change scenarios.
- Locked-state and CloudKit service/multi-device facts require appropriate permitted evidence.
  Current iPad/physical-device/actualVoiceOver exclusions remain OMITTED_BY_USER, never PASS;
  retain implementation requirements and report the unobserved facts.

## Primary Sources
- [Apple: SchemaMigrationPlan](https://developer.apple.com/documentation/swiftdata/schemamigrationplan)
- [Apple: NSManagedObjectContext concurrency](https://developer.apple.com/documentation/coredata/nsmanagedobjectcontext)
- [Apple: UserDefaults — non-sensitive settings](https://developer.apple.com/documentation/foundation/userdefaults)
- [Apple: SwiftData updates](https://developer.apple.com/documentation/updates/swiftdata)
- [SwiftData](https://developer.apple.com/documentation/swiftdata)
- [Core Data](https://developer.apple.com/documentation/coredata)
- [CloudKit](https://developer.apple.com/documentation/cloudkit)
- [File system programming](https://developer.apple.com/documentation/foundation/file_system)

## File-backed upgrade and new-process recipe

Select when changing a persisted representation. The persistence owner maintains this recipe after
schema/framework or data-loss incidents. Choose fixtures from every supported shipped schema;
keep original fixture bytes immutable and operate only on approved owned copies.

1. Record schema/profile/source digest and expected stable IDs, values, relationships, attachments,
   delete rules and uniqueness behavior. A clean-install store is not an old-data fixture.
2. Process A creates or copies the old on-disk store and closes all handles/contexts. For database
   fixtures use framework-supported backup/checkpoint methods; never copy only SQLite's main file
   while ignoring live WAL/SHM data.
3. Process B opens the owned copy with the new version and actual migration plan; wait for committed
   completion, close it, and retain bounded structured diagnostics. Check old-version support policy;
   do not assume a downgrade can open the new schema or call restoring an old backup lossless rollback.
4. Process C reopens from disk and checks IDs, counts, relationships, exact user values/files and
   the new schema. Recreating only a repository in the same in-memory container is not this step.
5. Inject a failure before publication/save and check original/previous committed data remains intact;
   separately select framework-supported interrupted/disk-full/corruption cases where permitted.
   A simulated pre-commit exception is not actual power-loss, fsync durability or disk-full evidence.
6. Verify user-visible recovery without deleting the only copy; clean only owned fixture roots after
   processes/contexts finish. Record unsupported upgrade paths as gaps, never PASS.

The small [FileMigrationProbe.py](examples/FileMigrationProbe.py) illustrates this process boundary
with a deliberately simple versioned JSON format and real files. Its fixture root must be a strict
child of `Path.home()/.zenflow/WorktreeScratch/FileMigrationProbe`; initial validation rejects existing
symlinked path components before fixture data is read or written, but is not race-resistant against
concurrent path replacement. Run seed, migrate and verify in separate processes;
compare source/previous-target hashes after injected pre-replace failure and malformed input. It is
not SwiftData/CoreData/CloudKit code, an app migration implementation, a production atomic-durability
guarantee or coverage of every shipped schema. Actual adoption still requires the real store,
ModelContainer/SchemaMigrationPlan or Core Data mapping, relationships and framework error paths
under the project's permissions.

Primary framework contract: [SchemaMigrationPlan](https://developer.apple.com/documentation/swiftdata/schemamigrationplan).
