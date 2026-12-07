# search-control-redb

Plain root metadata, guarded source/preparation state and publication share `control/control.redb` through
[vendored redb 4.5.0](../../vendor/redb/ELIOT_VENDOR.md). Source/Prepared bytes and Qdrant effects retain their
existing owners. No write transaction spans their I/O; ordinary reads never repair or substitute latest data.

[FUNCTIONS.md](FUNCTIONS.md) is the single rule owner:

| Change | Read |
|---|---|
| Reuse the Index database owner | [Operation-scoped writer](FUNCTIONS.md#operation-scoped-control-writer) |
| Concurrent read/write admission and actual handle conversion | [W3a modes and locks](FUNCTIONS.md#w3a-shared-readers-and-serialized-writers-selected-target-not-yet-implemented) |
| Identity, metadata and point location | [One source row and point-binding table](FUNCTIONS.md#one-source-row-and-one-point-binding-table) |
| Fixed publication input and selected tables | [Capture](FUNCTIONS.md#restartable-generation-input-capture) |
| Retained logical views without idle redb snapshots | [W3c reads](FUNCTIONS.md#published-view-read-lifetime) |
| Repair under exclusive root ownership | [Guarded engine recovery](FUNCTIONS.md#guarded-engine-recovery) |
| New tables, format rule, producer attempt markers, managed-server stop fields | [Format and tables by program](FUNCTIONS.md#control-format-version-and-tables-by-program) |

The selected source row projects a document card; one tagged point-evidence table distinguishes body from name
locations. Name bytes stay in catalogue metadata or Prepared, not both. W3a retains the legacy snapshot until
W3c converts the entire query closure to versioned/immutable rows. These are planned changes, not delivered status.
Publication's [recovery owner](../search-index-qdrant/search-publication/FUNCTIONS.md) retains uncertain remote
obligations and served evidence; CONTROL adds no second lifecycle journal.
