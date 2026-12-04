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

At Open, pin the published view and resolved source/membership scope, capture one compatible model profile, and
stage the query text through the window's segmented request reader. Do not impose a query-byte ceiling or forward
an arbitrarily large query in one Qdrant RPC. Lazily split its UTF-8 bytes into bounded exact query windows,
using a fixed internal byte work size, preferring line/word boundaries and splitting at scalar/token boundaries
when needed. Use the selected tokenizer for every E5 window so `query: `, special tokens and text together fit
at most 512 model tokens; shorten a window at a token-safe boundary if needed and never truncate its tail. The
same bounded text windows feed lexical lanes. Each window records its exact query-byte range.
`query_coverage` stays partial until the input reader reaches EOF and every resulting window has received its
initial root nomination; reading/staging the bytes alone is not coverage.

Run one bounded QueryBatchPoints request for one query window at a time, with the active name/body/semantic lanes
(each lane has limit `B` and its truthful point-kind filter). The [Qdrant query-batch API](https://api.qdrant.tech/api-reference/search/query-batch-points)
returns independent ranked lists in one request. For document mode, map each lane to canonical `source_key` and
keep its first/best unit per source at that unit's original returned rank; do not compact ranks after dropping
duplicate sources. Fuse name/body/semantic lanes by `source_key`. For passage mode, fuse body/semantic lists by
unit point ID; a name-lane hit remains a separate source-card navigation result and does not enter passage RRF.
Fuse each result key with Qdrant's default RRF exactly: `score(key) = Σ 1 / (2 + rank0)` over lanes containing
it, using original zero-based lane ranks. In each bounded batch, apply the existing source-class preference once
to the fused score, using the pinned catalogue memberships that match the exact request scope; for a source with
several matching classes, use the highest-preference class deterministically. Sort by the adjusted score, then stable source/point
ID, and retain each lane's membership/rank; do not infer signal tags from a fused score. This helper only fuses
server-ranked lists and applies the existing class preference; it does not reimplement BM25 or semantic scoring.
Different query windows append results in their own bounded order; scores from separate windows are not
comparable or globally sorted.

The disk FIFO carries `(query_window, bucket_interval)` work plus one lazy `open_next_query_window` task. Open
issues the first query window against the root range. If any lane returns `B`, enqueue its two bucket halves;
enqueue the next query-window task behind current work so further query text is explored fairly without reading
or querying the entire string on Open. Each later query-window task reads only its next bounded UTF-8 window,
records its exact range and runs that window's bounded root nomination. A window becomes covered only after that
nomination ran. If every active lane for a window returns fewer than `B`, only that window's approximate
nominations are exhausted; the query reader may still have more windows. A short ANN response is not an
empty-corpus or exhaustive-search claim.

Each continuation step removes one pending query-window opener or inclusive bucket task `[lo, hi]`, applies the
same pinned view, selection and correlated membership filters to every active lane, adds
`candidate_bucket ∈ [lo, hi]`, and requests at most `B` nominations per lane. RRF-fuse the bounded lane lists,
recording their true per-lane ranks and query byte window, then append unseen result identities in that batch's
final order. If any lane is full, split a non-singleton interval at
`mid = lo + (hi - lo) / 2`, enqueue `[lo, mid]` then `[mid + 1, hi]`, even when every returned identity was
already in the disk-backed seen set. If every active lane is short, end only approximate nominations for that
interval. At a saturated singleton bucket, page Qdrant Scroll by point ID under the same view/membership and
active kind filters; append unseen points as explicitly labelled frontier-exploration results in deterministic
ID order with a display ordinal but no fabricated retrieval score until `next_page_offset` is null. Scroll handles hash collisions in that
bucket; it is not a full-collection walk.

`candidate_bucket` is the unsigned big-endian integer from the first four bytes of BLAKE3 over the stable 16-byte
point ID, stored as an indexed Qdrant integer payload value. It is independent of ID ordering and spreads IDs across the finite interval space.
The ID is immutable in the published generation. Qdrant's integer range filter accepts the inclusive bounds
above, and its ID-ordered Scroll API returns a `next_page_offset` for keyset continuation; see the
[range-filter API](https://qdrant.tech/documentation/search/filtering/#range) and
[Scroll paging contract](https://qdrant.tech/documentation/manage-data/points/). Keep the bucket restriction in
the candidate filter only. `idf.corpus` remains the same selected source-union, validity and point-kind
population for every interval; never recalculate BM25 statistics over a bucket.

Persist the FIFO frontier, query-reader byte/window cursor, seen point IDs, seen document/unit result keys,
append-only result/evidence spool and any Scroll offset in one private per-session temporary redb store outside
the data root and source/object namespaces. The owning session creates and removes it; it is derived query state,
not CONTROL history, a root-layout entry or cross-process continuation state. One work step holds at most its
bounded lane lists in memory (active-lanes × `B`) plus one query window. Commit the new spool
rows, seen keys, consumed interval/window and child intervals/Scroll offset atomically before advancing the
visible page cursor, so a state-write failure cannot consume work without preserving its nominations. A
caller deadline, cancellation or explicit work budget pauses with the pending frontier/cursor intact; subsequent
Continue resumes it. Return `query_coverage=partial` with the next query byte/window while any input window still
lacks its initial root nomination; set it complete only after every byte belongs to a window whose root request
actually ran. Keep this separate from `candidate_coverage=approximate_frontier_exhausted`: all query text may be
covered while bucket nominations remain, and a completed approximate frontier does not imply corpus absence.
`has_more` means stored undelivered results, deferred diversity entries, or pending candidate/query-window work;
pending work alone does not prove additional matches. Once all windows have an
initial nomination and all their bucket intervals are resolved, report approximate nomination exhaustion, never
collection absence; complete inventory traversal and Exact retain their independent exhaustive paths. Disk state
provides bounded-memory paging during the live window, not continuation after a process/session exit.

Keep backend-nominated units that are temporarily deferred by passage diversity in a separate disk queue; they
are not consumed or dropped. A per-source diversity target (default two) is applied to each output page as a
preference: show other eligible sources first when available, then release deferred units when the page would
otherwise underfill. Document mode instead emits one independent source card per source identity. Neither mode
has a total result cap, and a source with more than two useful passages remains reachable on later pages.

The emitted sequence is append-only. Later intervals can expose a candidate with a score that would have ranked
above earlier output; do not sort or retract the prefix and do not promise frozen global rank. RRF scores are
meaningful only inside the one bounded lane batch whose ranks produced them; keep the batch and lane ranks with
the result and never compare them with later batches. Preserve the selected model profile for a window, while
reporting when background vector coverage changed for newly queried intervals.

The PublishedView captures the selected embedding-profile ID from its publication metadata. A model cutover uses
the existing guarded publication path to commit the next reserved unused sequence `h > g` with a different profile ID; it does not need
to rewrite source rows or every Qdrant payload. Keep the old named vector slot/model cache while any current,
pending or pinned view/window can still query it. Reclaim it only after the existing publication cleanup can
prove no such reference remains. Thus an old open window never queries B vectors using model-A's query embedding,
and a profile switch cannot invalidate its continuation. The pinned PublishedView remains alive while the
frontier can discover new candidates. After exhaustion, it may be released only once all returned evidence has
exact durable binding rows. Keep the root shared guard through Close so captured page anchors remain safe for
session Expand and stopped-root collection cannot reclaim their objects early; a standalone Read ref obtains its
own request guard and remains usable after process exit while its retained binding is available. The temporary
spool is not a reusable locator and does not promise cross-exit continuation. Spooling current hits alone never
stands in for the rest of a live view.

Do not turn scoped discovery into a growing ID exclusion list, deep offset, enlarged global top-N, or hidden
whole-corpus scan at Open. Qdrant range filters, bounded QueryPoints/RRF, and ID-keyset Scroll provide every
backend primitive used here; `QueryGroups` has no offset and its short page is not proof of absence.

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
respectively. The requested neighborhood, including the already delivered anchor, is at most 65536 bytes.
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
