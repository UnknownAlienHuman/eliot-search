# Same-session query windows

The old continuation crate/stores/manifest/exclusive fixtures remain removed. The real CLI/SDK/daemon window
consumer is qualified for the selected Windows/Release X1 scope on main 59061070, using source-equivalent
473447af binaries. The [registry](../../../docs/audit/ANALYSIS_REGISTRY.md#work-register) owns current stage
status; this window qualification does not establish completion of M1 or V1.

## Selected W3/W4 continuation contract

The current consumer below still has a fixed in-memory top-64 window and TTL. W3 replaces that behavior in the
existing window owner; it does not create a second search service or registry. Search output has transport pages
and a caller-chosen stopping point, not a product result ceiling. Backend candidate batches are a fixed private
work unit, not a top-N cap on the result stream.

<a id="w3d-w4-w5-slices"></a>
### Slices: what W3d builds and what W4/W5 add

No frontier, seen set or spool exists in code today: the window owner holds a fixed in-memory top-64 prefix
([window.rs](../../../bins/eliot-searchd/src/framed_search/window.rs)). W3d writes the continuation as new code
over the existing body lane; it is not a reuse of that prefix. Programs land independently; the only coupling is
the wire frames in the [protocol recipe](../../search-provider-protocol/FUNCTIONS.md#selected-wire-cutover), created
by whichever lands first.

| Piece | W3d | W4 adds | W5 adds |
|---|---|---|---|
| Request input | `input` frames, `query`/`literal` staging, `{ref}` inputs, paged scope lists | `scope` selector pages (`All`/`Pages`/`Empty`) | none |
| Query windows | the [window rule](#query-window-rule): 4096-byte windows with exact byte ranges, lazy openers | none | the 512-token cut, one encoded vector per window |
| Nomination RPC | body lexical lane via `QueryBatchPoints`, candidate buckets (adds the `candidate_bucket` payload, bridge token `bucket1`), splitting, Scroll leaves | `QueryPointGroups` (document mode), name lexical lane, catalogue lookup lane, `source_location` items | semantic body and name lanes, passage-level excerpt choice |
| Fusion | single lane order (lexical body); append-only | RRF over body/name lanes; catalogue matches first; class preference; per-page diversity | RRF over four lanes; `signals` |
| Pages | `page_size` (u32), `has_more`, `progress` without `semantic` | none | `progress.semantic` from CONTROL counters |
| Session | `Open` after `Close` allowed in one child (persistent child; see the [MCP recipe](../../../bins/eliot-search-mcp/FUNCTIONS.md#persistent-query-child)) | none | model stays loaded between windows |

W4 and W5 extend the same frontier tables (new lane kinds and key kinds in the same private store); neither adds a
second store or service. Until W4, `mode` is `passages` and `scope` is absent.

Selected session frames (same tags as the legacy ones below; fields not shown are unchanged):

```json
{"type":"open","request_id":1,"remaining_ms":600000,"page_size":10,"ttl_ms":3600000,
 "query":{"mode":"search","request":{"query":{"staged":true},"mode":"documents","scope":{"collections":["docs"]}}}}
{"type":"input","request_id":1,"field":"query","seq":0,"text":"…","last":true}
{"type":"continue","request_id":2,"remaining_ms":60000,"window_id":1,"page_size":10}
{"type":"close","request_id":3}
```

`remaining_ms` has no maximum. `ttl_ms` is the window's lifetime counted from accepted Open, never renewed by
Continue/Expand: default 120000 when omitted, any `u64 >= 1` accepted, no maximum. There is no separate idle expiry.
`page_size` is u32 with default 16. Open is accepted again after Close or expiry in the same child (one window at a time); the child
ends on stdin EOF. `Continue` runs discovery until the page fills, the frontier is exhausted or the caller's
`remaining_ms` ends; the page then carries `progress` and `has_more`, and an unfinished frontier remains resumable.
The page shape is in the [protocol recipe](../../search-provider-protocol/FUNCTIONS.md#selected-wire-cutover).

<a id="spool-location-and-cleanup"></a>
### Spool location and cleanup

One private redb file per window, named `q-<window uuid>.redb`, in the per-user spool directory
`%LOCALAPPDATA%\eliot\spool\` (outside every data root, source and object namespace; it is not under the data
root, so archive, export and collection never see it). The daemon child creates it when `Open` is accepted and
passes the open handle to redb (`create_file`-style construction) with delete-on-close semantics
(`FILE_FLAG_DELETE_ON_CLOSE`, shared read/write/delete), so Close, expiry, EOF and a process crash all remove it
without a cleanup protocol. Residue (power loss, kill of the whole tree before the OS closed the handle) is swept
at the next child start: every `q-*.redb` in the directory that can be opened exclusively is deleted, a held one
belongs to a live process and is left alone. No age rule applies (lifetimes have no maximum). Spooled data is
never needed after the owning process exits: windows do not survive it. Staged request input lives in the same
file. A window's spool cannot be adopted by another process. A one-shot `Query`, `RawExact` or `DecodedUtf8` that
stages input or keeps frontier/KMP state uses the same file layout, created at admission and deleted on close.

<a id="spool-tables"></a>
### Spool tables

W3d creates these redb tables; W4 and W5 add only new lane codes and rows, never a second store. Keys are tuples
of redb fixed-width types; values marked JSON are `serde_json` bytes of private structs with exactly the listed
fields (they never leave the child, so they have no version field: the file dies with its window).

| Table | Key | Value | Writer |
|---|---|---|---|
| `meta` | `&str`: `request`, `view`, `profile`, `counters`, `cursor` | JSON: the validated request (staged markers resolved to field codes); the pinned `{namespace, publication_seq, generation}`; the captured profile id (W5); `{windows_opened, pages_opened, query_eof, scope_eof, next_task, next_result}`; `{committed_index}` | W3d |
| `staged_input` | `(u8 field, u64 seq)`; field 1 query, 2 literal, 3 scope.collections, 4 scope.collection_ids, 5 scope.path_prefixes, 6 scope.source_ids | the chunk: UTF-8 text bytes, or a JSON string array | W3d |
| `query_windows` | `u64` window ordinal | JSON `{byte_start, byte_end}` (exact query-byte range); W5 adds `vector` (`&[u8]`, little-endian f32) in `query_vectors` keyed the same | W3d, W5 |
| `selector_pages` | `u64` page ordinal | JSON `{"form": "all"}` (W3d, and W4 for a proven `All`), `{"form": "sets", "scope_set_ids": [u64], "locator_prefix": string or null}` or `{"form": "source_keys", "source_keys": [hex64]}` (W4) | W3d, W4 |
| `pairs` | `(u64 window, u64 page)` | `u8`: 0 scheduled, 1 root nomination done | W3d |
| `tasks` | `u64` FIFO sequence | JSON `{"kind": "root"\|"bucket"\|"probe"\|"scroll", "window", "page", "lane", "lo", "hi", "after": hex32 or null}` | W3d |
| `seen_points` | `(u8 lane, [u8; 16] point id)` | `()` | W3d |
| `seen_results` | `(u8 kind, &[u8] id)`: kind 1 passage (16-byte body point id), 2 document (32-byte `source_key`: namespace ‖ source bytes) | `()` | W3d, W4 |
| `seen_locations` | `([u8; 32] source_key, [u8; 32] BLAKE3 of the membership's `(CollectionId, relative path)` binding)` | `()`; the `(source_key, membership)` deduplication of catalogue `source_location` items | W4 |
| `deferred` | `([u8; 32] source_key, u64 seq)` | the same JSON as `results` (diversity queue) | W3d |
| `results` | `u64` emitted index | JSON `{"point_id": hex32 or null, "source_key": hex64, "lanes": [{"lane", "rank"}], "window", "page", "location": membership hash or null}`; the [evidence row](../search-candidate-validator/FUNCTIONS.md#shared-point-evidence-and-name-origins-w4w5) is resolved when the page is emitted, never copied here | W3d |
| `exact_pattern` | `u64` page | up to 65536 literal bytes (page `n` holds bytes `[65536 n, 65536 (n + 1))`) | W3d |
| `exact_prefix` | `u64` page | up to 8192 little-endian `u64` KMP prefix lengths (entries `[8192 n, 8192 (n + 1))`) | W3d |

Lane codes (`u8`): 1 lexical body (W3d), 2 lexical name (W4), 3 catalogue lookup, unranked (W4), 4 semantic body
(W5), 5 semantic name (W5). `lo`/`hi` are inclusive `candidate_bucket` bounds (`u32`); `after` is the Scroll offset
point id. Each work step commits its consumed task, new tasks, `seen_*` rows and `results` rows in one write
transaction; `cursor.committed_index` advances only after the page's complete flush.

### Open, query windows and selection

At Open, pin the published view and validated selection, capture the view's model profile when W5 has one, and
stage the query through the protocol's [`input` frames or `{ref}` inputs](../../search-provider-protocol/FUNCTIONS.md#selected-wire-cutover). Selection compilation belongs to the
[scope owner](../search-access/FUNCTIONS.md#bounded-scope-compilation), whose result is exactly `Empty`, `All`
or `Pages`.

<a id="query-window-rule"></a>
**Query windows (W3d rule).** Lazily split the staged query into consecutive windows that cover every byte once,
in order, without overlap. A window ends at the last `
` within 4096 UTF-8 bytes of its start, else at the end of
the last Unicode whitespace run within that bound, else at the last scalar boundary within it; the final window
ends at the query's end. 4096 bytes is the window default (one BM25 text query of today's bridge size), not a query
limit. Each window is one lexical query and records its exact `[byte_start, byte_end)`. **W5 change:** when the
view has a semantic profile, a window also ends where `query: ` plus the window would exceed the profile's
512-token input (counted with that profile's tokenizer, special tokens included), whichever cut comes first; both
lanes then use the same windows. Covering every byte is not semantic equivalence to an unbounded whole-query
embedding: relations across windows may be lost. A window-rule change is an explicit profile change, not a hidden
first-window shortcut.

Known empty selection is a terminal special case after envelope/selection validation: return complete empty,
`has_more=false`, query coverage not applicable and vacuously complete nomination coverage. Create no query
window, pair or input-opener work and do not drain unused query bytes. The same applies when the authoritative
compiled selector is empty; a short backend nomination never establishes this fact. `All` is one admitted
selector form and still uses the normal pinned validity, point-kind and candidate-bucket filters. It does not
expand into every `scope_set_id`. `Pages` schedules the exact bounded selectors from the captured catalogue.

### Ranked nominations and document diversity

For passage mode in W3d, each `(window, page, bucket)` task is one lexical-body point query (lane 1) with limit
`B`; tasks share a `QueryBatchPoints` RPC when they fit. W5 adds the semantic body list for the same task to the
same batch, and W4 adds the name lane.
`B` is `BackendLimits.max_hits` ([model.rs](../../search-index-qdrant/search-qdrant-bridge/src/model.rs); default 64, the value of
today's `MAX_HITS`), the nomination work unit of one lane call, never a result cap.
Fuse body lanes by body-unit point ID. Name lanes fuse by `source_key`: a name nomination of a source that already has a passage in the batch is absorbed as a `signals` entry on that passage, and a name-only source becomes a `source_location` item (never a fabricated passage). Exact catalogue path/basename/prefix matches precede every fused entry of the first batch ([placement](../README.md#placement)).
For document mode, request each active lane through `QueryPointGroups` with `group_by=source_key`, `group_size=1`
and `limit=B`. This nominates distinct sources before truncation: taking B units and then deduplicating can let
one large file hide every other document. Name units, body units and their semantic lanes all resolve to the
same source identity. The bridge returns independent group lists and the winning point for each group; parallel
lane RPCs have a fixed fan-out. The [group API](https://api.qdrant.tech/v-1-20-x/api-reference/search/query-points-groups)
is a nomination primitive, not a pagination API.

The one private result combiner uses `score(key) = Σ 1 / (2 + rank0)` with unit lane weights. Document ranks are
the original group-list positions; passage ranks are original point-list positions. Preserve lane/rank/query
window/selector page as provenance. Apply `primary=1`, `documentation=0.65`, `vendor=0.35` (W11: `history=0.65`) once after fusion,
using the highest-preference membership that actually satisfies the full request. Sort within that batch by
adjusted score and stable result identity. Do not compact ranks after validation or combine group ranks and
point ranks into one lane. This only fuses donor-ranked lists; it does not implement BM25 or vector scoring.

Qdrant's (at least 1.20) [group driver](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/shard/src/grouping/driver.rs)
has finite internal collection/fill rounds. A short grouped response therefore cannot close a bucket. If any
group lane returns B groups, split the bucket. If all group lanes are short, schedule a bounded ordinary
point-query batch for every active lane under exactly the same query window, selector page and bucket. This
saturation probe supplies a separate nomination batch, collapsed to first source contribution at its original
point rank; never mix its ranks with the earlier group batch. Split if any raw lane returns B points, even if
all were seen. Only all-short raw lanes end that interval's approximate nominations. Thus a donor's grouping
round count cannot become ELIOT's total document ceiling. Keep every active raw-lane result because the probe is
also a nomination batch; a full result in one lane decides to split, but does not supply the other lanes' ranks
or candidates. The grouped calls remain `QueryPointGroups` requests; ordinary probe batching is described below.

### Query, selection and candidate progress

The private temporary store has ordered query-window and selector-page descriptors, pending root-pair tasks,
bucket/probe tasks and lazy input openers. A work step materializes only the bounded inputs/results admitted
by its backend-batch work size, never the whole query or selector stream. A new query window schedules its pairs with already-open selector pages through a paged range
cursor; a new selector page does the symmetric operation over already-open windows. Commit these descriptor
counts and pair ranges atomically, so each pair is created once without materializing the Cartesian product.
`All` contributes one selector descriptor; `Pages` contributes its validated page stream. Round-robin the input
openers, root-pair cursors and bucket/probe queue; a long query, huge selection or a full bucket cannot starve the
other work. Root-pair tasks nominate over the full bucket interval for that pair. Open performs the first
available root nomination and returns whatever caller time/work permits; an unvisited query/selector tail is
explicit unfinished discovery, not a successful smaller request.

For each query window with an active semantic lane, encode the semantic query vector once under the captured
profile and keep it with that window's disk-backed descriptor. Reuse the same encoded vector across selector
pages, candidate buckets, and the body/name semantic lanes; do not re-embed it for each pair or retry. If the
selected view has no eligible vectors, a lexical-only request has no query vector. Only active bounded inputs
and encoded backend-batch bytes occupy working memory; the remaining query tail stays in the temporary store.

`query_coverage` and `scope_coverage` state which input windows and selector pages received any root nomination.
`nomination_coverage` is complete only after both input cursors reached EOF and every query-window × selector-page
pair received its root nomination. Merely staging bytes/IDs is not nomination coverage. Keep these facts
separate from semantic vector coverage and approximate frontier exhaustion. Complete input nomination still
does not mean all relevant candidates were found.

<a id="candidate-filter"></a>
A bucket task `(query_window, selector_page, [lo, hi])` applies the candidate filter: the selector, the pinned
validity and lane kind, and `candidate_bucket ∈ [lo, hi]`. The pinned validity depends on the pinned physical
generation's profile ([tokens](../../search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#physical-profile-identity)):
with `validity1` it is `valid_from <= g` and (`valid_to` absent or `valid_to > g`) for the pinned publication `g`;
without `validity1` (complete-generation collections) the collection holds exactly the pinned publication's points,
so there is no validity condition. The lane kind is `kind = "body"` (lane 1) or `"name"` (lane 2) when the profile has
`kind` (`validity1` or `scope1`); a profile with neither has only body points and no kind condition. `idf.corpus` is
the validity and kind part of this filter, and stays unset when both are absent. The root task covers `[0, 4294967295]`. After a full lane, split at `mid = lo + (hi - lo) / 2`, enqueue `[lo, mid]`
and `[mid + 1, hi]`, including when every returned result was already in the disk-backed seen set. At a saturated
singleton, page Qdrant Scroll by point ID under the same filters until `next_page_offset` is null. Append unseen
identities as explicitly unscored frontier exploration with a display ordinal. Scroll handles that bucket's hash
collisions; it is not a mandatory whole-collection walk on Open. Neither grouping nor ANN underfill proves absence.

`candidate_bucket` is the unsigned big-endian integer from the first four bytes of BLAKE3 over the full stable
16-byte point ID, stored as an indexed Qdrant integer. W3d adds it as the bridge profile token `bucket1`: the bridge
codec computes it from `PointInput.id` for every point of a `bucket1` generation (no new `PointInput` field) and
creates its `range=true` integer index before publication; an existing generation without `bucket1` is rebuilt by the
next Index through the complete-generation route. W3d works on either publisher. A query pinned to a generation
without `bucket1` cannot split buckets: it runs only the root task of each `(window, page)` pair, and once those
batches are emitted reports `has_more: false` and `progress.frontier: "exhausted"` (approximate nomination ended,
never an absence claim); continuation beyond the root batches starts working after the next Index. Raw point-ID prefixes share a generation and are not a
partition key. Qdrant's [range filter](https://qdrant.tech/documentation/search/filtering/#range) and
[ID-keyset Scroll](https://qdrant.tech/documentation/manage-data/points/) supply these operations. Bucket and
selector restrictions belong only in the candidate filter. Lexical `idf.corpus` always uses the same physical
generation's pinned validity and lane-kind population, independent of selected collections or selector pages;
report this generation-wide statistics scope honestly. Response limit B bounds nominations, not all server work:
Qdrant can choose a plain scan for small/unindexed/exact vector requests, and filtered statistics/grouping have
costs of their own. The selected semantic profile retains HNSW; no latency or constant-work guarantee follows
from the API alone.

Ordinary point-query tasks can share one [Qdrant `QueryBatchPoints` RPC](https://api.qdrant.tech/v-1-20-x/api-reference/search/query-batch-points)
when their actual encoded request and bounded response work fit. Each subquery keeps its own query and filter,
and the response list order maps back to the stored pair/lane tasks, so local RRF still sees the original
per-lane ranks. This applies to passage nominations and all-lane raw saturation probes; collect each active
probe lane because the results form a separate nomination batch. A full lane triggers splitting but does not
substitute for another lane's results. Grouped requests remain independent `QueryPointGroups` RPCs and keep
their returned group ranks.

Persist descriptor/opening cursors, pair ranges, bucket/probe FIFO, seen point and result keys, deferred diversity
entries, append-only result spool and Scroll offsets in the window's [spool tables](#spool-tables). Commit consumed work and its output/children atomically before
advancing a visible page cursor. State-write failure must not consume undisclosed nominations. Deadline,
cancellation or a caller work budget pauses with pending work intact; Continue resumes it. `has_more` means
stored undelivered output or pending input/pair/bucket/probe work, not a promise of another match. Only when
all input pairs and their frontier work finish is approximate nomination exhaustion reported. Exact/inventory
traversal retain their independent exhaustive routes. The temporary state does not survive session/process exit.
The store is the window's spool file (one per window, [above](#spool-location-and-cleanup)), opened as one redb
database in redb's default `ConcurrencyMode::ExclusiveWriter`, with default durable commits for bounded work batches,
not one transaction per result. No reopen/recovery journal or cross-process registry is needed; unlimited non-durable
commits are not selected because the donor retains unpersisted bookkeeping.

Keep passage nominations deferred by per-page diversity in a disk queue. The default target of two passages per
source is a preference: show other sources first, then release deferred entries when the page would underfill.
Later pages may return every requested passage. Document mode emits one logical SourceCard per source identity;
multiple body/name units do not create duplicate documents or extra votes within a lane.

The emitted sequence is append-only. A later selector/window/bucket can expose a candidate that would have
ranked above the prefix; do not reorder old output or claim a globally sorted/frozen result list. Scores describe
only their nomination batch. Each semantic body excerpt is selected with the query window that actually
nominated it and binds its retained passage. Name-vector hits bind metadata ranges and return navigation, never
a made-up body excerpt. New batches can observe changed vector coverage within the captured compatible profile;
report that separately from source/view identity.

### Profile and view lifetime

The PublishedView captures the embedding-profile ID from publication metadata. A model cutover commits a new
reserved `h > g` with the new profile through the existing publication path, even without source changes. Keep
old named slots/model artifacts while any current, pending or pinned view can query them; cleanup requires proof
that none can. An old window never embeds with model A and queries model B's slot.

Keep the PublishedView alive while the frontier can discover new candidates. After the complete W3c
[query-read conversion](../../search-control-redb/FUNCTIONS.md#published-view-read-lifetime), it retains the
captured `(p,g)` header and root/view guards while CONTROL transactions cover only the current lookup page;
W3a keeps the old snapshot until that cutover. After exhaustion it may be released
only once emitted evidence has exact durable binding rows. Keep the shared root guard through Close so session
Expand's anchors remain safe; standalone Read acquires its own guard and works after exit while its retained
binding exists. Spooling current hits does not replace the rest of a live view. No forced maximum window lifetime,
new model-pin service, cross-process continuation registry, growing exclusion list or deep offset is selected.

## Current consumer and usage (legacy fixed-window wire)

    eliot-search session --data-root ROOT [--qdrant-url URL] [--config-file PATH] [--daemon PATH]

[CLI search_command.rs](../../../bins/eliot-search/src/search_command.rs) reads one SessionClientFrame JSON
object per input line and emits SessionReply JSON records. This line-oriented CLI facade is implemented;
the [OwnedQuerySession SDK](../../search-provider-client/src/lib.rs) and daemon use the existing bounded
length-prefixed frame codec. The CLI launches --session-stdio, not the one-shot --search-stdio route.
SDK operations are open/submit/next_reply/request/finish on the caller's Tokio runtime; finish observes
child wait and stdout/stderr EOF. Dropping without finish is emergency cleanup, not successful completion.

Enter one record and consume its correlated reply before the next data operation. This Raw example assumes
Open emits item_index 0 in window_id 1; choose a literal present in the already published inventory:

    {"type":"open","request_id":1,"remaining_ms":120000,"query":{"mode":"raw","request":{"literal":"timeout","source_ids":null,"limit":8}},"page_size":2,"ttl_ms":120000}
    {"type":"expand","request_id":2,"remaining_ms":120000,"window_id":1,"item_index":0,"before_bytes":0,"after_bytes":0}
    {"type":"continue","request_id":3,"remaining_ms":120000,"window_id":1,"page_size":2}
    {"type":"close","request_id":4}

These fields come from [SessionClientFrame/WindowQuery](../../search-provider-protocol/src/dto.rs).
WindowQuery.mode is search, raw or decoded_utf8, with its existing request payload. Only search needs a
Qdrant endpoint. Open is accepted once per child; a new original query requires a new session. Data request
IDs are nonzero and increase; Cancel names correlated active work rather than creating another data request.

## Existing fixed window and paging (replacement target)

The legacy implementation runs the original query once and retains a final-order prefix of at most 64 entries.
Its `page_size` and frame cap are transport details for that implementation, while its retained prefix and fixed
expiry are the behavior W3 replaces. The selected design above retains every caller-requested page on disk and
continues bounded candidate discovery until the caller stops or approximate frontier work is exhausted. Exact
`found_matches`/scan facts remain separate from Search nominations. The frame/page boundary commits a cursor;
it never truncates the total result stream.

Open's optional include_summary defaults false for legacy SDK/wire callers; the current CLI enables it.
When requested, WindowSummary.corpus contains the original QuerySummary from the pinned RO snapshot. It is
cached unchanged across pages and offline Expand; Continue/Expand never refresh current CONTROL or live files
for this header. Metadata-only Unavailable preserves valid results. Real encoded summary bytes count toward
whole-page frame fitting under the same cap.

Open also records default-false include_source_info. Requested per-item/expansion metadata derives from the
original captured Source locator, with live_status: not_checked or typed Unavailable; it never refreshes the
live filesystem or latest source head. Annotation bytes count toward existing private frame/page budgets and
may be unavailable for output size. SourceId/ObjectRefs/ranges and scan facts remain authoritative.

The legacy fixed TTL starts before Open and is capped at 120000 ms. W3 removes that forced maximum and ties each
operation to its caller-chosen deadline/cancellation. Keep the pinned view for as long as new frontier work can
resolve candidates; caller pause/Continue does not repin or change scope. Only a fully committed output page
advances its visible cursor. A standalone exact Read ref remains usable without retaining a Search window.

## Expansion

Expand requires explicit before_bytes and after_bytes and an already emitted (window_id, item_index) in this
same child. The returned `before` and `after` ranges end at the anchor's start and begin at its end,
respectively. Until W3d the requested neighborhood, including the already delivered anchor, is at most 65536
bytes (`MAX_EXPANSION_BYTES`). W3d deletes that constant: `before_bytes`/`after_bytes` have no maximum and the only
bound is one reply frame (`MAX_FRAME_BYTES`). A neighborhood whose reply does not fit fails with the existing
`WINDOW_EXPANSION_LIMIT` (its trigger becomes "the reply does not fit one frame"); a range of any size is read with
[Read](../README.md#next-slice-direct-retained-read) on the item's `read_ref`, which pages.
Underflow/out-of-range or UTF-8 scalar-splitting endpoints are refused, not silently clipped/normalized.
Search/DecodedUtf8 context uses the actual saved UTF-8 representation and verified Source with the supported
identity map; Raw uses verified Source bytes and returns hex. Original refs/ranges/text must still match.
Gaps are not expandable matches. No arbitrary revision offsets, latest-source lookup or live fallback is added.

These restrictions belong to session Expand. The planned [direct-read operation](../README.md#next-slice-direct-retained-read)
uses an exact retained reference and explicit bounded ranges without an emitted item or live window; it does
not extend TTL, keep an idle root guard or turn window handles into persistent citations.

The [navigation/read addition](../README.md#next-slice-direct-retained-read) preserves current Search/Raw/DecodedUtf8
anchors, counts and coverage. Existing citations can carry direct read refs without migrating windows to a new
result unit. Later result-shape changes, if a concrete task needs them, must move real window consumers together.

## Operation ownership

The I/O owner services data/control while the joinable worker owns the root/view/window. Prepare a page's
cursor update before output and apply it only after the complete daemon frame flush. Local flush is not peer
acknowledgement. Partial output commits no page progress and closes the session. No writer/view/window mutex
or mutable shared borrow spans reads, encoding or output.

Healthy pre-output failures preserve the prior cursor/window. SDK local CommandRejected writes no daemon
command and leaves the session usable. The CLI identifies such a record with origin:"client"; it is not a
daemon SessionReply. Any such failure makes aggregate CLI exit 2 even when later operations/Close succeed
and the daemon exits 0.

Legacy expiry, EOF/disconnect and Close cancel/join active work, release the root/view and finish/reap the child;
the implemented expiry/shutdown path also services output backpressure. In the selected design, EOF/Close stops
frontier discovery and releases the pinned view after pending work is explicitly abandoned; it does not erase
already spooled exact bindings. No detached timeout worker, grant system or second index/registry platform is
added. Runtime qualification is limited as recorded below.

## MCP consumer status

The [MCP owner](../../../bins/eliot-search-mcp/FUNCTIONS.md) maps seven Search/Exact/window tools onto this
existing SDK. Its public schemas define inputs; MCP windows use the returned opaque window_handle, not the
private numeric window_id in the CLI example above. Open's self-contained schema/description on main ed8ce5b4
preserves resolved validation; DTO/parser/handlers and the other six schemas are unchanged.

The verified [package-v4 and canonical Skill](../../../integrations/eliot-search/README.md) are current for all
five owned registrations. The Skill and CLI/daemon are unchanged. Candidate3 selected SDK native cleanup/
continuation PASS and four coding-client v3 model workflows retain their original provenance; no v4 replay is
claimed. Codex 0.161, Claude Code 2.1.278, AGY CLI 1.5.3 and OpenCode 2.0.32 have accepted recorded native
Skill/tool/context/answer scopes, including OpenCode's effective native 001/002/003 answer corrections.

Desktop 4.23118.0 / Opus 5.5 Extra separately passed actual v4 normal Chat via official local mcpServers config
and the native account Skill. Search/Exact and retained Open/Expand/valid-handle Close returned saved Rust
context and citations. A numeric-handle refusal recovered using the actual handle; the answer's larger block
is labelled abridged and the short literal signature/match scope are corrected natively without new Root calls.
[AD1](../../../docs/audit/ANALYSIS_REGISTRY.md#agent-delivery) is DONE after Sol DESKTOP_NATIVE_ACCEPTED.
MCPB is optional BUILT_NOT_INSTALLED; no Install approval gate or Cowork qualification remains.

The shared g1 inventory is the registered selection of 361 sources/gap0, not whole-repository/live-file coverage.
App/backend were left functional, with no service/autostart or across-runtime-exit availability claim.
Existing X1/A10 evidence below keeps its exact historical source scope and is not relabelled as MCP proof.

## Verification scope

Final Sol incremental X1 gate PASS covers the source-equivalent 473447af/main 59061070 Windows/Release
consumer: public Raw client-refusal/healthy continuation, server guard/late Cancel; Decoded stable Source/
Prepared refs and original bytes after live-input mutation; ranked generation-2 offline Continue/Expand,
Busy Index and reopen after Close; public TTL/no-renewal/EOF/early TTL; calibrated held deferred Cancel and
held-expiry finite partial exit 2; empty/unknown selection, gaps without false negative and 64-prefix end.

The real 4 MiB UTF-8/64 hard-64 KiB-line run cut a requested page into 63 whole items then one: committed
cursor 63 then 64. All 64 texts/ranges were byte-exact at 65536 bytes each. Frames were 8300716/132042/50
bytes, each <=8388608. Sol independently verified the v4 raw stdout/hash. Session wait, both EOFs and OS
absence were observed; query CONTROL/objects remained unchanged.

A10's separate fixed9cfa native scope verified offline Expand over exact 183-byte [0,183) original data/refs,
then a page with the unchanged cached header: published wanted 1, current wanted 2, known lag true and published
sources/gaps 4/1. The earlier out-of-range +8 context request correctly returned WINDOW_RANGE_INVALID; it is
not failed valid expansion proof. TTL and 8 MiB boundary cases were not requalified for A10; prior scopes above
remain distinct. See the [candidate checkpoint](../../../docs/audit/ANALYSIS_REGISTRY.md#a10-v1-candidate).

Exact pre-exit worker/root release timing remains UNKNOWN; SDK-only unread remains NOT_PROVEN and is not
a separate selected gate. The earlier v1 Gridstore os3 cause remains UNKNOWN; short-path PASS does not
establish its cause. Setup init/one-shot daemon observer remains UNKNOWN wherever not actually observed.
These scopes do not qualify the whole project, other platforms or an installed final-head baseline.

The current prepared-representation producer is saved UTF-8 identity. New extracted/parser/nonidentity routes
are not selected gates before M1, and historical Markdown/JATS are not restored. Unavailable representations
remain explicit. The [stopped-root owner](../../search-runtime/search-retention/FUNCTIONS.md#stopped-root-local-object-collection)
owns the delivered selected GC/export/import scopes; its exact evidence stays in that recipe and the registry.
Window qualification does not establish completion of V1 or the whole product.
