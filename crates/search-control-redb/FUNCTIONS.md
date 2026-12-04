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

## Source operation

The ordinary current catalogue stays in this same database. W3/W4 separates durable source identity and
membership from retained content:

- source_state stores the source-row schema version, persisted SourceNamespaceId and non-reset wanted_corpus_revision, plus durable admitted-selection records. Registration creates SourceNamespaceId before body acquisition; import preserves the served portable identity.
- current_source_rows stores catalogue members keyed by independently generated, never-reused SourceId. Each row contains identity, current locator facts and processing status; its retained Source/ObjectRef head and successful preparation outcome are optional.
- current_source_locators maps exact OS-native locator bytes to SourceId.
- source_memberships stores normalized `(CollectionId, SourceId)` edges and per-membership root-relative path/class, so a collection can contain many sources and one source can belong to many collections.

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

`capture_current_sources` is the current full-inventory API. W3 moves Index/reconciliation to an ordered,
read-only source cursor with bounded pages plus a disk-backed stable observation for large selections; it must
not wrap a whole `Vec<CurrentSourceRecord>` in transport pages. `remove_current_sources` compares the exact
scope/namespace/locator observations and removes only confirmed collection-membership edges. A source member
remains while any collection membership/explicit retain membership exists; remove the source identity/head only after its last
membership is confirmed absent. Removal is bounded and advances the wanted guard once. It does not delete
immutable objects or already-saved publication evidence. Excluded-but-present and inaccessible observations do
not authorize removal.

## Catalogue capacity and bounded reconciliation

Source schema v2 stores exact current_source_totals in source_state; legacy v1 remains readable only through
its supported bounded paths. W3 evolves these checked totals to cover catalogue rows, locator bindings, many-to-
many membership edges and optional retained/preparation heads. The current 4096-source / 16 MiB catalogue
bounds are removed in W3. Accounting includes encoded metadata rows AND locator/membership bytes, not Source
object content size. Source mutations
compare guards and projected totals in the same transaction; inserts/replacements cannot commit an unreadable
catalogue. Current readers and publication paths enforce the same accounting even when publication's own
capture-byte charge is below its separate cap. Publication `source_count` is the number of deduplicated
catalogue SourceIds, including Pending/Unavailable members and Empty/Gap retained outcomes; it is not a Qdrant
point count. Keep source-card, text-unit and total-point counts distinct. Mismatched v2 totals are corruption,
not silently rebuilt counters.

Index completes a stable ordered observation and preflight before row mutations. Its projected union includes
outside-scope rows and only confirmed in-scope missing removals. W3 removes the current source-count,
catalogue-byte and publication-capture-byte ceilings; it replaces them with bounded redb/object pages and
disk-backed spill for inventory merges. `current_source_totals` remain exact checked accounting, not a threshold.
Legacy v1 rows are streamed through a migration cursor and compared with the exact new totals; an unreadable
row is an error, never an excuse to drop an unread subset. No reset or query-time repair is allowed.
Uncertain/unreadable observation authorizes no removal. The Unix OsString import correction is source-only
evidence; it is not a Unix build/native qualification.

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

W3/W4/W5 extend the publication owner with these selected ordinary-table responsibilities in the same
control.redb; this list is the target schema, not a claim that every row/table below exists in current code:

| Table | Selected responsibility |
|---|---|
| publication_state | Persisted random publication namespace, non-reset PhysicalGenerationId allocator, current pair and one pending publication. |
| physical_generations | Exact collection/base-profile identity, current and reserved generation-local safe PublicationSeq, cleanup floor, next point-ID ordinal, checked source/card/text/total point counts, publication role and unresolved-writer fence. |
| generation_sources | Versioned published catalogue members and processing state; retained Source/Prepared heads are optional. Each row points to a sealed ordered current-point page root for its source and records source/card/text counts; genuine Empty/Gap outcomes remain explicit. |
| generation_pages | Stage 2/3A fixed point/ObjectRef/unit/range descriptors. |
| generation_delta_pages | Stage 3B bounded exact close-ID, unit/card insert, replacement current-point-index pages and checked count deltas, sealed before effects. Pages referenced by committed source roots remain reachable until that source/version retires. |
| generation_evidence | Text-point ID to exact source/input/Prepared/unit/byte-line evidence and publication validity interval; text evidence always has real ObjectRefs. |
| generation_source_cards | Metadata-only source-card point ID to SourceId, locator/name, many-to-many CollectionId memberships, processing status and validity interval; no fake Source/Prepared ObjectRef. |
| published_view_profiles | One compatible embedding profile/named-vector slot and required model-artifact refs per `(PhysicalGenerationId, PublicationSeq)`. |
| retired_generations | Exact predecessor/abandoned target, ownership flag and any full unresolved pending-build header; cleanup obligation remains. |

