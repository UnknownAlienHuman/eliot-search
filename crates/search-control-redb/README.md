# search-control-redb

Plain root metadata, guarded current source/preparation state and fixed-generation publication metadata share
control/control.redb through [vendored redb 4.5.0](../../vendor/redb/ELIOT_VENDOR.md).
Native RO format/empty probes retain persistent-savepoint safety. Publication stores captured source metadata,
compact object/range/point reference pages and evidence, then commits a short guarded pointer switch.
Publication/recovery validates the complete graph; ordinary search pins the committed snapshot and validates
returned evidence plus retained objects. [FUNCTIONS.md](FUNCTIONS.md) owns the concrete APIs and boundaries.

Durable File/Tree admissions share source_state; native read-only capture defaults to no admissions on legacy
roots. Explicit PATH refreshes only its admission; bare index reloads their unique union. Confirmed absence
uses guarded current-inventory removal; ignored presence does not. Saved generation evidence, admission/kind
and immutable objects survive membership removal. Unchanged-key/ObjectRef remains a logical no-op. An unresolved
Qdrant effect fences its unique target until terminality is proved; a fresh physical successor may proceed.
Full local staging pages remain only while recovery can still resume them or a current, pending, pinned-view or
evidence edge reaches them. After an atomic no-resume transition, unreachable staging pages may be compacted;
the compact obligation retains target/ownership, operation revision, dispatched effect kinds and the no-cleanup
fence. The publisher's [managed-server recovery boundary](../search-index-qdrant/search-publication/FUNCTIONS.md#managed-server-dispatch-fence)
can settle lost-response attempts after controlled owned-server stop, next-start full WAL recovery and exact
readback. External endpoints with no proven boundary remain conservative. Never collect served predecessor
rows or claim bounded remote storage while terminality is unknown.

Selected W3a opens every CONTROL handle under the shared root in redb `SingleWriter` mode, including the ordinary
read-only format probe, query snapshots, long-lived writer and short final CAS. Every CONTROL mutation holds
shared root ownership plus exclusive `writer.lock` across its guarded read/mutate/commit sequence; stopped-root
maintenance keeps exclusive root ownership and redb's default `ExclusiveWriter` mode. See the
[W3a ownership rule](FUNCTIONS.md#w3a-shared-readers-and-serialized-writers-selected-target-not-yet-implemented);
this is the selected design target, not a claim that current entrypoints already implement it.

W4's selected scope index interns immutable sorted `(CollectionId, source_class)` sets in this same database and
pages the inverse `CollectionId/class -> ScopeSetId` lookup. Exact relative paths remain paged membership rows.
Logical SourceCards stay in CONTROL with paged immutable discovery fields; Qdrant receives bounded `name_unit`
points and body `unit` points under one point-ID allocator and per-source current-point root, not one giant card
point or a second identity domain.

Index retains one ControlWriter/Database across source/preparation and staging/upload, borrowing short durable
transactions. It explicitly closes before read-only acceptance, final pointer CAS and views, including failure
paths. A failed borrowed commit is not accepted by reading the live handle. Under W3a the final CAS opens a
short SingleWriter database while the same root and writer locks remain held.
[The owning rule](FUNCTIONS.md#operation-scoped-control-writer) distinguishes database and transaction lifetime.

Source/Prepared immutable objects and external Qdrant effects belong to their existing owners; no writer
transaction spans their I/O. Legacy journals, authority/DEK APIs and exclusive fixtures remain removed.
NeedsRepair is distinct from corruption/unsupported format. The guarded writable-open capability may call
recover_plain_control: validate a recovered owned copy, recheck and recover/clean-close/inspect the original.
It never resets format metadata or copies candidate bytes back. Read-only opens remain non-repairing;
unsupported/corrupt originals are refused unchanged.
