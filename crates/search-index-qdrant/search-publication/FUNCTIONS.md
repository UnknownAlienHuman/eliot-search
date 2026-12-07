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

Full graph validation checks every source/page/evidence binding in one RO snapshot during each active
initial/full-generation publication, restart/recovery acceptance, or archive/import validation pass. Drop that
transaction when the pass ends; it is not an idle query/window pin. Missing/malformed unqueried evidence refuses
those acceptance paths too. A healthy Stage 3B source delta does not repeat that corpus scan: it checks
the already-validated committed predecessor and the complete exact changed-source body/name close/insert/index
closure before effects, verifies every changed Qdrant ID after terminal acknowledgment, then applies guarded
count deltas and swaps the source root in the commit CAS. Versioned path/component and selector index rows are
staged and validated at `h` in bounded transactions; the current-sequence switch makes them visible. CONTROL's
per-source point root and inductive checks are defined in the
[owner recipe](../../search-control-redb/FUNCTIONS.md#restartable-generation-input-capture). The current query
path, retained by W3a, pins its committed read snapshot and verifies returned-hit evidence and retained objects; it performs
no full graph scan. Keep that behavior until the complete W3c published-row read audit and cutover. After W3c,
ordinary queries use the captured `(p,g)` header and short CONTROL transactions per lookup page, with each read
closed before RPC, retained-object I/O, output or waiting. Unknown mutations keep their targets unserved. A full
pending header may move atomically to an unresolved retired obligation, releasing only the active slot for a
fresh never-reused successor. Once irrevocably non-resumable and no current, pending, pinned-view or evidence edge reaches the
staged pages or objects, the local obligation may be compacted to its target/ownership, operation revision,
dispatched effect kinds and fence. It never releases served predecessor evidence or the unique remote target.
Cleanup skips that obligation even if an old worker later creates/inserts into its target; readback never settles it. The current synchronous root owner has no concurrent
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
target; complete capture never substitutes newer live rows. Until W3b removes the size ceilings, oversize input produces an explicit gap, never a falsely complete half-source;
after W3b no size or count refuses or gaps a source. Retry preserves the same fixed input.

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
restart is not rollback or remote termination. Qdrant 1.20's point-update API accepts `wait=true` and reports a
terminal `Completed` status when that response arrives; the bridge receives `operation_id` but has no status-by-ID
recovery call for it. The [v1.20 upsert endpoint](https://api.qdrant.tech/api-reference/points/upsert-points)
defines `wait` as waiting for changes to happen. The bridge accepts `Completed` as terminal success, treats
`ClockRejected` as definite refusal, and leaves `WaitTimeout` or other statuses/errors after possible dispatch as unknown
([schema::completed](../search-qdrant-bridge/src/schema.rs),
[backend::run](../search-qdrant-bridge/src/backend.rs)). A lost `Completed` response therefore leaves no
local proof that the request finished. Exact readback observes state; it does not settle every earlier possibly
dispatched writer.

Do not serve, retry, reverse or clean an uncertain target while an earlier request could still mutate it. The
concrete `supersede_unknown_build` transition durably fences the unique target and permits a fresh never-reused
successor under the existing guards; it neither settles the old writer nor authorizes target cleanup. Identical
InsertOnly input does not authorize full upsert, editing pending pages or treating matching readback as completion
proof. An in-place delta keeps committed `(p,g)` readable because its uncertain closes use `valid_to=h>g` and its
uncertain births use `valid_from=h`; it fences `p` against further mutation and deletion. If progress is needed,
publish desired state in a fresh physical generation.

Retain the complete local pending pages while restart can still resume an undispatched effect or roll a set of
known-terminal effects forward. Once an attempt is irrevocably marked unresolved/non-resumable, release only its
uncommitted staging pages and object refs after no current, pending, pinned-view or evidence edge can reach them.
Keep a compact durable obligation with the never-reused physical target, remote ownership, operation revision,
exact possibly dispatched effect kinds/target facts and the no-mutation/no-cleanup fence. A live redb snapshot
pins the pages it observed until it closes, so W3a views and active full-validation passes can delay physical
page reclamation. After the W3c read cutover, an idle window holds no read transaction; its view lock still
preserves the exact published rows and referenced objects. Never compact the committed predecessor's
source/evidence/object refs while a current or old view needs them.

<a id="small-conservative-recovery-boundary"></a>
When terminality cannot be established, keep the uncertain target unserved (except for the last committed `g`
when the target collection is also current) and its obligation visible. A replacement can use the same logical
input in another never-reused generation; never silently retarget an attempt or reuse its collection name. There
is no artificial user corpus, count, result or lifetime ceiling. Actual resource or I/O exhaustion pauses new work
without deleting unresolved obligations or the committed view. The selected managed-server boundary below can
settle old attempts without an installation-lifetime leak. An external endpoint with no equivalent proven
fence remains conservative; do not claim bounded remote storage or stop an externally owned server.

<a id="managed-server-dispatch-fence"></a>
### Managed-server dispatch fence

W2's owned standalone server has one concrete recovery boundary, reusing stopped-root maintenance and the
existing pending/retirement record. It is not a new lease, epoch service or mutation journal.
It applies only to targets whose CONTROL row has `hosted_by` = a managed `server_id`
([fields](../../search-control-redb/FUNCTIONS.md#managed-server-stop-fields)). A target on an explicit
`--qdrant-url` server (`hosted_by` all zero) has no such fence; the conservative no-mutation rule stays. W3c does
not need this fence unless the managed server is used: with an external server W3c still works, and an
uncertain delta there is resolved only by the fresh-physical-successor route.

1. Acquire exclusive root ownership; drain all active root operations and their RPC tasks/channels, stop the
   idle worker by its existing owner protocol, and exclude new launches. Dropping a caller while a detached
   RPC task survives is insufficient. Drain request owners **before** stopping the current verified server:
   a client may have reconnected since its original dispatch, so a previously recorded PID/incarnation alone
   cannot identify every possible executor.
2. Stop only the currently verified W2-owned process, with exact OS creation identity and server/storage
   binding, and observe actual process death. The server must be standalone (`cluster.enabled=false`), with
   no other direct writer or external replay path. An unavailable port/readiness probe is not proof. W2 already
   excludes overlapping owners of the same storage.
3. While exclusive ownership still excludes dispatch, page exact pending/retired obligations for that same
   server/storage and record the controlled stop outcome (`stop_mark`) using each target/operation-revision CAS, for rows whose
   `hosted_by` equals the stopped server. No new
   global barrier counter is needed. Crash before a mark leaves that obligation conservative. The mark proves
   old request actors are gone; it does **not** prove application, rollback, successful deletion or readback.
   `stop-backend` may now return stopped; it must not restart the server just to finish recovery.
4. On the next verified start, load the same owned storage with the selected, read-back collection profile
   `optimizer_config.prevent_unoptimized=false`. Pinned Qdrant 1.20 then finishes synchronous WAL replay before
   serving requests. Failed/incomplete recovery does not clear the obligation. Only after that recovery and
   exact target/profile/effect readback may the publisher accept an already-complete fixed pending result if
   every original guard still validates. An incomplete or stale result keeps committed `g` readable and uses a
   fresh physical successor; do not add an in-place partial rollback/replay path. An abandoned target may retire
   once all current/pending/pinned references have gone. Stopping does not authorize a stale delta or a partly
   applied generation becoming visible.

The startup/WAL and deletion evidence is in the [donor register](../../../docs/audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#continuation-scope-and-counterexample-review-2026-12-04).
When the predicates cannot be proved, retain the fence and use a fresh physical successor for progress. Normal
collection retirement still uses Qdrant's API. Its absence is logical removal; Qdrant purges `.deleted` storage
asynchronously, so neither a terminal delete nor this process boundary proves immediate physical erasure.
Never delete backend directories behind a running server.

<a id="stage-3a-release-gate"></a>
## Stage 3A role

The complete-generation path is the correctness/reference implementation. It writes the same point projection and
payload schema as the source-local publisher (one [shared table](../search-qdrant-bridge/FUNCTIONS.md#physical-profile-identity)):
W3c adds validity intervals and source-local close/insert on top of it, and W4/W5/W9/W10 add kinds and fields that
either publisher can write. W3c owns source-local publication of the existing point kinds and validity; W4 owns name
points, source cards and scope sets, so W4 does not wait for W3c. It serves the first build of a root,
an incompatible schema/profile change and recovery. Coalesce newer desired state without unbounded work. Ordinary edits use
Stage 3B.

<a id="stage-3b-optional-incremental-publication"></a>
## Stage 3B incremental publication

Selected in [W3](../../../docs/implementation/README.md#w3). Table keys/values, the pending delta record, the
route decision, the step order and restart handling are fixed in the
[CONTROL delta lifecycle](../../search-control-redb/FUNCTIONS.md#w3c-table-layouts-and-delta-lifecycle); this
section states the rules they implement. A physical generation names one never-reused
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

Every physical Qdrant point is a bounded `body` or `name` point (W10 adds `relation`, one per resolved reference, with the target name in the name lane; the shared [point projection](../search-qdrant-bridge/FUNCTIONS.md#physical-profile-identity) lists every kind and field). The versioned `generation_sources` row is the
published source/document row and the source of the `SourceCard` output projection; there is no
`generation_source_cards` table, card identity or `logical_card_count`. A source row exists even without a
retained body and binds status, exact locator, membership/page roots and metadata references. `source_count` is
the document count, including bodyless members. Keep `name_unit_count`, `body_unit_count` and (W10) `relation_count`; derive the checked remote point total as their
sum rather than storing another total.

Catalogue-owned basename and other discovery fields live in immutable paged catalogue metadata revisions and
split into fixed-work UTF-8 lexical `name` ranges, independent of E5 token windows. Extracted titles/authors
and structure names point to the exact Prepared metadata or structure record and range; do not copy Prepared
name strings into CONTROL. Stream every field range, split only at UTF-8 boundaries, cover the full tail, and
impose no unit-count ceiling. The shared `generation_evidence` table has one row keyed by the shared point ID,
with `SourceNamespaceId`, `SourceId` and publication validity stored once, followed by a tagged `Body` or `Name`
location; there is no second name-evidence table. Body evidence binds exact Source/Prepared refs, unit, and
byte/line range. Name evidence binds either the catalogue metadata revision/page/field/range or the exact
Prepared record/range, and never fabricates a body quote, body line or body Source/Prepared ref. The published
source row keeps one ordered current-point root for both point kinds.

With W4's `scope1`, every body/name point carries scalar `source_key`, `scope_set_id` and `source_locator_key` fields; a W3c `text1+validity1` point carries `source_key` (plus `kind`, validity and today's `source_class`) and not the two W4 fields. The exact fields per profile are in the [bridge](../search-qdrant-bridge/FUNCTIONS.md#physical-profile-identity). `source_key`
is the exact stable source identity used for point grouping and paged exact-source selectors. ScopeSetId interns the exact
immutable sorted `(CollectionId, source_class)` pair set for the published source version; CONTROL streams the
hash candidate and exact-compares members before reuse, never rebinding an assigned ID. Exact membership-relative
paths stay in paged CONTROL catalogue rows. `source_locator_key` is a lossless component-delimited encoding of
the exact native source locator. Create and verify Qdrant Keyword indexes for exact `source_key`/`scope_set_id`
selection and a Keyword index with `prefix=true` for `source_locator_key` before
publishing points. The query/scope owner may compile a filesystem collection-root plus relative-prefix request
directly to a locator-key prefix only when persisted registration proves `root + relative_path == source locator`
for every source binding in that pinned collection version; the component delimiter preserves path boundaries.
Mixed or arbitrary logical views and unproved paths use paged exact `source_key` selectors. The query/scope
owner owns prefix proof, exact-key fallback, selector paging and continuation; the bridge owns filter and index
encoding.

For each source, replace the complete body-unit set when its body binding or unit payload changes; do not retain
occurrences inside a changed binding. Any indexed catalogue-metadata or Prepared-record/range binding change
updates the published source row's name-input revision and closes/replaces that source's complete `name`
projection; do not match name occurrences within it. The status revision is separate: a status-only source-row
change with unchanged name-input revision updates no name points. A body change that invalidates any
source-mapped heading binding refreshes the complete name projection too. A membership change that alters
ScopeSetId replaces the affected body and name-unit sets, because the selector payload changes. Additions/removals
and Empty/Gap transitions seal the source row and corresponding body/name changes. A failed refresh of a
previously retained source updates source status but leaves the prior served body binding intact. Preparation and
vector computation may reuse content-derived work only
when its key binds every output-affecting input, settings, tokenizer/model identity and parameter; new source
revisions still get new body point IDs and evidence bindings.

Before any Qdrant request, CONTROL seals the complete fixed delta: expected current `(PhysicalGenerationId,
PublicationSeq = g)` and source binding; its durably reserved unused `PublicationSeq = h`, where `h > g`; the
close IDs as the old source rows' ordinal ranges (every `p ‖ ordinal` in them; no close-ID pages); exact bounded `insert_pages` for `body`/`name`/`relation` points with IDs, payload, ScopeSetId,
source locator key, tagged body or name evidence, and optional vector-input binding; the expected published source
binding, its status/name-input revisions and catalogue metadata-page root; operation
revision; and bounded page/request-byte facts. Never reassign a reserved sequence after abandoning a delta;
new work reserves the next unused `h`, which can be greater than `g+1`, while retry of that same pending
operation keeps its original `h`. Stream
new descriptors from the verified Prepared object into durable insert pages; the old IDs come from the ranges. Do not
materialize a whole source/corpus delta in RAM, turn a large delta into a gap, or trigger a size-based whole-
generation rebuild. An incompatible physical schema/profile change still requires a new physical generation;
compatible additive named-slot registration is the named-slot/view-metadata transition described below.

Close only the sealed old body/name-unit IDs, setting `valid_to = h` by ID; insert only the sealed new points with
`valid_from = h` using InsertOnly. Before any `u64`→Qdrant-wire conversion, validate reserved `h` is within the
exact safe-integer range; if no unused safe value remains above current `g`, roll over to a fresh physical
generation instead of wrapping or rounding. Readback validates exact integral values in the same range. Never
close by `source_key`: new births carry that same source key and must remain open; closing is by exact point ID. Wait for each request to be
terminal, verify exact payload/IDs/counts, then atomically compare the current pair and the pending delta (its operation revision) and
commit `PublicationSeq = h` with the captured wanted revision; a source edited after capture is the next delta ([CONTROL step 8](../../search-control-redb/FUNCTIONS.md#w3c-table-layouts-and-delta-lifecycle)).
Healthy acceptance uses the already-accepted guarded predecessor and the changed source's sealed current-point
root, exact close/body/name insert pages, membership/ScopeSetId/locator bindings, bounded index-page deltas at
`h` and checked fixed-size count/header deltas, as the
[CONTROL owner](../../search-control-redb/FUNCTIONS.md#restartable-generation-input-capture) specifies. Verify
all affected IDs and payloads, then atomically replace the source's current-point root and guarded count header.
Unchanged source roots
and evidence remain valid by that predecessor proof; do not rescan the whole catalogue for each healthy edit.
Initial/full-generation builds, import and recovery retain complete graph validation.
A current generation whose profile lacks the `validity1` token (the Stage-2 collections: `source_id` payload, no
intervals) is served as an immutable legacy view with no validity filter and never receives a delta; the next
`index` rebuilds it through the complete-generation route with the new tokens (fresh physical generation,
`valid_from = 0`). The exact filter and payload are in the
[bridge](../search-qdrant-bridge/FUNCTIONS.md#physical-profile-identity).
Every query applies the pinned view interval `valid_from <= g` and (`valid_to` absent or `valid_to > g`) to
candidate points and the matching `idf.corpus`. The same captured `g` selects CONTROL's versioned source,
membership, path/component, selector and evidence rows. Keep those intervals: a fresh redb transaction opened
after a bounded staging commit can see `h` rows while the current pointer is still `g`; redb MVCC protects only
transactions already open before that commit. Body ranking uses `kind=body`; name discovery uses
`kind=name` (and `relation` points through the same name lane). For each lane, the fixed IDF corpus is the complete published view's visible points of that
kind. Collection, class, path and exact-source selection narrow candidate filters only; they are not folded into
`idf.corpus`. This gives every selector page one defined statistic over the same full body/name corpus, rather
than page-specific scores or a huge selected-union filter. Scores are not described as collection-specific IDF.

CONTROL's paged `(CollectionId, source_class) -> ScopeSetId` index feeds the query owner bounded, sorted selector
pages. Deduplicate identical ScopeSetId postings while paging with the existing disk-backed scratch state; pages
may return overlapping candidate points, which the existing result spool deduplicates by point/source identity.
Never materialize the full selected union or send one unbounded `MatchAny`. Every query page uses the same pinned `(PhysicalGenerationId,g)`,
kind, validity, profile and query scope. The continuation owner merges pages and groups name/body hits by
`source_key` before RRF; a source matching through several selected collections contributes once per lane. Its displayed class
comes from the actual matching membership pair in the pinned exact membership pages, not a source-wide class.
When a filesystem collection-prefix has the proof above, compile it directly to the indexed
`source_locator_key` prefix without enumerating every source first. Otherwise, exact path, basename and
directory-component lookup pages the matching published CONTROL path/component index to exact source keys; it
never consults current desired memberships or scans the whole catalogue. Mixed or arbitrary logical views also
use paged exact `source_key` selectors. The scope-set, membership, path/component and locator bindings are read
from the same pinned CONTROL snapshot as the evidence until W3c cutover. After cutover, read those same
g-versioned bindings in a page-scoped CONTROL transaction and close it before another query page or external
work. Never substitute current desired-state rows. See the
[published-view read lifetime](../../search-control-redb/FUNCTIONS.md#published-view-read-lifetime).
Qdrant may retain stale full-text statistics through
segment updates/optimization, so a pinned view fixes evidence eligibility, not exact scores or fresh-query order.
Continue uses the window's saved result order; no recipe promises immutable backend ranking.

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
physical generation after the dispatched effect is terminal or isolated. Backpressure may pause work, but never
discards the unresolved obligation or committed view. The [managed-server dispatch fence](#managed-server-dispatch-fence)
can establish old-writer quiescence for the W2-owned standalone server; an external endpoint remains outside
that automatic stop/recovery path.

### View pin and conservative cleanup order

A committed view uses a persistent lock file
`views/<PhysicalGenerationId>/<PublicationSeq>.lock`, created and file/directory-flushed before the CONTROL
current-pointer commit; creation, pinning and cleanup follow the [view lock files](../../search-runtime/search-runtime-owner/FUNCTIONS.md#view-lock-files) rule (a reader creates a file only when its current pair predates that rule). To pin `(p,g)`, a reader takes a short CONTROL read
transaction and captures the exact current pair plus bounded immutable header: physical/vector profiles,
publication counts and requested as-of-open summary observations. It opens the existing view file and takes a
shared OS lock, then uses a fresh CONTROL transaction to verify that `p` remains current and `g >= floor[p]`.
Otherwise it drops the lock and retries from the current pointer. The header is captured in the existing view
object; no durable header table or pin registry is added. A sequence reset is permitted only when current has
switched to a different never-reused physical generation; an old-generation pin that began before the switch
but rechecks after it retries, while already-pinned windows remain valid.

W3a retains its original read transaction with the view until the complete W3c published-row audit and cutover.
After cutover, drop both pinning transactions once the header and floor/current check are complete. Read each
lookup page in a fresh transaction at the captured `(p,g)`, and close it before Qdrant RPC, waits, retained-object
I/O or output. Never reread current or desired-source rows to continue an old view. See [CONTROL's published-view
read lifetime](../../search-control-redb/FUNCTIONS.md#published-view-read-lifetime).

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
Cleanup failure retains points and retries later. A long-lived window intentionally retains its root/view locks,
Qdrant rows needed by that sequence, and source objects it can still expand. W3a and an active full-validation
pass can also retain a CONTROL read snapshot; after W3c cutover, an idle window does not pin redb pages. There is
no hidden TTL ceiling; closing the window releases its real view/object references. Report/observe the retained
object/Qdrant cost rather than claiming bounded disk use under arbitrarily long windows.

Vectors (W5) are written with `update_vectors`, which leaves the point payload and therefore its ScopeSetId,
source_locator_key and `valid_to` unchanged; never re-upsert a whole point to add vectors. It applies to both
`body` and `name` points: embed each exact saved body/name input range into the same named multivector slot,
using the selected `MaxSim` comparator. Register the initial compatible named vector slot, and each later
compatible slot, additively on the physical generation's Multi-vector collection with Qdrant `CreateVectorName`;
the initial slot extends an empty vector-configuration map even when the lexical collection already has points. For
a later profile, persist the exact slot/profile and pending publication operation before the request; require a
terminal response, exact named-slot schema readback and a slot-readiness probe before switching published-view
metadata. If that operation's effect is uncertain, keep the old `(PhysicalGenerationId, g)` profile selected
and readable; do not publish the new slot/profile until its operation is resolved. The initial semantic-profile
view likewise waits for slot readiness; existing lexical views remain served. A selected embedding profile/compatible named-vector slot is
publication metadata: reserve unused `h > g` and commit `(PhysicalGenerationId, h)` even when no body/name points
change. The new view binds one profile and slot; old views continue selecting their saved profile/slot. Additive
slot registration leaves prior slots intact. Keep old model artifacts/slot data while current, pending work, or
any live view-lock row references them. The captured profile header plus the existing view lock is the profile
lifetime guard; do not add a separate model-pin service. Retire old slot data only after those references drain.
Adding vectors inside the selected profile can change hybrid coverage/order without changing point validity or
PublicationSeq;
the view does not freeze ranking, and lexical discovery remains available during coverage growth. An
incompatible vector schema or any other physical profile change still requires a fresh physical generation.

## Commit/install gap and restart

Durable current precedes publication/recovery acceptance. That boundary verifies the exact current
collection/profile and the applicable evidence proof: full graph for complete builds/recovery, or the guarded
predecessor plus exact changed-source closure for a healthy delta. It opens the matching snapshot for acceptance
and reports visibility. Ordinary one-shot search keeps its current long snapshot through W3a until W3c
cutover; afterward it captures a bounded view header and validates each returned binding/object through short
transactions at that fixed view.
Missing/corrupt/conflicting returned bindings refuse a result, not empty success. A valid empty generation was
accepted with explicit schema and complete inventory; a fresh unpublished root is a different state.

A restart resolves pending/cleanup and reconciles current inputs; importing a backup is a separate fresh-destination
operation. Copied pending records must not mutate the original installation's backend.

<a id="view-lifetime-and-whole-generation-cleanup"></a>
## View lifetime and whole-generation cleanup

One strong current Arc and weak retired views suffice for process-local ownership. Queries clone current under a
short manager lock; windows inherit that guard, the cross-process shared
`views/<PhysicalGenerationId>/<PublicationSeq>.lock` and its captured header. W3a keeps the matching CONTROL
read snapshot until cutover; after W3c, page-scoped read transactions are dropped before external work. Last
drop wakes cleanup and does no I/O. Long windows may retain old Qdrant rows and object references as described
above; there is no fixed TTL.

RetiredCleanup names one exact whole collection. Delete only when it is not durable current, no pending/future
build can target it, no live view/window uses it and no unresolved targetable attempt remains. All guards matter,
not only the immediate predecessor. Reader drain is not writer quiescence.

The bridge performs terminal collection delete and exact logical-absence observation outside writer/view locks.
Never reuse the name. Unknown/partial/foreign state retains its obligation; actual resource or I/O exhaustion
pauses further work without discarding the target or committed view. One absence observation does not settle an
unresolved creator. Logical absence is not physical erasure. Remove obsolete
metadata only after its consumers are gone. Local object GC is separate stopped-root maintenance.

## Removal and verification

Delete duplicate legacy floor/journal/proof machines, caller-supplied readback, daemon publication ledger,
possible-writer platform, raw pin registry and exclusive fixtures after callers move. Keep the concrete
monotone cleanup floor, fixed pending source delta/dispatch state, current/versioned evidence, bounded cleanup
metadata and the small view manager; point deletion stays inside the actual publisher and has no separate
reclaimer journal.

After code run minimal locked check/Clippy for actual consumers. Focused connected cases cover initial/
empty/gap builds, lost responses, conflict, commit/install crash, restart, dropped notifications, edit/removal,
incomplete inventory, old guards, delayed effects versus cleanup and bounded recovery. Stage 3B adds per-source
close/insert, old and new views side by side, a crash before the CONTROL commit, cleanup below the oldest live
view and a reader that chose the previous view while a publication and its cleanup run. No runtime success is
claimed by this recipe.
