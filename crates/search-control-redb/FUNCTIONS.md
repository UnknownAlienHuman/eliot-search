# Plain control metadata, current sources and preparation

> Bounds on sources, objects, results, queries and time stated below describe current code. They are ceilings
> that [W3](../../docs/implementation/README.md#w3) removes; do not keep or extend them. Fixed descriptor,
> manifest and transport page sizes remain working-set bounds only, never a maximum source/corpus/delta size.

The retained CONTROL implementation owns control/control.redb through vendored redb 4.5.0. The existing plain_control_meta format marker and all root initialization, read-only inspection, empty-probe, savepoint, and incomplete-discard rules remain unchanged.

## Operation-scoped CONTROL writer

[ControlWriter](src/plain_control.rs) owns one existing validated redb Database for Index source/preparation,
staging and upload. The daemon transfers that same owner into publication instead of reopening/clean-closing
the database for every row/page. Borrowed methods create short read/write transactions; every write still uses
normal durable commit. No transaction spans source/object I/O, RPC, transform work or output. A live Database
between transactions is not a long-lived write transaction or another state/service layer.

The owner explicitly closes on success, error or cancellation before native read-only acceptance, final
publication CAS and PublishedView creation. Standalone native read-only captures remain separate entrypoints.
A failed borrowed commit returns Database: stop and close before observation. Reading the still-live database
cannot establish durable acceptance. Displaced unused path-opening publication APIs are removed, not wrapped.

### W3a shared readers and serialized writers (selected target; not yet implemented)

Ordinary Search, Exact, window and CONTROL-read operations hold the root shared lock. Every CONTROL mutation
holds that root lock shared plus the root's exclusive `writer.lock`, from its first guard-sensitive CONTROL read
through its last CONTROL commit. Initialization, incomplete-root recovery, maintenance, empty probes and
persistent-savepoint probes keep the root exclusive and use redb's default `ExclusiveWriter` mode.

Every redb handle opened while the root is shared uses explicit `ConcurrencyMode::SingleWriter`: writable
`Database` opens, `ReadOnlyDatabase` opens and the `FileBackend` format probe. This includes `ControlWriter::open`,
`pin_published`, the ordinary root format classifier, the short final publication CAS, and standalone admission,
Retain and Prepare writes. The final CAS closes the long staging `ControlWriter`, then opens one short SingleWriter
database while the same root and writer locks remain held. A writer lock acquired only around an individual write
transaction is insufficient when an operation first reads a selection or publication guard and later acts on it;
serialize the full CONTROL capture/mutate/commit sequence or revalidate the exact capture after lock admission.

`open_plain` acquires shared root ownership before opening CONTROL. Any pre-lock check is layout-only;
reclassification under the acquired root lock performs the SingleWriter CONTROL probe. This lets readers and a
writer classify the same Current root without default `ExclusiveWriter` turning the writer into `Busy`. Each
read-only database handle uses an independently opened file, never a cloned or duplicated descriptor. One handle
may issue several `begin_read` calls after another process commits: a new transaction sees the latest committed
snapshot while an existing transaction retains its old snapshot. Keep each `ReadOnlyDatabase` alive until its
dependent transactions are dropped; `close` releases locks immediately and later reads through surviving
transactions fail. W3a therefore keeps the current snapshot/database ownership until the W3c published-row cutover below.
Do not shorten the snapshot while any query read still depends on unversioned mutable state.

Every `Database::open`/`ReadOnlyDatabase::open`/`FileBackend::new` below is converted in the same change; a
handle that stays default-mode runs only under the exclusive root:

| Site | Today | W3a mode |
|---|---|---|
| plain_control.rs:99-105 `ControlWriter::open` (`Database::open`) | default `ExclusiveWriter` | `Database::builder().set_concurrency_mode(SingleWriter)`; caller must hold `open_plain_writer`'s guard |
| plain_control.rs:232, 574 `FileBackend::new` (read-only format probe, empty probe) | default | format probe: SingleWriter `ReadOnlyDatabase`; empty probe: exclusive root only |
| plain_control.rs:721 recovery copy | default | exclusive root only |
| current_source.rs:559 (`capture_selections`), 1148 (`capture_current_source`), 1650 (`load_current_source`, the uncertain-commit observation of `commit_current_source`); current_preparation.rs:489 (`read_view`, behind standalone capture and commit observation); publication.rs:392 (`observe`, behind `read_upload_page`, `read_generation_source`, `validate_generation` and commit observation), 1703 (`pin_published`, also reached through `open_published` at 1738) | `ReadOnlyDatabase::open` default | SingleWriter `ReadOnlyDatabase`, shared root |
| current_source.rs:1431 (`commit_current_source`); current_preparation.rs:611 (`select_settings`, behind `ensure_preparation_settings`), 754 (`commit_preparation`); publication.rs:422 (`edit`, behind `commit_generation`, the final CAS) | `Database::open` default | SingleWriter `Database`, `open_plain_writer` guard |
| object_marks.rs:233 (`ObjectMarks` seed), 319 | default read-only | unchanged: stopped-root maintenance, exclusive root |
| daemon: native_root_command.rs:438 (`index_command` ControlWriter), prepared_source.rs:168-182 (`ensure_preparation_settings`/`commit_preparation`), published_corpus.rs:786 (publish-prepared), archive_import.rs:182, archive_export.rs:280 and published_corpus.rs:717 (`open_published`), framed_search.rs:217 and framed_search/window.rs:60 (`pin_published`) | follow the callee | follow the table rows above |

`Database::open` replays or repairs a dirty file, so a writable handle is safe only while `writer.lock` or the
exclusive root excludes every other writer; shared-mode inspection uses `ReadOnlyDatabase`, which reports
`NeedsRepair` instead. `Database::has_persistent_savepoints` works only in default `ExclusiveWriter`
(vendor/redb/src/db.rs:697-711, `StorageError::Unsupported` otherwise); shared-mode inspection therefore skips the
probe, and the savepoint probe stays in plain_control.rs:314 (empty probe), object_marks.rs:234 and recovery,
all exclusive root.

A second writer never queues: `open_plain_writer` returns `PlainRootError::WriterBusy` at once, and the root
command prints `{"error":"writer_busy"}` with exit 2 ([root admissions](../search-runtime/search-runtime-owner/FUNCTIONS.md#w3a-admission)).
Index holds `writer.lock` for its whole run, so Retain, Prepare and selection writes fail fast with `writer_busy`
while an Index runs; readers are unaffected. search-control-redb cannot take the root guard (the dependency runs
the other way), so writer call sites pass the path from `PlainRootGuard::writer_control_path()`.

This is the selected W3 ownership boundary, not a claim that all current entrypoints already follow it. Move
the Index-owned `ControlWriter`, `inspect_plain_control` and `pin_published`, `commit_generation`'s post-staging
open, and standalone `commit_current_source`, `ensure_preparation_settings`, and `commit_preparation` together.
No write transaction extends across file, object, transform, Qdrant or output I/O.

## CONTROL format version and tables by program

`plain_control_meta` keeps its single row `format_version: u64 = 1` (plain_control.rs:23-25). Every program below
adds tables without changing that row, so programs land independently in any order:

- **Closed registry, not a closed list.** `catalogue_names` (current_source.rs:787-825), the `TABLE_NAMES: [&str; 5]`
  all-or-none publication group (publication.rs:31) and object_marks.rs:245 (`names.len() >= 5 + TABLE_NAMES.len()`,
  a table-count ceiling to delete) become one `KNOWN_TABLES` registry in a new `tables.rs`. Each program appends its
  names there in the same change. Allowed catalogue = `plain_control_meta` plus any subset of the registry, where
  the source group (`source_state`, `current_source_rows`, `current_source_locators`) and the five-table
  publication group stay all-or-none as today. A table name absent from the registry returns
  `UnsupportedSchema`; this is how a newer root refuses an older binary.
- **Create empty at first writer open.** A binary creates each registered table of its programs, empty, at the
  first writable open under `writer.lock` (or the exclusive root) that needs it, in the same transaction as
  its first row. A reader treats an absent registered table as empty and never creates it (`open_table` on a
  `ReadOnlyDatabase` that lacks the table is read as zero rows).
- **Row schema versions.** Every row value starts with a `u8` schema version; unknown version -> `Unsupported`.
  The meta `format_version` increments only for an incompatible change of an existing table's meaning; then older
  binaries refuse (`stored_version != FORMAT_VERSION`, plain_control.rs:298) and a migration is its own program.
  The meta row-count check (`meta.len() != 1`, object_marks.rs:~258) keeps meaning "only the format row".

Tables by program (responsibilities are in the table under [Publication state](#publication-state-and-snapshot)):

| Program | New CONTROL tables or row changes |
|---|---|
| W2 | no table. Target rows gain `hosted_by` and `stop_mark` ([fields](#managed-server-stop-fields)): before W3c, the current/pending target records in `publication_state` and the `retired_generations` rows (publication.rs:31-37); after W3c, `physical_generations` rows |
| W3a | none (file locks only) |
| W3b | none. Row validators accept `ObjectRef.format_version` 1 or 2 and any length; `current_source_totals` loses its ceiling; reads become the [paged APIs](#w3b-paged-catalogue-and-capture). Scan staging is a disposable scratch redb outside the root, never CONTROL ([layout](../search-source/README.md#w3b-scan-staging)) |
| W3c | `physical_generations`, `generation_delta_pages` (the five existing publication tables are unchanged in name); `generation_sources` rows gain `valid_from/valid_to` |
| W3d | none (continuation spool is scratch outside CONTROL) |
| W4 | `collections` (128-bit collection id -> editable name, root locator and `member_namespaces` list), `source_memberships`, `scope_sets`, `scope_set_members`, `scope_set_selectors`, `generation_membership_pages`, `generation_collection_bindings`, `generation_member_paths`, `generation_member_components`, `generation_name_metadata_pages` |
| W5 | `published_view_profiles`, `vector_fill_progress` (key `(PhysicalGenerationId u64, slot name)`, value `{next_point_ordinal u64, filled u64}`, advanced in short transactions so the next Index resumes), `semantic_coverage` (key `(PhysicalGenerationId u64, profile slot, point kind, scope_set_id u64)`, value `{total u64, with_vectors u64}`; maintained at publication and fill; a path-narrowed scope without a set reports `unknown` per the [query recipe](../search-query/README.md#semantic-coverage)) |
| W6-W7, W9-W10 | `producer_attempts` ([below](#producer-attempt-markers)); Prepared records themselves live in objects, not CONTROL |
| W8 | `reconcile_status`, `TableDefinition<&[u8], &[u8]>`. Key: 16 bytes, a `CollectionId` u128 big-endian; before W4 there are no collections and the one row uses key 0 (the root-wide admission union). Value: `u8` schema 1, `last_started_unix_ms` u64 LE, `u8` completed flag, `last_completed_unix_ms` u64 LE (0 when the flag is 0), `last_success_started_unix_ms` u64 LE (0 = never), `last_full_unix_ms` u64 LE (0 = never), `u16` LE error length, then that many ASCII bytes of `last_error_code` (0 = none). The worker writes it in short transactions under its writer guard; status reads it instead of scanning the corpus ([worker](../search-runtime/search-runtime-owner/FUNCTIONS.md#w5w8-worker-lifetime-and-stopped-root-maintenance)). API, in a new `reconcile_status.rs`: `pub struct ReconcileStatus { last_started_unix_ms: u64, last_completed_unix_ms: Option<u64>, last_success_started_unix_ms: u64, last_full_unix_ms: u64, last_error_code: Option<String> }` (the two timestamps feed the worker's has-work check), `ControlWriter::put_reconcile_status(&self, collection: u128, row: &ReconcileStatus, deadline, cancellation)` and `read_reconcile_status(path: &Path, collection: u128, deadline, cancellation) -> Result<Option<ReconcileStatus>, PlainControlError>` (SingleWriter `ReadOnlyDatabase`; an absent table reads as `None`). Desired-state and pending-preparation rows are the existing ones |
| W11 | `history_tips` (key `(history namespace id, ref name)`, value last ingested commit id) for incremental ingestion; each commit is a source in the per-repository history namespace, so it otherwise uses the existing source tables ([history](../search-source/README.md#history-acquisition)) |
| W12 | none: note citations and reverse links are Qdrant `relation` points; citation staleness is computed at Inspect/Follow time against the pinned view ([notes](../search-query/README.md#version-bound-notes)) |

<a id="managed-server-stop-fields"></a>
### Managed-server stop fields (W2)

Target rows (row schema version bump) add the fields below. Before W3c these are the current/pending target
records in `publication_state` and the `retired_generations` rows; after W3c they are `physical_generations` and
`retired_generations` rows:

| Field | Type | Meaning |
|---|---|---|
| hosted_by | `[u8; 16]` | `server_id` of the managed server that holds the target collection, copied from `qdrant/endpoint` when the target is reserved; all zero = an explicit `--qdrant-url` server (never stopped by ELIOT) |
| stop_mark | `u8` + `[u8;16]` + `u64` | `0` none; `1` stopped-verified, with the `server_id` and the stopped process's `process_creation`. Written only by `stop-backend`/maintenance under exclusive root, per target by operation-revision CAS |

Unmarked rows stay conservative. A mark means only that old request actors are gone; the next start with the same
`server_id` runs WAL recovery and exact readback before the publisher accepts a fixed pending result.

Until W3c creates `physical_generations`, W2 stores the same two fields in the existing JSON records:
`Generation` (current and pending, in `publication_state`) and `RetiredGeneration`, both as
`#[serde(default)]` fields `hosted_by` and `stop_mark`. W3c copies them into the row it creates for that physical
generation; the meaning does not change.

<a id="producer-attempt-markers"></a>
### Producer attempt markers (D5)

Native producers (PDFium in a short-lived child process, tree-sitter, ONNX) are guarded by one CONTROL table
`producer_attempts`:

| Part | Encoding |
|---|---|
| key | encoded input `ObjectRef` (u16 format_version, u8 kind, 32-byte digest, u64 byte_length = 43 bytes) followed by `producer_profile`: u16 length + UTF-8, exactly `pdfium@<components.json pdfium version>/<extraction_profile>`, `tree-sitter@<structural_profile>/<grammar crate version>` or `onnx@<profile_id>` (a new library release is a new key and therefore one fresh attempt) |
| value | `{schema u8 = 1, state u8 (1 running, 2 crashed), strikes u8, cause u16, started_unix_ms u64, pid u32, process_creation u64}` = 25 bytes, little-endian; `pid`/`process_creation` name the process that runs the producer (the child for PDFium, the daemon otherwise); `cause` is the [preparation cause code](../search-prep/README.md#prepared-codec-2) of a `crashed` row (5 or 12), 0 while running |

Rules ([preparation view](../search-prep/README.md#native-producer-isolation)):

- **Start.** Under the same `writer.lock` hold that will commit the result, insert or replace the row with
  `state` 1, keeping `strikes` from an existing row (0 for a new key), and commit durably immediately before the
  producer starts.
- **End.** Delete the row in the transaction that commits the result (`commit_preparation` Ready or Gap, or the
  vector fill's batch commit), or, when the run ends by deadline, cancel or writer I/O failure, in a transaction
  that changes no outcome.
- **Stale row.** A `state` 1 row found at writer open whose `(pid, process_creation)` names no live process is a
  strike: `strikes += 1`. At 1 the row stays `running`, and the next normal attempt for the key runs once more and
  replaces it. At 2 it becomes `state` 2 with `cause` 5.
- **Parent-observed failure.** A parent that sees its extraction child exit without DONE/FAIL, or kills it for
  idleness, writes `state` 2 at once with `cause` 5 or 12.
- **Crashed rows.** A `state` 2 row is terminal for that exact key; the producer's effect while it exists is in the
  preparation recipe. Nothing retries it automatically. `prepare-source --retry` deletes the `state` 2 rows of that
  SourceId's current input and Prepared refs; object collection deletes rows whose input object is collected.
- **Live row.** A `state` 1 row whose process is still alive cannot occur under writer.lock; it means `WRITER_BUSY`
  was bypassed and is reported as corruption.

## Source operation

The ordinary current catalogue stays in this same database. W3/W4 separates durable source identity and
membership from retained content:

- source_state stores the source-row schema version, persisted SourceNamespaceId and non-reset wanted_corpus_revision, the non-reset ScopeSetId allocator high-water, plus durable admitted-selection records. Registration creates SourceNamespaceId before body acquisition; import preserves the served portable identity.
- current_source_rows stores catalogue members keyed by independently generated, never-reused SourceId. Each row contains identity, current locator facts and processing status; its retained Source/ObjectRef head and successful preparation outcome are optional.
- current_source_locators maps exact OS-native locator bytes to SourceId.
- source_memberships stores normalized `(CollectionId, SourceId)` edges and per-membership root-relative path/class, so a collection can contain many sources and one source can belong to many collections.

W4's scope selector is a scalar `ScopeSetId` on every body-unit and name-unit point. The ID interns an immutable,
sorted set of `(CollectionId, source_class)` pairs; it is independent of relative paths, which remain exact paged
membership rows. CONTROL stores the canonical set-to-member pages and an ordered paged
`(CollectionId, source_class) -> ScopeSetId` inverted index in this same database. Hashing is only a candidate
lookup: stream and compare the exact sorted pairs before reusing an interned ID. Once assigned, an ID is never
rebound to different members. Retain interned members and inverted rows while a published current/pending/pinned
view or a retained Qdrant point can still name them. After all such references drain, delete those pages/index
rows; the never-reused ScopeSetId allocator high-water survives so an old ID is never assigned again. Do not
retain all historical sets solely to preserve the intern table.

Each versioned `generation_sources` row binds its exact membership-page root/count, interned ScopeSetId,
lossless component-delimited `source_locator_key`, catalogue metadata revision/page root and exact Prepared name bindings, current-point
root and checked counts to the captured source/registration/wanted guards. The same generation snapshots each
CollectionId's exact native root/path binding and revision; membership pages keep the exact relative path and
class. The source version also retains the exact native locator bytes, while `source_locator_key` is derived from
those bytes and copied into every body/name point. The existing `current_source_locators` table remains keyed by
exact native bytes for CONTROL-side identity checks. Prefix compilation is permitted only when the pinned
collection-root record, membership-relative path and source locator prove that joining root plus relative path
yields that exact locator. Otherwise the runtime resolves the request through paged exact `source_key` selectors.
Collection names and logical views are not assumed to map to filesystem prefixes.

Path, basename and directory-component lookup reads `generation_member_paths` and
`generation_member_components` from the pinned published snapshot, never current `source_memberships` and never a
whole-catalogue/source-key scan. Each index result preserves its exact CollectionId, SourceKey, class and
membership binding so an overlapping collection cannot lend another membership's path/class. These are ordered
versioned indexes. Source/card/membership rows and query at publication `g` accept only rows with `valid_from <= g` and (`valid_to` absent or
`valid_to > g`). The active `scope_set_selectors` rows similarly contain only set IDs present in the published
view and their exact active-source/point counts, not every interned, staged or retired set.

Index deltas stage index-row closes at `h` and replacement rows born at `h` in bounded transactions. They do not
change what readers pinned at `g` can select. Only after every index page/count and remote point effect is
verified does the short final CAS expose `current=h`; it switches the source-root/count header, not a
corpus-sized index vector. The pinned old read transaction retains the old index snapshot. Cleanup follows the
existing floor and view locks. If `h` was never published and no remote effect could have been dispatched,
restore the old local index closes and discard local `h` births before reserving a later sequence. After possible
remote dispatch, terminality alone does not authorize abandoning `h` and advancing the same physical generation:
remote closes/births could then become visible. Roll the complete fixed result forward under its original guards,
or preserve committed `g` and use a fresh physical successor. Unknown effects also keep the dispatch fence until
its actual recovery boundary. Closed path/component/selector versions remain while
a pinned view can name them, so this history can grow under long-lived views and is reclaimed only through the
existing floor/lock order.

### One source row and one point-binding table

`SourceCard` is the output projection of `generation_sources`, not another durable entity. The versioned source
row owns locator/status, optional retained/preparation heads, membership/page roots and discovery-field bindings.
Keep only fixed-size roots/references in that row; field directories and name-binding lists are paged, never a
per-source Vec of all headings/authors/fields.
There is no `generation_source_cards`, card ID or `logical_card_count`: document count is `source_count`.
`status_revision` stays distinct from the name-input revision, so a status-only update leaves points unchanged.
Bodyless Pending/Unavailable sources still have this row and searchable available names.

Keep name bytes with their existing owner. Catalogue-only fields such as a basename use immutable paged
catalogue metadata; extracted titles/authors and structure names use the exact retained Prepared metadata or
structure record. CONTROL binds those records to the source; it does not copy their text into another metadata
store. A normalized label can differ from its raw source spelling. Preserve an optional genuine source mapping
separately, never interpreting the label's offsets as body offsets.

`generation_evidence` is the single point-ID lookup. Common source identity and publication validity precede a
small tagged location: **Body** carries the real Source/Prepared/unit/range binding; **Name** carries an immutable
catalogue-field or Prepared-field/structure binding and byte range. The tag selects validation and reading; it
is not an all-optional generic record. Name evidence cannot manufacture a body excerpt or body ReadRef.
Both kinds use one ordinal allocator and one per-source current-point root. Fixed-work name partitions cover
every field without joining unrelated fields or imposing a unit-count ceiling.

An indexed name-input or source-mapping change replaces that source's complete name projection. A body change
refreshes names only where their source mapping/input changes; status-only changes send no points. A changed
body/selector payload replaces its complete affected point set. Reuse content-derived work, not occurrences
inside a changed projection. The publisher owns exact close/insert IDs.

Registration/admission persists SourceNamespaceId, the stable SourceId, locator mapping and membership edge before reading source bytes. Repeating the same membership/locator registration is idempotent; it does not mint a second pre-body ID. A row with no retained head is a real `Pending`/`Unavailable` catalogue member, not Empty, not a preparation gap, and not an ObjectRef placeholder. A failed body acquisition preserves that member and its memberships. Later successful retention attaches the immutable Source ObjectRef to the same SourceId under the captured locator/row/membership revision CAS.

Standalone registration/read capture uses ReadOnlyDatabase/short transactions; Index borrows ControlWriter transactions. Capture the namespace, SourceId, locator binding, row revision, membership set/revision and registration revision before file I/O. The native read-only open cannot repair or create the control database. No table is written by a read capture. Unknown or partial table layouts are refused before source acquisition.

After the immutable object has been published and read back, `commit_current_source` opens one short write
transaction in this same control.redb. It compares the captured namespace, stable SourceId, exact locator,
membership revision and current source-row revision. It then attaches the ObjectRef to that same member and
advances the retained-head revision/wanted guard. Identical ObjectRef plus native file key is a logical no-op;
a changed key/revision remains an update even when bytes match. A stale/corrupt CAS leaves the old retained head
and memberships untouched; the new object may remain unreferenced.

Standalone capture/observation uses ReadOnlyDatabase; the borrowed Index path uses ControlWriter transactions.
Standalone uncertain-commit observation occurs only after closing its database; a failed borrowed commit stops
the owner before any later native read-only observation. A catalogue row with no retained head cannot be used
as a Source ObjectRef or passed to preparation. Source-row decoding rejects ObjectKind::Prepared.

Current source tables are ordinary Current-root user data. They do not change the initialization format marker. The existing unfinished-root emptiness probe still recognizes only its original empty states; any additional table or persistent savepoint remains nonempty and ineligible for discard. Regular source operations do not call the empty probe.

Index reads the catalogue with `ControlWriter::current_source_page` (capped today by the count/byte ceilings). W3b makes it an ordered,
read-only source cursor with bounded pages plus a disk-backed stable observation for large selections ([paging](#w3b-paged-catalogue-and-capture), [scan staging](../search-source/README.md#w3b-scan-staging)); it must
not wrap a whole `Vec<CurrentSourceRecord>` in transport pages. `remove_current_sources` compares the exact
scope/namespace/locator observations and removes only confirmed collection-membership edges. A source member
remains while any collection membership/explicit retain membership exists; remove the source identity/head only after its last
membership is confirmed absent. Removal is bounded and advances the wanted guard once. It does not delete
immutable objects or already-saved publication evidence. Excluded-but-present and inaccessible observations do
not authorize removal.

## Catalogue capacity and bounded reconciliation

Source schema v2 stores exact current_source_totals in source_state; legacy v1 remains readable only through
its supported bounded paths. W3 evolves these checked totals to cover catalogue rows, locator bindings, many-to-
many membership edges and optional retained/preparation heads. The CONTROL-owned ceilings W3b deletes (verified file:line; the complete cross-crate list is in the
[object-store recipe](../search-source/search-revision-store/FUNCTIONS.md#w3b-ceilings-to-remove)):

| Where | Ceiling |
|---|---|
| current_source.rs:42-43 | `MAX_CURRENT_SOURCES = 4096`, `MAX_CURRENT_SOURCE_BYTES = 16 MiB`; checks at 96, 364, 590, 690, 1238, 1255, 1272, 1334 |
| current_source.rs:39, 299, 743, 755, 879, 1719 | `MAX_LOCATOR_BYTES = 32 KiB` (a locator longer than this is an error today, below the Windows maximum of 32,767 UTF-16 units = 65,534 bytes). Remove it: the row already stores the locator as `u32 LE length ‖ bytes` (`encode_record`, current_source.rs:883-892), and `current_source_locators` keys are the raw locator bytes. Validity becomes nonempty, length fits u32, and (Windows) an even byte count |
| publication/codec.rs:244, 266 | `encode_source`/`decode_source` refuse a `generation_sources` value over 64 KiB; that value embeds the locator, so this is the same ceiling. Remove; the value is already length-prefixed per part |
| current_source.rs:877, 942-944 | `format_version != SOURCE_OBJECT_FORMAT_VERSION` (1 only) and `byte_length > MAX_SOURCE_OBJECT_BYTES` in `encode_record`/`decode_record` |
| current_preparation.rs:337-338 | Source ObjectRef accepted only with format_version 1 and `byte_length <= MAX_SOURCE_OBJECT_BYTES` (the `> 0` Prepared check at :339 stays: a Prepared artifact is never empty) |
| publication.rs:45-49 | `MAX_SOURCES = 4096`, `MAX_CAPTURE_BYTES = 16 MiB`, `MAX_STAGED_BYTES = 512 MiB`, `MAX_POINTS = 1,000,000`, `MAX_RETIRED = 8` |
| publication/codec.rs:66-74, 118-124 | per-kind object byte bounds (8 MiB Source, 64 MiB Prepared) and `format_version != 1` when decoding page/evidence ObjectRefs |
| object_marks.rs:165-169, 245 | per-kind object byte bounds and `format_version != 1` (the Prepared `== 0` check at :171 stays); `names.len() >= 5 + TABLE_NAMES.len()` table-count cap |

Not ceilings and kept: the 64 MiB `EMPTY_PROBE_BYTES` (plain_control.rs:26) only decides whether an unfinished
initialization database is still an empty preformat file, never limits a populated root. Accounting includes encoded metadata rows AND locator/membership bytes, not Source
object content size. Source mutations
compare guards and projected totals in the same transaction; inserts/replacements cannot commit an unreadable
catalogue. Current readers and publication paths enforce the same accounting even when publication's own
capture-byte charge is below its separate cap. Publication `source_count` is the number of deduplicated
catalogue SourceIds, including Pending/Unavailable members and Empty/Gap retained outcomes; it is not a Qdrant
point count. Keep source, name-unit and body-unit counts; derive total points with checked addition. Mismatched v2 totals are corruption,
not silently rebuilt counters.

Index completes a stable ordered observation and preflight before row mutations. Its projected union includes
outside-scope rows and only confirmed in-scope missing removals. W3 removes the current source-count,
catalogue-byte and publication-capture-byte ceilings; it replaces them with bounded redb/object pages and
disk-backed spill for inventory merges. `current_source_totals` remain exact checked accounting, not a threshold.
Legacy v1 rows are streamed through a migration cursor and compared with the exact new totals; an unreadable
row is an error, never an excuse to drop an unread subset. No reset or query-time repair is allowed.
Uncertain/unreadable observation authorizes no removal. The Unix OsString import correction is source-only
evidence; it is not a Unix build/native qualification.

<a id="w3b-paged-catalogue-and-capture"></a>
### W3b paged catalogue and capture

Every full read below becomes a cursor over the table's existing key order. A page size is a default named
constant (`PAGE_ROWS = 1024` in current_source.rs, reused by publication.rs); a page ends at that many rows and
never because of a byte or count total. The cursor is the last key returned, exclusive.

| Today | W3b shape | Callers to move |
|---|---|---|
| `ControlWriter::current_source_page(after: Option<SourceId>, ..)` (current_source.rs:1687) stops at `MAX_CURRENT_SOURCES`/`MAX_CURRENT_SOURCE_BYTES` | Same signature; stops at `PAGE_ROWS`. SourceId byte order; cursor = last SourceId | native_root_command.rs:445, 471; tests/source_cas.rs:91 |
| `ControlWriter::preflight_current_sources(selected: &[&Path], observed, removed, ..)` (current_source.rs:1752) adds every selected locator to check a limit | `preflight_current_sources(observed, removed, ..)`: checks stored totals equal the paged `observed` and that `observed - removed` does not underflow. No limit remains to check; each later insert updates `current_source_totals` with checked addition in its own commit | native_root_command.rs:459 |
| `ControlWriter::capture_corpus(..) -> CorpusCapture` (publication.rs:915) with `sources: Vec<CapturedSource>` | `capture_corpus` returns `CorpusCapture` without `sources` (header: current, pending, namespace, wanted revision, state). `capture_page(&self, capture: &CorpusCapture, after: Option<SourceId>, ..) -> Result<Vec<CapturedSource>>` opens a short read transaction per page, re-reads `wanted_corpus_revision` and returns `Stale` when it differs from the capture (the caller recaptures). Totals accumulate across pages and are compared with `current_source_totals` on the last (empty) page. A changed row always advances the wanted revision, so equal revisions prove every page comes from one logical state | published_corpus.rs:637, 650, 659 and `stage_capture` (published_corpus.rs:602). publication/restore.rs:26, 63 drop their `MAX_SOURCES`/`MAX_CAPTURE_BYTES` checks the same way |
| `ControlWriter::retired_generations(..)` (publication.rs:972) reads all rows, capped by `MAX_RETIRED` | `retired_page(after: Option<u64>, ..)` by sequence key; `MAX_RETIRED` and its checks (publication.rs:644, 1314, 1359) are deleted. Retired rows leave through the existing retirement cleanup | published_corpus.rs:577 |
| `PublishedView::source_inventory(..) -> Vec<CapturedSource>` (publication.rs:1558) | `PublishedView::source_page(after: Option<SourceId>, ..)` over `generation_sources` keys of the view's generation | archive_export.rs:286, archive_import.rs:197, decoded_exact.rs:231, raw_exact.rs:106 |
| `PendingGeneration.staged_bytes`, `Generation.point_count`/`page_count` checked against `MAX_STAGED_BYTES`/`MAX_POINTS` (publication.rs:347-361, 769, 824, 1624) | Same fields as exact checked u64 accounting; overflow is `PublicationError::Limit` (representation limit only) | none outside publication.rs |

The fixed-shape JSON records keep their size checks: `publication_state` at 16 KiB (`state_bytes`,
publication.rs:324-326) and one retired row at 4096 bytes (publication.rs:1308). Their fields are fixed scalars, so these checks bound a
record shape, not data volume.

## Durable selections

AdmittedSelection { path, kind: SelectionKind::File|Tree } records desired filesystem scope independently of
observed source rows. admit_selection persists bounded versioned native-locator/kind records in the existing
source_state table; identical admission is a logical no-op. Deletion does not clear admission or change its
known kind. No new table/database or root format is introduced.

capture_selections uses native read-only CONTROL. Legacy roots with no records return no admissions and are
not migrated by reading. Bare index turns that absence into INDEX_SELECTION_REQUIRED. A retain-file source row
is not an implicit admission. Admissions also do not prepare or hide unrelated current source rows from the
publication owner's full matching-preparation check.

## Current preparation

[current_preparation.rs](src/current_preparation.rs) adds the optional current_preparations table in this same database. Each SourceId row binds namespace/source identity, selected PreparationSettings with a non-reset settings revision, a non-reset outcome revision, and an optional bound Ready/Gap outcome. An outcome binds source-row revision, registration revision, exact input ObjectRef and settings; Ready references a Prepared object, while Gap contains one closed reason.

- ensure_preparation_settings initializes defaults only when no selection exists. It preserves an existing selection, its settings revision, stored outcome and outcome revision.
- Standalone capture_preparation uses a native ReadOnlyDatabase snapshot; ControlWriter::capture_preparation uses a short read snapshot on its owned database. Both capture source/settings/expected outcome together. It creates no database/table and performs no repair. Absent selection, missing source and malformed/unsupported schema remain errors.
- commit_preparation runs after object publication/readback and saved-artifact decoding. In one short transaction it compares the exact captured source row, namespace/registration/input, settings value/revision and expected outcome value/revision, including absence. A-B-A value equality cannot bypass non-reset revision checks.
- Identical outcomes preserve logical revisions. A late Gap cannot replace a usable Ready for the same wanted semantic binding. Any stale completion fails without changing the newer logical head; an already-written object may remain unreferenced.

Standalone preparation opens its database for settings/outcome writes; Index borrows the operation's ControlWriter. Failed borrowed commits stop and close before observation; standalone unknown-commit observation also follows close. No write transaction spans source/object/transform I/O. Read-only capture preserves physical bytes; writable stale rejection or a logical no-op can still change redb's physical file bytes.

Preparation rows are ordinary Current-root user data. They do not change the root format or weaken persistent-savepoint/incomplete-discard safety. [Daemon](../../bins/eliot-searchd/FUNCTIONS.md#prepare-source-path) is the actual caller; [unitizer](../search-prep/search-unitizer/FUNCTIONS.md) owns artifact encoding/validation, not CONTROL.

<a id="restartable-generation-input-capture"></a>
<a id="publication-state-and-snapshot"></a>
## Publication state and snapshot

The [native source CAS regression](tests/source_cas.rs) exercises the wanted-corpus guard and current
source CAS against an actual redb file and native acquisitions, with current-row readback after reopen.
The [interruption run](../../docs/audit/ANALYSIS_REGISTRY.md#publication-interruption-2026-11-17)
exercises the publication caller against Qdrant during a real outage and retry.

These are the selected publication-owner table responsibilities in the same control.redb; the program that
creates each table is listed in [CONTROL tables by program](#control-format-version-and-tables-by-program). This list
is the target schema, not a claim that every row/table below exists in current code:

| Table | Selected responsibility |
|---|---|
| publication_state | Persisted random publication namespace, non-reset PhysicalGenerationId allocator, current pair and one pending publication. |
| physical_generations | Exact physical profile, reserved (never-reused) PublicationSeq high-water, cleanup floor, next shared point-ID ordinal, checked source/name-unit/body-unit counts (total points is their checked name/body sum), publication role and unresolved-writer fence. The current pair itself lives only in `publication_state` ([layouts](#w3c-table-layouts-and-delta-lifecycle)). |
| generation_sources | Versioned published catalogue members and processing state with `valid_from/valid_to`; retained Source/Prepared heads are optional. Each row binds exact membership pages/count, ScopeSetId, source_locator_key, catalogue metadata revision/page root and exact Prepared name bindings and a sealed ordered current-point root, with checked source/name-unit/body-unit counts (total points is their checked name/body sum); genuine Empty/Gap outcomes remain explicit. |
| generation_pages | Stage 2/3A fixed body/name-point descriptors and body ObjectRef/unit/range bindings. |
| generation_delta_pages | Stage 3B bounded insert pages of one pending delta, sealed before effects. Close IDs are not paged: they are the old source rows' ordinal ranges ([layouts](#w3c-table-layouts-and-delta-lifecycle)). Delta pages are deleted after the delta commits or is discarded; committed truth is the source rows and evidence. |
| generation_membership_pages | Exact versioned `(CollectionId, relative_path, source_class)` rows for each published source; paged independently of canonical ScopeSetId membership. They feed the exact published lookup indexes, not current desired-state queries. |
| generation_collection_bindings | Exact versioned CollectionId root/native-path bindings and revisions used with relative paths to prove, or reject, direct source-locator-prefix compilation. |
| generation_member_paths | Ordered published `(CollectionId, component-delimited relative path, SourceKey, source_class, membership binding)` lookup rows with `valid_from/valid_to`; supports exact path and directory-prefix lookup without scanning the source catalogue. |
| generation_member_components | Ordered published `(CollectionId, component kind/value, SourceKey, exact membership binding)` rows with `valid_from/valid_to`; supports basename and directory-component lookup. |
| scope_sets, scope_set_members, scope_set_selectors | Immutable interned ScopeSetId metadata and canonical sorted `(CollectionId, source_class)` member pages, plus ordered `valid_from/valid_to` selector rows carrying active source/point counts. Exact comparison follows a streamed hash lookup. Staged rows at `h` are invisible to current `g`; old `g` rows close at `h`. Reclaim member pages/index rows when published, pending, pinned-view and retained-point references drain; the separate non-reset allocator high-water prevents ID reuse. |
| generation_evidence | Shared point ID, source binding and publication validity plus tagged Body or Name location. Body binds real Source/Prepared/unit ranges; Name binds catalogue metadata pages or exact Prepared field/structure ranges. One lookup validates the kind before reading. |
| generation_name_metadata_pages | Immutable fixed-work pages of catalogue-owned discovery fields only. Prepared metadata/structure is referenced at its existing owner, not copied here. Keep pages while a source version, point binding or retained read needs them. |
| published_view_profiles | One compatible embedding profile/named-vector slot and required model-artifact refs per `(PhysicalGenerationId, PublicationSeq)`. |
| retired_generations | Exact predecessor/abandoned target and ownership state. An unresolved effect keeps its never-reused physical target, operation revision, effect kinds and no-mutation/no-cleanup fence until actual terminality or the selected managed-server recovery boundary is proved. |

ControlWriter's W3 capture streams the catalogue in deterministic bounded pages from one consistent source snapshot; it does not build a full `Vec<CapturedSource>`. Every member has one published source row, projected as a SourceCard, with complete discovery-field bindings; no separate card row/point is allocated. A member with no retained body gets `Pending`/`Unavailable` status and may still have bounded searchable `name_unit` points, with no synthetic body reference. Each retained head needs a matching successful preparation or a genuine terminal Gap outcome. If refresh fails for a source with prior retained content, keep that served body binding and attach the latest observation status to its card; only successful new retention/preparation replaces body evidence. Source registration/membership, retained-head, settings, name metadata and outcome changes advance `wanted_corpus_revision` in their existing transactions; idempotent no-ops do not. An old missing counter is baseline zero without capture writes. Publication's own staging writes do not advance this guard.

The current Stage 2/3A `start_build` compares captured namespace/wanted revision, current value/revision, pending absence and its non-reset generation sequence; it reserves one never-reused complete-generation target. W3 splits that identity: a complete build reserves a fresh never-reused PhysicalGenerationId and starts at PublicationSeq 0, while a source delta advances the checked sequence within that physical generation. Captured metadata and reference pages/evidence are staged in bounded transactions before remote mutations; complete_capture seals all inputs. New ELSUPG02 pages encode 20 header bytes plus 176 bytes per point. Legacy ELSUPG01 pages remain read-only compatible: redundant text is framing-checked and discarded, never used as upload truth or rewritten during a read. Per-dispatch operation_revision rejects late callbacks for a newer attempt. Unknown pending effects remain unserved; an existing committed `(PhysicalGenerationId, PublicationSeq)` stays readable while its unresolved-writer fence blocks later mutation and cleanup. `supersede_unknown_build` atomically checks exact pending/current/source guards and durably fences the never-reused target before releasing the active pending slot for a never-reused successor. It does not settle the effect. A compact local obligation may replace unreachable staging pages only after the attempt is irrevocably non-resumable and no current, pending, pinned-view or evidence edge can reach those pages or their object refs. Retain the target and ownership, operation revision, exact possibly dispatched effect kinds and cleanup fence. Never delete or reuse the target while an old request could still execute. Served predecessor evidence and source/object refs remain reachable for their existing views.

The [managed-server dispatch fence](../search-index-qdrant/search-publication/FUNCTIONS.md#managed-server-dispatch-fence)
reuses each exact pending/retired obligation. Under exclusive root ownership, after draining request owners and
observing the current verified owned server's death, record the controlled stop outcome in bounded transactions
with exact server/storage, target and operation-revision guards. Unmarked rows stay conservative. The mark
settles no data state by itself: next-start full WAL recovery and exact publisher readback are still required.
External endpoints never acquire this outcome from a local client exit or an unavailable port.

commit_generation compares the full expected pending record, current predecessor/revision and wanted guard; it switches current, records predecessor cleanup and clears pending in one short transaction. It does not copy generation rows. Object/backend I/O occurs outside write transactions. ControlWriter is closed before this final CAS; uncertain pointer commit is observed natively read-only after its database closes.

`validate_generation` runs the complete graph validator in one native RO snapshot for initial/full-generation
publication, restart/recovery acceptance, and archive/import validation. It streams every catalogue membership,
canonical ScopeSet member and inverted selector, optional retained/preparation head, source page-root and its
body/name point IDs, published source/name-field bindings, tagged evidence row and generation page; checks
that each published source's exact membership pairs equal its interned ScopeSet, and that every point payload's
source_key, ScopeSetId and source_locator_key match that versioned binding. It also checks source/name-unit/body-unit counts and their checked point total, exact IDs/ObjectRefs, source/Prepared bindings, ordinal high-water and
complete byte coverage; and rejects missing/orphan/malformed mappings. This
full pass is not part of every healthy source edit or ordinary `open_published`.

For a healthy source delta, the predecessor must already be an accepted committed view: initially by full
generation validation, or inductively by each prior source-delta commit's local checks. A source row's sealed
ordered current-point root (its ordinal ranges, one per point kind) enumerates only that source's currently open
body/name unit IDs; it is not a catalogue scan or a whole-source ID vector in memory. Before Qdrant effects, validate the sealed insert pages and
the old ranges being closed; walk the changed source's predecessor ranges and verify every
listed ID has exactly one open matching body or name evidence row and the expected source/input/metadata binding.
Verify new IDs are unique, disjoint from the old closure, match the fixed new evidence, and have complete
page/range coverage. Compare source row, membership pages, ScopeSetId, source_locator_key, wanted-corpus and
current-pair guards. Derive checked source/name-unit/body-unit count deltas from the
verified old counts and complete new pages. After terminal Qdrant effects, read back every exact close/insert ID
and its required payload/validity. The short CONTROL
commit CAS replaces that source's page-root and counts and applies checked aggregate count deltas with the new
PublicationSeq. This inductive predecessor plus exact changed-source closure preserves integrity without
scanning unrelated sources/evidence on every edit.

`open_published`/`pin_published` checks bounded headers/pair/profile and acquires the published-view guard;
it does not run the full graph validator. Recovery runs full validation before exposing recovered state.
The one point resolver looks up `generation_evidence`, validates its Body/Name tag against the returned point,
and reads the exact versioned source row and field binding. Body reads verify retained Source/Prepared bytes;
Name reads verify its actual catalogue or Prepared field owner. Project the source's locator/status/matching
memberships directly from that source row. Never join a second card identity or substitute latest preparation.
Only selected evidence is read; this is not fresh certification of the entire catalogue.

read_generation_source supplies the fixed decoder binding for publication page hydration, not a current-row substitution. The daemon keeps one verified Prepared buffer and borrowed decoded view across adjacent pages of the same source in each upload/readback pass, dropping it at the source boundary or pass end. ControlWriter closes before native read-only acceptance/final CAS/view creation; no write transaction spans object/backend I/O.

These tables remain ordinary user data: the root format, persistent-savepoint protection and unfinished-root empty probe are unchanged. The [daemon publisher](../../bins/eliot-searchd/src/published_corpus.rs) owns actual backend readiness/canary, snapshot installation and output. The retained [publication recipe](../search-index-qdrant/search-publication/FUNCTIONS.md) owns later convergence/view-lifetime rules.

### W3 source delta and identity contract

W3 extends the existing publication state rather than adding a second database or a generic work ledger. Keep
`PhysicalGenerationId`, `PublicationSeq`, and point identity as distinct values. PhysicalGenerationId is a
root-allocated, never-reused collection/profile identity; PublicationSeq advances within that physical
generation; point identity is PhysicalGenerationId plus a point ordinal. `live_point_count` is not an ordinal
bound. Qdrant Range gte/lte/gt/lt fields use a double on the wire, so verify every sequence is an exact
nonnegative safe integer no greater than `9,007,199,254,740,991` before writing payload or constructing a
filter. For current sequence `g`, reserve the next unused `h > g` before effects; an abandoned reservation is
never reused, so `h` need not equal `g+1`. Retry the same fixed pending delta with its original `h`. If no safe
unused value remains above `g`, create a fresh physical generation at PublicationSeq 0; this internal rollover
is not a user-data quota. Every view, lock path and cleanup floor is paired with PhysicalGenerationId so a
reset cannot alias an old pin. Readback rejects nonintegral/out-of-range values.

For each changed/added/removed source, capture current pair `(p,g)` and source binding, then reserve an unused
`PublicationSeq = h` with `h > g`. Never return an abandoned `h` to the allocator; later work may use `h > g+1`,
while retrying the same pending delta keeps its original `h`. If no safe unused value remains above `g`, roll
over to a fresh physical generation at sequence 0. Before any Qdrant effect, stream the delta into fixed durable
pages. When the source's body binding or unit payload changes, close the complete old body-unit set from that
source-row current-point root and insert the complete replacement set; do not retain unit occurrences within
that changed binding. Any indexed discovery-metadata or source-mapped binding change updates the logical CONTROL
row and immutable metadata pages, then closes/replaces that source's complete `name_unit` projection; unchanged
body IDs/evidence remain unless the body binding also changed. A status-only logical-card change with unchanged
metadata revision sends zero remote name points. A body change that invalidates any source-mapped heading also
refreshes the complete name projection. Membership changes that alter ScopeSetId replace the affected body and
name sets because their Qdrant selector payload changes.
Additions/removals and Empty/Gap transitions seal the corresponding logical card and body/name-unit changes.
Every delta carries the old source rows' ranges (its close IDs), body/name insert pages, the new ranges and checked
source/name-unit/body-unit count deltas; the remote point total is the checked body/name sum. First count
each new body or name-unit projection with a bounded descriptor pass. A short allocation
transaction advances the physical generation's durable `next_point_ordinal` high-water and reserves that
checked range. Stream insert descriptors and their exact new IDs into fixed pages in short transactions (close IDs need no pages: they are the old ranges), then
seal the complete graph. Never decrement/reuse reserved ordinals when capture is incomplete, superseded, or
fails. A change before effects can replace pending pages. After effects are dispatched the sealed delta rolls forward
under its captured guards ([lifecycle](#w3c-table-layouts-and-delta-lifecycle), step 8); the newer change becomes the next delta.

Persist the one ordered operation revision and dispatch state with these pending pages. Write dispatch intent
before sending an exact-ID close or InsertOnly page; close old points at `valid_to = h` and birth replacement
points at `valid_from = h`. Record terminal acknowledgment only after the RPC completes, then verify its exact
readback. Restart may resume a not-yet-dispatched page or roll the same sealed delta forward when every prior
effect is terminal. A possibly dispatched operation without terminal acknowledgment stays unresolved: readback
does not fence it. Do not reverse or advance the same physical collection in that state.
Keep its target in the existing retired/unresolved obligation and, if work must continue, build current desired
state in a fresh never-reused physical generation. Never delete the old target while an earlier writer can still
mutate it.

The source/page/evidence inventory is read and written incrementally in bounded redb transactions. No query
copies the full catalogue, and no write transaction remains open across file, object, transform or Qdrant I/O.
Query point resolution checks the full persisted ID and its exact evidence/source binding at captured `(p,g)`; it does not require a contiguous ordinal or compare the ordinal with current live count. Complete
build/recovery acceptance validates the full graph; healthy deltas use the predecessor and changed-source proof
above. An ordinary query only reads bounded headers and returned-point evidence.

The view pin is `(PhysicalGenerationId, PublicationSeq)`, under the [view lock files](../search-runtime/search-runtime-owner/FUNCTIONS.md#view-lock-files) rule. A reader locks the pair path
`views/<PhysicalGenerationId>/<PublicationSeq>.lock` before rechecking that the physical generation is still
current and its cleanup floor in a new read transaction; it retains the original RO snapshot that backed that
sequence. A publisher commits the current pair before advancing that generation's floor. It then attempts
exclusive locks on every older pair path, deleting only those it locks, and conservatively deletes closed points
with `valid_to <= oldest still-live sequence` (or current when no older view is live). This order handles
multiple processes: an old-floor reader already holds a shared lock; a later reader sees the new floor and
retries. A floor-only sweep can retain versions hidden from both oldest and current; record this as resource
amplification. Do not imply exact live-set pruning. On physical-generation rollover, only already-pinned old
views may finish on the old collection; a delayed pin recheck sees the new current PhysicalGenerationId and
retries. Whole-collection retirement then waits for old pins and unresolved writers.

A compatible additive named-vector slot is the selected W5 schema exception to fresh physical-generation
replacement. Create the initial slot and later compatible slots with Qdrant `CreateVectorName` on the physical generation's
Multi-vector collection. For the first slot, its vector-configuration map is empty; the collection may already
contain the full lexical corpus, which stays in place. Journal each addition as the one existing
pending publication operation, wait for terminal completion, verify exact collection/slot schema readback and
slot readiness, then switch published-view metadata. For current sequence `g`, reserve unused `h > g` and
commit the profile row at `h`; the initial semantic-profile view likewise waits for its slot readiness. Do
not remove or rewrite old slots as part of this additive transition. Extra registered compatible slots do not
invalidate old views. An incompatible vector schema, text/filter/index profile, or other physical-profile
change still requires a fresh physical generation.

A vector-profile change reserves and commits an unused PublicationSeq `h > g` even when no name/body points change.
The new published-view profile row selects one compatible model/profile and named slot. Existing windows keep
their captured profile; new queries use only the selected slot, never mix vectors from
incompatible models. Old slots and model artifacts remain while current, pending work or a live paired view
still references them. Cleanup uses the same per-view metadata and lock rows, not a second profile-pin service.
Vector backfill within one selected profile may change coverage/ranking before/after completion, without
changing point validity. It is not an immutable-ranking promise.

<a id="w3c-table-layouts-and-delta-lifecycle"></a>
### W3c table layouts and delta lifecycle

This section fixes the byte shapes and steps the two sections above describe. Integers in keys are big-endian
(byte order = numeric order), integers in values little-endian, as in the existing codecs. Every new value
starts with a `u8` schema version.

**Identity.** `PhysicalGenerationId p` is the existing `Generation.sequence` (allocated from `State.next_sequence`,
never reused); `Generation::collection()` (publication.rs:144) keeps naming the collection. A complete build
commits at `PublicationSeq 0`. The point ID stays `p ‖ ordinal` ([point identity](../search-index-qdrant/search-point-identity/FUNCTIONS.md)).
Each source's points of one kind are allocated as one contiguous ordinal range: the complete builder already
does this, because it stages one source's units after another (published_corpus.rs:345-349), and a delta
allocates one range per changed source. The ranges are the source's current-point root, so close IDs are derived
from them and need no ID pages.

| Table | Key | Value |
|---|---|---|
| `publication_state` (key `b"v1"`) | unchanged | JSON `State` with `version: 2`. W3c changes `decode_state` (publication.rs:336, today refusing `version != 1`) to accept 1 and 2; an older binary refuses version 2 there. New fields: `current_seq: u64` and `current_wanted_revision: u64` (absent in version 1: `0` and `current.wanted_revision`). The current pair is `(current.sequence, current_seq)`; `CorpusCapture::current_matches` compares `current_wanted_revision`. `pending: Option<Pending>` with `enum Pending { Build(PendingGeneration), Delta(PendingDelta) }`; version 1 `pending` reads as `Build`. `Generation` stays the immutable identity of the seq-0 build |
| `physical_generations` (new) | `p u64` | `[1] ‖ JSON PhysicalGeneration { profile: String, reserved_seq: u64, floor_seq: u64, next_point_ordinal: u64, source_count: u64, name_unit_count: u64, body_unit_count: u64, relation_count: u64, role: "current" or "retired", hosted_by: [u8; 16], stop_mark: StopMark }` (`deny_unknown_fields`; `StopMark { state: u8, server_id: [u8; 16], process_creation: u64 }` with the meaning of the [W2 fields](#managed-server-stop-fields): state 0 none, 1 stopped-verified). Before W2 lands, W3c writes `hosted_by` = 16 zero bytes (an explicit `--qdrant-url` server, never stopped by ELIOT) and `stop_mark` = `{state: 0, server_id: zeros, process_creation: 0}`; W2 fills them for managed servers. Written by `commit_generation` for every build whose profile contains `validity1`; no row = legacy Stage-2 profile, which never receives a delta |
| `generation_sources` | `p ‖ source_id 16` (legacy, 24 bytes); `p ‖ source_id 16 ‖ valid_from u64` (32 bytes) in `validity1` generations | 32-byte keys: `[2] ‖ valid_to u64 (u64::MAX = open) ‖ range_count u8 ‖ (kind u8, start u64, end u64) x range_count ‖ the existing encode_source bytes`. kind 1 = body; W4 adds 2 = name and W10 3 = relation with the same layout |
| `generation_evidence` | `p ‖ point_id 16` (unchanged) | 160 bytes = legacy Body, valid from 0, open. W3c writes `[2] ‖ valid_from u64 ‖ valid_to u64 (u64::MAX = open) ‖ tag u8 (1 = Body) ‖ the existing 160-byte body evidence` (178 bytes). W4 defines tag 2 (Name) |
| `generation_pages` | `p ‖ page u64` | unchanged; written by complete builds only |
| `generation_delta_pages` (new) | `p ‖ h u64 ‖ page u64` | the existing `encode_page` (`ELSUPG02`) bytes of one insert page |

A row is eligible at `g` when `valid_from <= g` and (`valid_to == u64::MAX` or `valid_to > g`). The source row at
`g` is the one eligible row in the key range `p ‖ source_id ‖ *`. After W3c, every complete build passes
`validity1` among its tokens to `create_generation`, writes 32-byte source keys with `valid_from = 0` and 178-byte
evidence values, and writes its `physical_generations` row at commit, so its generation can take deltas.
Full validation (`verify::generation`, used by `open_published`, recovery and import) of a `validity1`
generation checks the rows eligible at the current seq: every ID in each source row's ranges has exactly one
eligible evidence row with that source's binding, no eligible evidence row lies outside those ranges, and the
counts equal `physical_generations[p]`. `generation_pages` are compared only while the current seq is 0. An
archive records the served pair through its header's `served_seq`
([archive header](../search-source/search-revision-store/FUNCTIONS.md#w3b-api)).

`PendingDelta` (JSON inside `State.pending`, `deny_unknown_fields`): `p`, `expected_seq` (`g`), `h`,
`captured_wanted_revision`, `expected_current_revision`, `sealed: bool`, `insert_pages: u64`,
`close_ranges: u64`, `acknowledged_inserts: u64`, `acknowledged_closes: u64`, `in_flight: Option<DeltaOperation>`
(`enum DeltaOperation { Insert(u64), Close(u64) }`, a page index), `operation_revision: u64`, and signed count
deltas `source_delta, body_delta, name_delta, relation_delta: i64`, applied with checked arithmetic.

**Delta lifecycle.** CONTROL code lives in a new module `crates/search-control-redb/src/publication/delta.rs`
beside codec/collection/restore/verify; the daemon caller is a new `bins/eliot-searchd/src/published_delta.rs`
called from `publish` (published_corpus.rs:743).

1. **Route.** Take the delta route when a current generation exists, its `physical_generations` profile contains
   `validity1` and equals the profile this build would create, no `Pending::Build` exists, and the next `h` is at
   most `9,007,199,254,740,991`. Otherwise use the complete route unchanged. That covers the initial build, a
   profile change, rollover, and continuing after an unresolved effect.
2. **Changed set.** Merge-join `capture_page` (SourceId order; before W3b lands, the existing
   `CorpusCapture.sources`, also SourceId order) with the `generation_sources` rows eligible at `g` (also SourceId
   order). A source is changed when it is missing on one side, or its row revision, registration
   revision, Source ObjectRef or preparation outcome revision differs. Unchanged sources send nothing. An empty
   changed set with equal wanted revisions is a no-op, as today.
3. **Reserve.** In one short transaction, compare the current pair, `current_revision` and wanted revision with
   the capture. Set `h = max(reserved_seq, g) + 1` and store it as `reserved_seq`. Write
   `State.pending = Delta(..., sealed: false)`.
4. **Stage.** For each changed source in SourceId order, in bounded transactions:
   - Count its units with a descriptor pass over the verified Prepared artifact.
   - Allocate `[start, start + n)` from `next_point_ordinal`, advancing it in the same transaction.
   - Write its insert pages to `generation_delta_pages` and evidence rows for the new IDs (`valid_from = h`, open).
   - Write the new source row at `(p, source_id, h)` with the new range.
   - Set `valid_to = h` on the old source row eligible at `g` and on every old evidence row in its ranges.
   - Add the checked count deltas.

   A removed source gets only the closes.
5. **Seal.** Set `sealed = true` with the page and range counts.
6. **Dispatch.** Before each RPC, set `in_flight` and increment `operation_revision`. Send the insert pages
   (InsertOnly, `valid_from = h`, wait=true), then `close_points` over each old range in pages of `MAX_PAGE_POINTS`
   IDs (`valid_to = h`). After each terminal return, clear `in_flight` and count the acknowledgement.
7. **Readback.** Retrieve every inserted ID (payload `valid_from = h`, no `valid_to`, the expected `source_key`)
   and every closed ID (`valid_to = h`). Any difference keeps the pending delta unserved.
8. **Commit.** First create and flush `views/<p>/<h>.lock` ([view lock files](../search-runtime/search-runtime-owner/FUNCTIONS.md#view-lock-files)). Then, in one short transaction, compare `State.current` and `current_seq` with `(p, g)`,
   `current_revision`, and `pending` with this `PendingDelta` including `operation_revision`. Set
   `current_seq = h` and `current_wanted_revision = captured_wanted_revision`, apply the count deltas to
   `physical_generations[p]`, clear `pending`, and increment `current_revision`. The current wanted revision is
   not compared here: once effects are dispatched, the sealed delta rolls forward under its captured guards, and
   the next Index sees `current_matches() == false` and builds the next delta.
9. **After commit.** Delete `generation_delta_pages(p, h, *)` in bounded transactions.
10. **Cleanup.** Run the [view lock files](../search-runtime/search-runtime-owner/FUNCTIONS.md#view-lock-files) cleanup: it deletes every older view file it can lock and sets `floor_seq` to the lowest seq still locked, or `h` (without W3a, always `h`).
    Store `floor_seq`. Call the
    bridge's `delete_closed_points(collection, floor)` (Delete with filter `valid_to <= floor`, wait=true; a
    failure leaves the points and is retried after the next publication). Then delete the source and evidence
    rows with `valid_to <= floor` in bounded transactions. Nothing eligible at a seq `>= floor` is touched.

**Restart and abandonment.** A pending delta found at the next writer open is handled by its state:

| State | Action |
|---|---|
| `sealed == false` | Nothing was dispatched. In bounded transactions, delete the rows born at `h` (source and evidence) and the delta pages, reset `valid_to = u64::MAX` on rows closed at `h`, and clear `pending`. `reserved_seq` and `next_point_ordinal` stay advanced |
| sealed, `in_flight == None` | Resume at the next unacknowledged page, then readback and commit |
| `in_flight == Some(_)` | Possibly dispatched without a terminal answer, so the [unresolved rule](#w3-source-delta-and-identity-contract) applies: `p` becomes a retired obligation with its fence, and current desired state is built through the complete route in a fresh physical generation |

**Reads at the fixed view.** `PublishedView` gains `seq: u64` and drops its long `transaction` (publication.rs:1509).
It keeps the `ReadOnlyDatabase` handle and opens one short read transaction inside each of `source`,
`source_page`, `resolve_point` and `current_wanted_revision`, with eligibility at `seq`. `resolve_point` drops the
`ordinal >= point_count` check (publication.rs:1643-1646). It requires an evidence row eligible at `seq` whose ID
lies inside a range of the source row eligible at `seq`. Counts come from `physical_generations[p]` (or, in a
legacy generation, from `Generation`). The complete query closure converts in one change, as the next section
requires.

<a id="published-view-read-lifetime"></a>
### Published-view reads after W3c

Keep the root guard and `(PhysicalGenerationId, g)` view lock for every active window; hold a read transaction
only for the current lookup page. Pinning captures one bounded header from a consistent transaction: pair,
physical/vector profiles, publication counts and requested as-of-open summary observations. Validate the
current-generation/floor race under the view lock as the publisher specifies, then drop that transaction.
This header is in the existing view object, not another durable table or snapshot registry.

Every subsequent read uses that captured pair, never current publication or desired-source rows. Before enabling
short transactions, move the complete query closure together:

| Read | Fixed-view source |
|---|---|
| Source/status/card, membership paths/components, collection roots, scope selectors; later reverse relations/target resolution/map counts | Rows eligible at captured `g` in physical generation `p` |
| Point location and field/page roots | Tagged evidence and exact source-version binding eligible at `g` |
| Canonical scope members, metadata pages, Prepared structure and retained objects | Immutable referenced content retained by the source/view dependency closure |
| Counts, selected profile and as-of-open freshness summary | Bounded captured header; later observations are separately labelled |

A page's read transaction is closed before waiting on input, Qdrant, retained-object I/O or output; copy only the
bounded exact bindings needed for that work. Continue reopens a short transaction at the same logical view.
View locks/floors protect the referenced rows/objects from cleanup even when no redb transaction is open.
Application intervals remain necessary: a new transaction can see staged `h` rows while `g` is still current.
Full graph validation may hold a snapshot for its active pass; it does not pin one during idle session time.
W3a keeps the legacy long snapshot until this complete W3c conversion; no partially converted query may use
short transactions. This removes incidental old database-page retention, not the real storage cost of old views.

## Query summary observation

The current `PublishedView::current_wanted_revision` reads the source schema/wanted guard in the SAME native RO
transaction as the pinned generation. After W3c, capture this observation and publication counts during pinning;
Continue retains those as-of-open values rather than resampling current state. It is O(1) metadata observation, not a SourceRow, filesystem or current
inventory audit. A value below the published wanted revision is corruption. No writes, new table or repair occur.
The daemon combines this with existing generation counts/revision and the query's selected published counts.

Current-only unsupported/corrupt/unreadable metadata becomes a typed unavailable CONTROL observation without
discarding valid retained results. Cancellation/deadline remain operation failures; corrupt published evidence/
objects still fail. Known CONTROL lag is not a live-filesystem freshness guarantee. The
[protocol summary](../search-provider-protocol/FUNCTIONS.md#query-scope-summary) carries that distinction.

## Raw Exact inventory

PublishedView's ordered inventory cursor reads the complete published source inventory at captured `(p,g)`
in short lookup transactions after W3c, including Pending/Unavailable members with no retained head, Empty and PreparationGap
sources. It validates exact membership pages, statuses, optional retained Source/Prepared bindings, source
metadata bindings, body/name evidence counts and their checked point total; current unpublished rows never replace the pinned inventory. The raw consumer
reads bytes only for a selected member with a real retained Source ObjectRef. A Pending/Unavailable card returns
metadata/status and no body; it is never represented as an empty file. An unknown requested SourceId fails; it
does not widen selection. No source/preparation/publication write, live-file fallback or Qdrant request is
performed by this read-only Exact path.

## Plain CONTROL archive copy

copy_plain_control copies the supported closed CONTROL state under the caller's existing exclusive guard;
describe_plain_control independently verifies its bytes/format description. Archive export checks the copy,
typed reference closure and saved objects before completion publication. Copied pending/cleanup records are
evidence, not authority to mutate the original backend. The copy helpers do not install rows or introduce a new table.

## Served-baseline import

[publication/restore.rs](src/publication/restore.rs) exposes validate_served_corpus and
ControlWriter::install_served_corpus to the marked destination owner. Current validation enforces Source/
publication caps; W3 removes those quotas and validates the complete streamed membership, source/name-field/tagged-evidence graph, optional retained heads and exact input/settings/outcome bindings. An outcome bound to an older retained
Source revision remains valid when its saved input/settings match; a bound revision newer than captured Source
is corruption, even if a different desired head exists in the archive.

Installation preserves Source namespace/IDs/revisions, memberships and optional retained/preparation records,
writes recomputed checked catalogue totals in the existing source_state and advances local wanted once. It copies
no source admission policy, old publication namespace/counters or archived pending authority. Exact retry
compares the complete streamed inventory/totals and preserves source/preparation/wanted plus live destination
publication obligations; it is not a counter reset or physical-CONTROL byte-identity promise. The daemon then
publishes/accepts a fresh destination generation before root-marker removal. Empty served inventory installs
known-empty source/preparation state, not unserved desired rows.

## Guarded engine recovery

Native read-only inspection reports NeedsRepair without repairing. The actual writable-open capability caller
holds a validated current root's exclusive guard and supplies an owned empty temporary file outside that root.
recover_plain_control reads the dirty original into this owned copy, uses maintained redb recovery/integrity
checks and validates application format there before original writes. It rechecks the original, recovers it
through maintained redb, clean-closes and inspects it. It never copies recovered candidate bytes back.

Unsupported/corrupt/missing format metadata is refused without reset; no format row, user table or persistent
savepoint is created/removed to bypass refusal. Original deadline/cancellation reach the engine repair callback.
Cancellation is not a rollback or byte-preservation promise once recovery of a valid original has begun.
Read-only source/preparation/query captures and incomplete-root emptiness/discard rules remain unchanged.

## Existing root-control operations

initialize_plain creates only the existing format metadata. inspect_plain_control reads the marker without enumerating the populated table catalogue. open_plain retains root.lock and verifies the current root before source work. No new root registration, key, credential, or lifecycle service is added.
