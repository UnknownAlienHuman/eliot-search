# Publication — complete generations and per-source updates

> **Retained policy: this package was removed. The actual publisher is
> [published_corpus.rs](../../../bins/eliot-searchd/src/published_corpus.rs) with [CONTROL
> publication](../../search-control-redb/src/publication.rs). The rules below are canonical; the API is not.**

One serialized publisher owns fixed build input, external effects, matching durable evidence/current state, view
installation and finite cleanup obligations. It owns no reader/parser/query window or second recovery platform.

## Current Q1 consumer

The index [PATH] command and direct publish-prepared operation share [daemon published_corpus.rs](../../../bins/eliot-searchd/src/published_corpus.rs)
with [CONTROL publication.rs](../../search-control-redb/src/publication.rs), called by both operations.
This directory retains the canonical policy; it has no restored Cargo/src crate or legacy admission machine.

The one-shot owner captures all current retained/prepared outcomes and non-reset guards, stores complete
captured source metadata, compact reference pages and evidence, builds through the concrete bridge, verifies exact schema/points/count,
then commits current/predecessor cleanup/pending clear and opens the matching complete RO snapshot.
Source/Prepared objects remain immutable; original source locators are never reopened.

Readiness is independent of user search. A bounded complete Unicode alphanumeric/underscore identifier
containing an alphanumeric character, selected from an actual retained unit, drives a singleton HasId TextQuery
with global IDF and limit one. Exact expected ID/source and finite positive score are mandatory. A corpus is
tokenless only when every actual retained unit independently contains no alphanumeric character under the
canonical Code tokenizer facts; an empty RPC result never establishes this. If text has tokens but no bounded
known candidate, readiness is unproven. A genuine zero-point generation instead verifies complete
inventory/evidence/schema and count zero, with no sentinel.