ControlWriter's W3 capture streams the catalogue in deterministic bounded pages from one consistent source snapshot; it does not build a full `Vec<CapturedSource>`. Every member participates in catalogue/card state. A member with no retained head gets a metadata-only source card with Pending/Unavailable status but no text points or synthetic ref. Each retained head needs a matching successful preparation or a genuine terminal Gap outcome. If refresh fails for a source with prior retained content, keep that served text binding and attach the latest observation status to its card; only successful new retention/preparation replaces text evidence. Source registration/membership, retained-head, settings and outcome changes advance `wanted_corpus_revision` in their existing transactions; idempotent no-ops do not. An old missing counter is baseline zero without capture writes. Publication's own staging writes do not advance this guard.

The current Stage 2/3A `start_build` compares captured namespace/wanted revision, current value/revision, pending absence and its non-reset generation sequence; it reserves one never-reused complete-generation target. W3 splits that identity: a complete build reserves a fresh never-reused PhysicalGenerationId and starts at PublicationSeq 0, while a source delta advances the checked sequence within that physical generation. Captured metadata and reference pages/evidence are staged in bounded transactions before remote mutations; complete_capture seals all inputs. New ELSUPG02 pages encode 20 header bytes plus 176 bytes per point. Legacy ELSUPG01 pages remain read-only compatible: redundant text is framing-checked and discarded, never used as upload truth or rewritten during a read. Per-dispatch operation_revision rejects late callbacks for a newer attempt. Unknown pending effects remain unserved; an existing committed `(PhysicalGenerationId, PublicationSeq)` stays readable while its unresolved-writer fence blocks later mutation and cleanup. supersede_unknown_build atomically checks exact pending/current/source guards, stores its full unresolved build header in retired_generations, preserves all source/page/evidence rows and physical-generation identity, then releases only the active pending slot for a never-reused successor. This is not settlement: cleanup refuses unresolved retired builds, including late old Create/Insert effects.

commit_generation compares the full expected pending record, current predecessor/revision and wanted guard; it switches current, records predecessor cleanup and clears pending in one short transaction. It does not copy generation rows. Object/backend I/O occurs outside write transactions. ControlWriter is closed before this final CAS; uncertain pointer commit is observed natively read-only after its database closes.

`validate_generation` runs the complete graph validator in one native RO snapshot for initial/full-generation
publication, restart/recovery acceptance, and archive/import validation. It streams every catalogue membership,
optional retained/preparation head, source page-root and its point IDs, source-card row, text-evidence row and
generation page; checks separate catalogue/card/unit/total-point counts, exact IDs/ObjectRefs, source/Prepared
bindings, ordinal high-water and complete byte coverage; and rejects missing/orphan/malformed mappings. This
full pass is not part of every healthy source edit or ordinary `open_published`.

For a healthy source delta, the predecessor must already be an accepted committed view: initially by full
generation validation, or inductively by each prior source-delta commit's local checks. A source row's sealed
ordered current-point page root enumerates only that source's currently open unit and card IDs; it is not a
catalogue scan or a whole-source ID vector in memory. Before Qdrant effects, validate the exact sealed close-ID,
insert, card and replacement index pages; stream the changed source's predecessor root and verify every listed
ID has exactly one open matching text-evidence or SourceCard row and the expected source/input binding. Verify
new IDs are unique, disjoint from the old closure, match the fixed new source/card evidence, and have complete
page/range coverage. Compare source row, membership, wanted-corpus and current-pair guards. Derive checked
source/card/text/total point-count deltas from the verified old counts and complete new pages. After terminal
Qdrant effects, read back every exact close/insert/card ID and its required payload/validity. The short CONTROL
commit CAS replaces that source's page-root and counts and applies checked aggregate count deltas with the new
PublicationSeq. This inductive predecessor plus exact changed-source closure preserves integrity without
scanning unrelated sources/evidence on every edit.

