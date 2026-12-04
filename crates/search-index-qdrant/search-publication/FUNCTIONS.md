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

Full graph validation checks every source/page/evidence binding in one RO snapshot before publication/recovery
acceptance. Missing/malformed unqueried evidence refuses publication too. Ordinary read-only search instead
pins the committed snapshot and verifies returned-hit evidence and retained objects; it performs no full graph scan. Unknown mutations keep their targets unserved. The full pending header and saved rows may move atomically to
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
A physical profile or selected-state change builds a fresh complete generation. Query k/b alone does not.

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
attempt or reuse its collection name. Bound replacement count/retained disk/cleanup backlog and stop writes on
exhaustion. The external server is not ours to kill merely to claim a fence.

<a id="stage-3a-release-gate"></a>
## Stage 3A role

The complete-generation path is the correctness/reference implementation. It serves the first build of a root,
a schema/profile change and recovery. Coalesce newer desired state without unbounded work. Ordinary edits use
Stage 3B.

<a id="stage-3b-optional-incremental-publication"></a>
## Stage 3B incremental publication

Selected in [W3](../../../docs/implementation/README.md#w3). Persist one fixed complete-source delta per changed,
added or removed source; keep unambiguous unchanged occurrences as the
[planner](../search-projection-planner/FUNCTIONS.md) decides; create new points with InsertOnly and
`valid_from = g+1`; close replaced points once with `valid_to = g+1` by filter, without creating missing points;
verify the effects; then atomically commit the matching complete-source metadata as publication `g+1`. Every
point carries integer-indexed `valid_from` and, once closed, `valid_to`. A view at sequence `g` filters
`valid_from <= g` and (`valid_to` empty or `valid_to > g`), so old views keep their eligibility and evidence.

A crash before the CONTROL commit leaves view `g` intact: its closed points still satisfy `valid_to > g` and the
new points are invisible to it. Recovery completes the same fixed delta or reverses it: clear `valid_to = g+1`
and delete the points with `valid_from = g+1`.

A reader holds a shared lock on `views/<g>.lock` while it uses view `g`; the publisher creates that file before
it commits `g`. A cleanup floor in CONTROL closes the race between a reader choosing `g` and a cleanup: the reader
reads `g`, opens the view file without creating it, takes the shared lock, then reads the floor in a new read
transaction and starts again with the current view if the file is gone or `g` is below the floor. After committing publication `c`, the publisher commits floor `c`, then tries exclusive
locks on all older view files and deletes, in one filtered delete, the points whose `valid_to` is at or below the
oldest view it could not lock (or `c`); it removes the view files it locked. A reader whose floor read preceded
the floor commit locked before the publisher's attempts, so the publisher sees it. The delete also takes closed
points out of BM25 statistics. A schema/profile change builds a fresh generation.

Vectors (W5) are written with `update_vectors`, which leaves the payload and therefore `valid_to` unchanged;
never re-upsert a whole point to add vectors. Do not reinterpret an existing collection
as the incremental profile or use custom per-source shards.

## Commit/install gap and restart

Durable current precedes publication/recovery acceptance. That boundary verifies the exact current
collection/profile and complete evidence, opens the matching snapshot and reports visibility. Ordinary one-shot
search pins that committed snapshot with bounded metadata checks, then validates returned bindings/objects.
Missing/corrupt/conflicting returned bindings refuse a result, not empty success. A valid empty generation was
accepted with explicit schema and complete inventory; a fresh unpublished root is a different state.

A restart resolves pending/cleanup and reconciles current inputs; importing a backup is a separate fresh-destination
operation. Copied pending records must not mutate the original installation's backend.

<a id="view-lifetime-and-whole-generation-cleanup"></a>
## View lifetime and whole-generation cleanup

One strong current Arc and weak retired views suffice. Queries clone current under a short lock; windows inherit
that guard. Last drop wakes cleanup and does no I/O.

RetiredCleanup names one exact whole collection. Delete only when it is not durable current, no pending/future
build can target it, no live view/window uses it and no unresolved targetable attempt remains. All guards matter,
not only the immediate predecessor. Reader drain is not writer quiescence.

The bridge performs terminal collection delete and exact logical-absence observation outside writer/view locks.
Never reuse the name. Unknown/partial/foreign state retains the obligation and bounded backpressure; one absence
observation does not settle an unresolved creator. Logical absence is not physical erasure. Remove obsolete
metadata only after its consumers are gone. Local object GC is separate stopped-root maintenance.

## Removal and verification

Delete old floor/journal/proof machines, caller-supplied readback, daemon publication ledger, possible-writer
platform, point reclaimer, raw pin registry and exclusive fixtures after callers move. Keep only concrete fixed
pending input, current/evidence/cleanup metadata and the small view manager.

After code run minimal locked Rust 1.98 check/Clippy for actual consumers. Focused connected cases cover initial/
empty/gap builds, lost responses, conflict, commit/install crash, restart, dropped notifications, edit/removal,
incomplete inventory, old guards, delayed effects versus cleanup and bounded recovery. Stage 3B adds per-source
close/insert, old and new views side by side, a crash before the CONTROL commit, cleanup below the oldest live
view and a reader that chose the previous view while a publication and its cleanup run. No runtime success is
claimed by this recipe.