Full graph validation checks every source/page/evidence binding in one RO snapshot for initial/full-generation
publication, restart/recovery acceptance, and archive/import validation. Missing/malformed unqueried evidence
refuses those acceptance paths too. A healthy Stage 3B source delta does not repeat that corpus scan: it checks
the already-validated committed predecessor and the complete exact changed-source close/insert/card/index
closure before effects, verifies every changed Qdrant ID after terminal acknowledgment, then applies guarded
count/index deltas in the commit CAS. CONTROL's per-source point root and inductive checks are defined in the
[owner recipe](../../search-control-redb/FUNCTIONS.md#restartable-generation-input-capture). Ordinary
read-only search pins the committed snapshot and verifies returned-hit evidence and retained objects; it
performs no full graph scan. Unknown mutations keep their targets unserved. The full pending header and saved rows may move atomically to
an unresolved retired obligation, releasing only the active slot for a fresh never-reused successor. Cleanup
skips that obligation even if an old worker later creates/inserts into its target; readback never settles it. The current synchronous root owner has no concurrent
query windows; cleanup occurs before its view opens, with exact whole-collection ownership/absence checks.
The broader convergence, retained-view and per-source incremental rules below remain obligations for their stages.

Windows debug SOURCE/native acceptance is recorded at 3c33d831 in the existing
[registry](../../../docs/audit/ANALYSIS_REGISTRY.md#evidence-status). Current publication returns generation
state/counts only; --query/--limit and the metadata-hit route are removed. The separate search command returns
verified retained units/citations. Its c843171 qualification and earlier scopes are recorded separately there.

<a id="reconcile-desired-and-published-state"></a>
## Desired state

Compare both the selected current source/preparation snapshot and published inventory; a success-only scan misses
removed or newly failed sources. Use bounded ordered reads. Scoped index admits/refreshes only its PATH;
bare index reloads the union of durable selections. Publication still checks all current source rows: unrelated
legacy unprepared rows return PUBLICATION_SOURCE_NOT_PREPARED, never implicit preparation or omission.
Foreground watch now repeats saved-selection Index after owned-child completion/cleanup and cancellable sleep;
it does not overlap iterations or add a publication queue/lifecycle owner. Repeated identical outcomes are no-ops.
Remaining Stage 3A recovery/convergence/lifetime qualification is not completed by watch.

| Observation | Desired outcome |
|---|---|
| Complete usable preparation, including zero units | Publish exact captured input and its gaps. |
| Selected terminal unsupported/failure | Gap-only outcome; never relabel old evidence as the failed revision. |
| Confirmed filesystem absence in refreshed admitted scopes | Omit current membership from new generations; keep admission/kind and retained/pinned evidence. |
| Ignored but still-present source, or inaccessible/partial observation | Do not infer deletion; do not silently remove its current row. |
| Running/incomplete/unavailable observation | Do not infer removal or empty success; retain prior served data explicitly labelled prior/pending where applicable. |
| Exact desired/published match | No new generation. |

The source owner distinguishes confirmed absence from filtered/incomplete inventory. Desired input and served
published input remain different facts. Changes arriving during a fixed build become later work.

## Fixed pending generation input

[Control](../../search-control-redb/FUNCTIONS.md#restartable-generation-input-capture) owns complete capture and
staging evidence tables. Before backend effects, persist one bounded PendingGenerationBuild referencing exact
source/prepared objects/outcomes, physical profile, never-reused collection name and complete uploadable pages.
Each page contains fixed point IDs, Source/Prepared ObjectRefs, unit/ranges and measured request-byte metadata,
with finite byte/count limits. Actual retrieval text is hydrated from the immutable Prepared artifact with the
saved source/settings binding, never reparsed or persisted as a second corpus. Each upload/readback pass keeps
one verified artifact and decoded view across adjacent pages of that source, and checks exact SDK request bytes.

An in-memory read transaction is not a durable manifest. Interrupted incomplete capture discards the metadata-only
target; complete capture never substitutes newer live rows. Oversize input refuses or produces an explicit selected
gap, not a falsely complete half-source. Retry preserves the same fixed input.

## Stage 2/3A complete-generation operation

```text
fixed input/pages → exact collection and required indexes
→ InsertOnly batches with wait → exact schema/point/payload/count readback + TextQuery readiness canary
→ finish bounded staging evidence/inventory writes
→ short compare/commit: current pointer + predecessor cleanup + clear pending
→ open/verify matching redb snapshot → short PublishedView install → report visible
```

The final pointer transaction does not copy corpus-sized evidence rows; they were built in bounded transactions
while the target was unserved. One operation-scoped ControlWriter retains the existing Database across
source/preparation, staging and upload; only short durable transactions are borrowed. It closes even on failure
before native read-only verification, final current CAS and view opening. A failed borrowed commit is not
accepted from live-handle readback. No write transaction or view mutex spans object/backend I/O. Do not start another
publication before view installation succeeds or recovery refuses serving.

Query addresses the view's physical collection, not an alias. Visible Stage 2/3A collections are immutable.
A physical profile or selected-state change builds a fresh complete generation, except W5's additive compatible
named-vector slot registration on a Multi-vector collection created vectorless and initially empty, described below. Query k/b alone does not.

## Confirmed missing derived generation

Writable Index/publish-prepared reuses matching current state only after the bridge's typed existence check.
A confirmed absent physical collection enters the existing complete build with a fresh never-reused generation,
retained input and normal schema/points/count/canary verification before current commit. Healthy current reuse
allocates no replacement. Connection/RPC failure is an error, not proof of absence or permission to allocate;
foreign collections are not adopted. Retained objects and unresolved cleanup obligations remain preserved.
Publication reads also enforce source catalogue count/byte accounting including locators, independently of the
publication capture-byte allowance. Read-only Search does not repair a missing backend.

<a id="apply-observed-state-is-not-dispatch-completion"></a>
## Uncertain effects

An attempt uses one absolute execution deadline/cancellation. A lost response, timeout, client drop or process
restart is not rollback or remote termination. Exact readback observes state; it does not settle every earlier
possibly dispatched writer. Preserve bounded unresolved progress with the pending build, not a separate ledger.

A completed mutation followed by failed readback retries observation first. Do not serve or clean the uncertain
target while an unresolved attempt could still change it. The concrete supersede_unknown_build operation
preserves the full old header/source/page/evidence and permits a different fresh successor under the existing
guards; it neither settles the old writer nor authorizes cleanup of its target. Identical InsertOnly input does not authorize full
upsert, changing pending pages or treating matching readback as universal completion proof.

<a id="small-conservative-recovery-boundary"></a>
When terminality cannot be established, keep the uncertain target unserved and its obligation visible. A bounded
replacement may use the same fixed input in another never-reused generation; never silently retarget the old
attempt or reuse its collection name. Page replacement/cleanup work and report retained disk/backlog; W3 removes
the legacy retired-generation count ceiling. Actual resource or I/O exhaustion pauses new work without deleting
unresolved obligations or the committed view. The external server is not ours to kill merely to claim a fence.

<a id="stage-3a-release-gate"></a>
## Stage 3A role

The complete-generation path is the correctness/reference implementation. It serves the first build of a root,
an incompatible schema/profile change and recovery. Coalesce newer desired state without unbounded work. Ordinary edits use
Stage 3B.

<a id="stage-3b-optional-incremental-publication"></a>
## Stage 3B incremental publication

Selected in [W3](../../../docs/implementation/README.md#w3). A physical generation names one never-reused
Qdrant collection and its physical schema/profile. `PublicationSeq` advances monotonically within that physical
generation; a view is the pair `(PhysicalGenerationId, PublicationSeq)`. Neither the point-ID ordinal nor the
live point count is a publication sequence. Qdrant Range `gt/gte/lt/lte` bounds are wire doubles, so every
sequence written to a Qdrant payload or filter must be checked as an exact nonnegative safe integer
`0..=9,007,199,254,740,991` before conversion. The first publication in a physical generation uses sequence 0.
When assigning the next sequence would exceed that bound, or an incompatible physical schema/profile change
requires replacement, create a fresh never-reused physical generation and restart its sequence at 0. A changed
embedding profile alone selects a new named slot in view metadata and does not change the physical profile. W5's
compatible additive named-slot registration is the narrow schema exception: it adds a slot without changing or
removing the old view's selected slot, after which a profile-only publication advances the sequence.
This internal collection rollover is not a
user-data quota. View identity and view-lock paths include PhysicalGenerationId, so sequence reset cannot alias
an old pin.

Replace the complete text-unit set when the source text binding or unit payload changes. For an edit, addition,
removal, transition to Empty/Gap, or preparation-binding change, persist the exact old unit IDs to close and the
complete new unit pages to insert. There are no retained text-point occurrences inside a changed text binding.
A card-only name, locator or status change closes/replaces only its SourceCard ID and preserves unchanged text
unit IDs/evidence. A membership change that alters unit payload replaces the text-unit set too. An unchanged
source keeps its text point set and intervals. Each published catalogue member also has a separately typed metadata-only SourceCard point
for name/location discovery and processing status. Cards have no Source/Prepared body ObjectRef and never enter
text evidence. Registration without retained bytes publishes a Pending/Unavailable card, not Empty/Gap; a
failed refresh of a previously retained source changes the card status but leaves the prior served text points
and binding in place. Update a card by exact old card ID plus one new card ID when name, locator, membership or
status changes. Preparation and vector computation may reuse a content-derived result only when its key binds
all output-affecting input bytes, settings, tokenizer/model identity and parameters; the new source revision still
gets new text point IDs and evidence bindings. This removes occurrence matching without discarding valid
derived work.

Before any Qdrant request, CONTROL seals the complete fixed delta: expected current `(PhysicalGenerationId,
PublicationSeq = g)` and source binding; its durably reserved unused `PublicationSeq = h`, where `h > g`; exact ordered `close_ids`; exact `insert_pages` for text points and changed
source cards with IDs, payload, retrieval-text/vector binding or metadata-card binding, and evidence; operation
revision; and bounded page/request-byte facts. Never reassign a reserved sequence after abandoning a delta;
new work reserves the next unused `h`, which can be greater than `g+1`, while retry of that same pending
operation keeps its original `h`. Stream old IDs from
the saved current evidence and new descriptors from the verified Prepared object into durable pages. Do not
materialize a whole source/corpus delta in RAM, turn a large delta into a gap, or trigger a size-based whole-
generation rebuild. An incompatible physical schema/profile change still requires a new physical generation;
compatible additive named-slot registration is the named-slot/view-metadata transition described below.

Close only the sealed old IDs, setting `valid_to = h` by ID; insert only the sealed new points with
`valid_from = h` using InsertOnly. Before any `u64`→Qdrant-wire conversion, validate reserved `h` is within the
exact safe-integer range; if no unused safe value remains above current `g`, roll over to a fresh physical
generation instead of wrapping or rounding. Readback validates exact integral values in the same range. Never
close by `source_id`: new births carry that same source ID and must remain open. Wait for each request to be
terminal, verify exact payload/IDs/counts, then atomically compare the source wanted guard and current pair and
commit the new complete source metadata and `PublicationSeq = h`.
Healthy acceptance uses the already-accepted guarded predecessor and the changed source's sealed current-point
root, exact close/insert/card pages, bindings and checked count/index deltas, as the
[CONTROL owner](../../search-control-redb/FUNCTIONS.md#restartable-generation-input-capture) specifies. Verify
all affected IDs and payloads, then atomically replace the source's current-point root. Unchanged source roots
and evidence remain valid by that predecessor proof; do not rescan the whole catalogue for each healthy edit.
Initial/full-generation builds, import and recovery retain complete graph validation.
Every query applies the view interval `valid_from <= g` and (`valid_to` absent or `valid_to > g`) to candidate
points. Unit-text queries must also filter the payload `kind=unit` in both the candidate filter and `idf.corpus`;
SourceCard name discovery uses payload `kind=source_card` in both. Apply the same interval and base source-selection
predicate to `idf.corpus`; otherwise cards or ineligible old/new points change text-unit BM25 statistics. A
pinned view fixes evidence eligibility, not numerical scores or a promise that
a fresh query ranks identically: Qdrant may retain stale full-text statistics through update/delete/segment
optimization. Continue therefore uses the window's saved result order; no recipe promises immutable backend
ranking.

### Fixed-delta recovery and uncertain Qdrant effects

The pending delta is the only recovery record; each mutation has an ordered durable dispatch state/revision and
exact target IDs. An effect is complete only after a terminal Qdrant response is durably recorded and its exact
readback is verified. Before any possibly dispatched effect, restart may continue the same sealed delta. Once
all effects are terminal, restart rolls that exact operation forward to the compare-and-commit step; it never
reverses births or clears closures as a rollback path.

A dispatched request with lost response, owner/process exit, cancellation, or uncertain dispatch remains
unresolved. Matching readback does not prove the earlier writer stopped. Never retry, reverse, commit a later
sequence, or clean the same physical collection while such a writer could still mutate it. For an in-place
source delta, preserve the last committed `(PhysicalGenerationId, PublicationSeq = g)` as the current readable view:
the unresolved close writes `valid_to = h` with `h > g`, which leaves the old `g` eligibility intact, and uncertain births
at `h` remain invisible to it. Fence that physical generation against further mutation and cleanup, not reads
of the committed view. If progress is needed, build the latest fixed desired corpus in a fresh never-reused
`PhysicalGenerationId`; preserve the old collection and its unresolved-writer obligation until terminality is
established. A late old effect can then touch only its quarantined collection. Source/wanted guard changes after
effect dispatch likewise prevent committing a stale delta; rebuild the current desired inventory in a fresh
physical generation after the dispatched effect is terminal or isolated. Keep the existing bounded
recovery/backpressure policy and never kill the externally owned Qdrant process merely to claim a fence.

### View pin and conservative cleanup order

A committed view uses a persistent lock file
`views/<PhysicalGenerationId>/<PublicationSeq>.lock`, created and file/directory-flushed before the CONTROL
current-pointer commit. Readers never create view files. To pin `(p,g)`, a reader takes a short
CONTROL read snapshot and reads the exact current physical generation and `g`; it opens the existing view file,
takes a shared OS lock, then opens a fresh CONTROL read transaction to reread the cleanup floor. It may serve only
if the lock succeeded, the fresh snapshot still names physical generation `p`, and `g >= floor[p]`; otherwise it
drops the lock and first snapshot and retries the current view. The original read transaction—not a second read
of “current”—backs the pinned evidence snapshot. The shared lock and snapshot remain with the request/window for
as long as either may need old evidence or unseen candidate lookup. A sequence reset is permitted only when
current has switched to a different never-reused physical generation; an old-generation pin that began before
the switch but rechecks after it retries, while already-pinned windows remain valid.

After commit of current `(p,c)`, first commit monotone `floor[p]=c`; only then enumerate older view files for
`p` and attempt nonblocking exclusive locks. Never unlink a file that is locked shared, and never recreate/reuse
an older pair. A reader that checked the old floor necessarily acquired its shared lock before cleanup's
exclusive-lock pass; a reader that races after the floor commit rejects `g<c` and retries. A crash between
current commit and floor commit only delays cleanup; recovery advances the floor before deleting. With the
locked view sequences, let
`oldest` be the smallest still-live sequence, or `c` when none remain. Delete only points with `valid_to <=
oldest`. On a physical-generation switch, the old collection is retired as a whole after its existing pins drain;
the new generation starts with its own floor 0 and sequence 0. This conservative floor is correct but may retain
versions hidden from both the oldest and current
views; that is storage amplification, not a snapshot-correctness failure. Do not claim exact live-set pruning.
Cleanup failure retains points and retries later. A long-lived window intentionally retains its CONTROL read
snapshot, view lock, Qdrant rows needed by that sequence, and source objects it can still expand. It has no
hidden TTL ceiling; closing the window releases those pins. Report/observe the resulting retained-page/object
cost rather than claiming bounded disk use under arbitrarily long windows.

The view interval filter must also scope Qdrant `idf.corpus` along with the base source selection. Even then,
BM25 numerical score/order is not immutable across segment updates/optimization; the view contract is exact
eligibility and saved continuation order, not a fresh-query score snapshot.

Vectors (W5) are written with `update_vectors`, which leaves the payload and therefore `valid_to` unchanged;
never re-upsert a whole point to add vectors. Register the initial compatible named vector slot, and each later
compatible slot, additively on the physical generation's Multi-vector collection with Qdrant `CreateVectorName`;
the initial slot extends an empty vector-configuration map even when the lexical collection already has points. For
a later profile, persist the exact slot/profile and pending publication operation before the request; require a
terminal response, exact named-slot schema readback and a slot-readiness probe before switching published-view
metadata. If that operation's effect is uncertain, keep the old `(PhysicalGenerationId, g)` profile selected
and readable; do not publish the new slot/profile until its operation is resolved. The initial semantic-profile
view likewise waits for slot readiness; existing lexical views remain served. A selected embedding profile/compatible named-vector slot is
publication metadata: reserve unused `h > g` and commit `(PhysicalGenerationId, h)` even when no text points
change. The new view binds one profile and slot; old views continue selecting their saved profile/slot. Additive
slot registration leaves prior slots intact. Keep old model artifacts/slot data while current, pending work, or
any live view-lock row references them. The existing paired view lock/snapshot is the profile lifetime guard;
do not add a separate model-pin service. Retire old slot data only after those references drain. Adding vectors
inside the selected profile can change hybrid coverage/order without changing point validity or PublicationSeq;
the view does not freeze ranking, and lexical discovery remains available during coverage growth. An
incompatible vector schema or any other physical profile change still requires a fresh physical generation.

## Commit/install gap and restart

Durable current precedes publication/recovery acceptance. That boundary verifies the exact current
collection/profile and the applicable evidence proof: full graph for complete builds/recovery, or the guarded
predecessor plus exact changed-source closure for a healthy delta. It opens the matching snapshot and reports visibility. Ordinary one-shot
search pins that committed snapshot with bounded metadata checks, then validates returned bindings/objects.
Missing/corrupt/conflicting returned bindings refuse a result, not empty success. A valid empty generation was
accepted with explicit schema and complete inventory; a fresh unpublished root is a different state.

A restart resolves pending/cleanup and reconciles current inputs; importing a backup is a separate fresh-destination
operation. Copied pending records must not mutate the original installation's backend.

<a id="view-lifetime-and-whole-generation-cleanup"></a>
## View lifetime and whole-generation cleanup

One strong current Arc and weak retired views suffice for process-local ownership. Queries clone current under a
short manager lock; windows inherit that guard and the cross-process shared
`views/<PhysicalGenerationId>/<PublicationSeq>.lock` plus the matching CONTROL read snapshot. Last drop wakes
cleanup and does no I/O. Long windows may pin old redb pages and object references as described above; there is
no fixed TTL.

RetiredCleanup names one exact whole collection. Delete only when it is not durable current, no pending/future
build can target it, no live view/window uses it and no unresolved targetable attempt remains. All guards matter,
not only the immediate predecessor. Reader drain is not writer quiescence.

The bridge performs terminal collection delete and exact logical-absence observation outside writer/view locks.
Never reuse the name. Unknown/partial/foreign state retains the obligation and bounded backpressure; one absence
observation does not settle an unresolved creator. Logical absence is not physical erasure. Remove obsolete
metadata only after its consumers are gone. Local object GC is separate stopped-root maintenance.

## Removal and verification

Delete duplicate legacy floor/journal/proof machines, caller-supplied readback, daemon publication ledger,
possible-writer platform, raw pin registry and exclusive fixtures after callers move. Keep the concrete
monotone cleanup floor, fixed pending source delta/dispatch state, current/versioned evidence, bounded cleanup
metadata and the small view manager; point deletion stays inside the actual publisher and has no separate
reclaimer journal.

After code run minimal locked Rust 1.98 check/Clippy for actual consumers. Focused connected cases cover initial/
empty/gap builds, lost responses, conflict, commit/install crash, restart, dropped notifications, edit/removal,
incomplete inventory, old guards, delayed effects versus cleanup and bounded recovery. Stage 3B adds per-source
close/insert, old and new views side by side, a crash before the CONTROL commit, cleanup below the oldest live
view and a reader that chose the previous view while a publication and its cleanup run. No runtime success is
claimed by this recipe.