`open_published`/`pin_published` on the healthy read path performs bounded header/pair/profile checks and opens
the committed RO snapshot; it does not invoke the full graph validator. Startup recovery must run full validation
before exposing/reconciling recovered publication state. W3's point resolver returns a tagged
`TextEvidence | SourceCard` binding from the pinned snapshot. TextEvidence requires an exact saved Source/Prepared
binding, unit/range facts and retained-object verification. A SourceCard is metadata-only and resolves by
SourceId, locator/name, CollectionId memberships and Pending/Unavailable/Ready status; it has no text or
Source/Prepared ObjectRef and is never passed to Expand/raw-text reads. It never looks up latest preparation. An
unrelated unreturned source body is not read; this does not certify the whole catalogue afresh.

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
pages. When the source's text binding or unit payload changes, close the complete old unit set from that
source-row current-point root and insert the complete replacement set; do not retain unit occurrences within
that changed text binding. A card-only metadata change closes/replaces only the exact old SourceCard ID and
leaves unchanged unit IDs/evidence intact. Membership changes that alter unit membership payload also replace
the unit set. Additions/removals and Empty/Gap transitions seal the corresponding complete card/unit changes.
Every delta carries exact close IDs, insert pages, old/new source-point roots and checked source/card/text/total-
point count deltas. First count a new unit projection with a bounded descriptor pass. A short allocation
transaction advances the physical generation's durable `next_point_ordinal` high-water and reserves that
checked range. Stream exact IDs, close IDs, and insert descriptors into fixed pages in short transactions, then
seal the complete graph. Never decrement/reuse reserved ordinals when capture is incomplete, superseded, or
fails. A change before effects can replace pending pages; a source/wanted guard mismatch after effects cannot
commit stale input.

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
Query point resolution checks the full persisted ID and its exact evidence/source binding in the pinned RO
snapshot; it does not require a contiguous ordinal or compare the ordinal with current live count. Complete
build/recovery acceptance validates the full graph; healthy deltas use the predecessor and changed-source proof
above. An ordinary query only reads bounded headers and returned-point evidence.

The view pin is `(PhysicalGenerationId, PublicationSeq)`. A reader locks the pre-created pair path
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

A vector-profile change reserves and commits an unused PublicationSeq `h > g` even when no source/card/text points change.
The new published-view profile row selects one compatible model/profile and named slot. Existing windows read
their profile from the pinned snapshot; new queries use only the selected slot, never mix vectors from
incompatible models. Old slots and model artifacts remain while current, pending work or a live paired view
still references them. Cleanup uses the same per-view metadata and lock rows, not a second profile-pin service.
Vector backfill within one selected profile may change coverage/ranking before/after completion, without
changing point validity. It is not an immutable-ranking promise.

A query applies the sequence validity interval and exact Qdrant payload `kind` to both candidate points and `idf.corpus`:
unit-text ranking uses only `kind=unit`, while name discovery uses only `kind=source_card`, each with
the same base source-selection clauses. Qdrant may retain stale text-statistics through segment updates/
optimization, so the pinned view does not promise immutable numerical scores or fresh-query ranking. The window retains its read transaction as
long as unseen candidate lookup still needs the pinned catalogue/evidence. It need not keep it solely for
already-captured results once every retained result has independent verified refs/bindings. Open never clones
the full catalogue; long-lived snapshots may pin redb pages until window close, which is an explicit storage
cost rather than a hidden TTL cap.

## Query summary observation

PublishedView::current_wanted_revision reads the current source schema/wanted guard in the SAME native RO
transaction as the pinned generation. It is O(1) metadata observation, not a SourceRow, filesystem or current
inventory audit. A value below the published wanted revision is corruption. No writes, new table or repair occur.
The daemon combines this with existing generation counts/revision and the query's selected published counts.

Current-only unsupported/corrupt/unreadable metadata becomes a typed unavailable CONTROL observation without
discarding valid retained results. Cancellation/deadline remain operation failures; corrupt published evidence/
objects still fail. Known CONTROL lag is not a live-filesystem freshness guarantee. The
[protocol summary](../search-provider-protocol/FUNCTIONS.md#query-scope-summary) carries that distinction.

## Raw Exact inventory

PublishedView's ordered inventory cursor reads the complete committed catalogue-card state from the same pinned
native RO transaction, including Pending/Unavailable members with no retained head, Empty and PreparationGap
sources. It validates memberships, statuses, optional retained Source/Prepared bindings, card IDs, text-evidence
counts and total point counts; current unpublished rows never replace the pinned inventory. The raw consumer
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
publication caps; W3 removes those quotas and validates the complete streamed membership/card/text-evidence
graph, optional retained heads and exact input/settings/outcome bindings. An outcome bound to an older retained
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
