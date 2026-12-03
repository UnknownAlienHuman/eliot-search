# Query and source-backed results

Current one-shot search pins the committed published snapshot, queries its exact Qdrant collection and verifies
only returned retained evidence/objects before emitting short excerpts and citations. It does not scan the corpus,
prepare, publish or reopen live paths. The actual consumers are
[framed_search](../../bins/eliot-searchd/src/framed_search.rs) and
[verified_query](../../bins/eliot-searchd/src/verified_query.rs); there is no validator/projector Rust crate.

FIRST RAW Exact now scans selected committed retained Source inventory through
[raw_exact.rs](../../bins/eliot-searchd/src/raw_exact.rs), including Empty/PreparationGap inputs without points.
It matches UTF-8 literal bytes over undecoded input without Qdrant or latest/live fallback, returning verified
raw ranges/hex and separate scan/presentation accounting. Retained DecodedUtf8 also works through
[decoded_exact.rs](../../bins/eliot-searchd/src/decoded_exact.rs): saved Prepared UTF-8 plus verified Source,
identity byte map, both refs/ranges and exact text. It neither decodes/materializes input on demand nor
normalizes/reprepares it. The connected [session/window consumer](search-continuation/FUNCTIONS.md) retains
that original view/order for Continue/Expand and fixed expiry; qualification scope is recorded in the registry.
Extracted has no real producer/implemented route, and arbitrary non-UTF-8 needles remain unsupported.
There is no authentication/grant/revocation system in
[the local product](../../docs/architecture/LOCAL_SCOPE.md).

<a id="direct-operations-not-a-recipe-operating-system"></a>
## Direct flow

```text
request → pinned view + selected sources + finite execution budget
→ Search: Qdrant nominations; Exact: retained-inventory scan
→ exact retained evidence verification → bounded complete terminal output
→ local window update only after complete transport output
```

Current one-shot search returns a standalone citation, but no reusable window locator or direct-read handler.
A live session may retain bounded windows for Continue/Expand; a later process cannot reuse them. The target
[direct-read contract](../../docs/product/AGENT_ANALYSIS_FRAMEWORK.md#read-known-evidence) is separate from these
session locators. A citation establishes provenance, not relevance, uniqueness or exhaustive coverage.

<a id="search--physical-versus-query-profile"></a>
<a id="text-and-filter-semantics"></a>
## Search meaning

[Lexical](../search-lexical/FUNCTIONS.md) owns text and physical/query profiles;
[bridge](../search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md) owns exact SDK mapping and readback.
Do not copy schema/default tables here. Changing request scoring alone does not rebuild the physical index.
Free-text ranking is not a hidden Boolean/phrase/exact-identifier grammar; byte spelling uses retained-source Exact.
The [source-class profile](../search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#query-scoring-profile)
keeps primary code, documentation and vendored candidates in the same selected population while weighting their ranks.
Ranked results retain at most two units from each registered source.
Ranked responses carry an excerpt of up to 512 verified UTF-8 bytes with an absolute source range inside
the cited unit. Open a live [window](search-continuation/FUNCTIONS.md) to expand context around an emitted excerpt.

## Scope and IDF

Current SearchRequest has query/limit only; source IDs and saved path/class scope are implemented for Exact.
General ranked scoping is [next product work](../../docs/implementation/README.md#next-product-work), not an
existing Search handler. The following rules govern its implementation as well as the scoped Exact path.

[Selection](search-access/FUNCTIONS.md) owns base population versus request-only candidate narrowing.
Default is not explicit empty. Unknown/incomplete selection never widens. The complete collection may need no
base/IDF override, but request-only filters remain. Incompatible score populations are not sorted together.

## Evidence and coordinates

[Evidence](search-candidate-validator/FUNCTIONS.md) resolves backend hints in the pinned metadata snapshot, verifies
actual retained bytes and keeps raw/decoded/extracted coordinate domains distinct. A missing or corrupt object is
not a fallback live pathname. Select the output page before object reads; charge actual integrity/read cost.

## Ranking and completeness

Preserve final ranking. Ordinary bounded top-k is not an exhaustive denominator or complete negative. Do not add
exact-count/refill/proof machinery to make it look complete. [Exact](search-exact/FUNCTIONS.md) scans its declared
retained inventory independently and names representation, coverage and gaps.

## Required navigation and later producers

Scoped search, bounded inventory/structure and direct source-range reads are required outcomes. Direct read,
inventory/outline and follow handlers are not implemented by the current Search/Exact/window routes. Connect
them through the same selection and retained-reader owners; do not create a second evidence path or result store.
Comparison consumes actual facts; syntax/name/literal observations are not compiler-resolved semantics.
Individual parsers and relationship producers are optional extensions, not a public planning framework.

## Next slice: direct retained read

Planned, not implemented. Begin with the existing saved UTF-8 identity representation and references already
contained in ranked/decoded evidence. Protocol/client and CLI/MCP carry one bounded range or a small explicit
batch; one deadline and aggregate output/read budget cover the whole operation.

### First public contract

Add one Read branch to the existing one-shot request/outcome, SDK and worker. MCP exposes `eliot_read` with
`targets: [{read_ref, start, end}]` and optional `max_output_bytes`; the existing timeout applies. CLI exposes
`read --range REF START END [--range REF START END ...] [--max-output-bytes N]` with its existing root/daemon
settings. Both use the same request and validation. These names are selected for implementation, not available commands.
One-shot `eliot_search` and CLI `search --query TEXT [--max-output-bytes N]` expose the same option. Carry it in
the one-shot Query/Read wire envelope and SDK call; keep SearchRequest's query/limit meaning and the nested
WindowQuery shape unchanged. Read's request body carries targets. Do not accept an ignored budget on legacy
Exact/window requests. Omitted one-shot budgets use the default below.

The reference spelling is `r1:<object-format>:<byte-length>:<blake3>`: Prepared kind is implied, numeric fields
are canonical decimal without leading zeroes, and the digest is 64 lowercase hexadecimal characters. Validate
against the existing Prepared ObjectRef limits; currently object-format is 1. Reject unknown ref/object versions
and malformed tokens before storage I/O. The token identifies the complete saved artifact, whose checked
PreparedBinding supplies source namespace/ID, registration revision, input ObjectRef and settings. Those facts
need not be copied into the token. The configured data root chooses the object store; no generation or window
is encoded. Identical Prepared refs identify the same representation; equal Source content alone does not.

The Read outcome groups verified content once per Prepared ref: a header with the source binding and
Source/Prepared refs, followed by exact non-overlapping text spans. Per-target outcomes retain request index,
status, header index and delivered range; the result carries a stop reason and optional next target/byte position.
Use existing object/range primitives, without made-up generation, point ID or CONTROL row_revision values.
Compact projection keeps this grouping/correlation while full diagnostic fields remain in the validated SDK result.

The first emitters are successful validated one-shot Search and Read results. Saved DecodedUtf8 evidence has
the required Prepared binding too, but its public ref projection follows with its own connected output change;
do not ask the model to reconstruct a token from internal fields. Raw-only results and gaps have no invented
Prepared ref. A saved path may accompany a search ref as historical display metadata;
it is absent from the artifact and cannot be reconstructed by Read. Read explicitly omits QuerySummary and
source_info lookup, even if the reusable client has those options enabled. Validate their absence for Read;
do not open a published view just to satisfy today's Search/Exact summary validator.

| Initial bound | Selected behavior |
|---|---|
| Targets | 1..64, using the existing MAX_ITEMS bound; the existing request-frame ceiling also applies |
| Model-facing result | max_output_bytes defaults to 16 KiB; accepted range 1 KiB..64 KiB; one aggregate serialized compact result, including refs, headers, gaps and stop/resume metadata |
| Integrity reads | Admit at most 72 MiB of distinct declared object lengths per Read, charged before attempts including misses: the existing 64 MiB Prepared plus 8 MiB Source ceilings; per-object limits still apply |
| Execution | One original deadline/cancellation context for the whole batch; no per-item reset |

These are initial implementation bounds, not measured optimal values or large-corpus qualification. The output
limit counts UTF-8 bytes of the actual compact result document, before the outer MCP JSON-RPC envelope; it is
not a token limit. Existing 8 MiB private/16 MiB MCP ceilings remain separate safety limits. Before body reads,
bound candidate ranges/counts and reserve metadata using the compact schema's size bounds. After verification,
the daemon uses one pure compact projection/counting serializer at the existing protocol boundary to fit exact
UTF-8 ranges before completing its terminal. CLI/MCP reuse that same projection after SDK validation and must
not select different content. Exact escaped text size is known only after reading the retained text.

### One-shot Search cutover

Pass the compact budget into [verified_query::execute](../../bins/eliot-searchd/src/verified_query.rs), not just
the final serializer. Today it hydrates every nominated group before prepare_complete chooses a wire prefix.
Keep bounded nominations/metadata and final rank order, but hydrate only the output prefix, with at most one
additional group for size lookahead. Reuse the existing captured-binding group hydration; do not retain every
object body in a new cache or refill omitted ranks from elsewhere. Stop further body reads once the prefix ends.
Carry the producer's OutputLimit through terminal framing: a short vector fitting the 8 MiB private frame must
not reset the compact-budget stop to Complete. The private-frame limit may shorten it further, never upgrade it.

### Batch and failure behavior

Process targets in input order and retain their request indices. Half-open ranges address saved UTF-8 text;
start/end must be in bounds and on UTF-8 boundaries, including a valid empty range. Under each header, keep sorted,
non-overlapping spans and emit overlapping bytes only once; adjacent spans may merge. Each delivered target range
must be covered by that header's span union. A partial range is a contiguous prefix from the target's original
start, and its resume offset is that prefix's end. Earlier targets may have supplied spans beyond that end; a gap
still prevents claiming the whole target. No backward coverage aliases or reconstructed text copies are needed.
Coalesce only identical Prepared refs; distinct bindings remain separate. No line-count-only output bound.

Charge a new Prepared length before its read and a newly discovered input Source length before its read.
Account each distinct object once; request-local verified buffers/borrowed views allow later targets to reuse
it within that same 72 MiB ceiling. Do not hold copies in an unbounded cache. Reserve result headers and stop
metadata before acquiring bodies; use bounded UTF-8 range planning and that same compact serializer's actual encoded
size, not text length alone. No extra corpus scan or persistent cache is required.

| Condition | Result |
|---|---|
| Malformed request/ref, unknown version or unsupported representation | Typed request failure before content; no implicit decode/fallback |
| Missing Prepared or its required Source | Per-target unavailable with the missing kind; later targets may proceed |
| Other object/store I/O errors | Preserve the owner's typed failure; a transient failure is not missing evidence |
| Invalid/out-of-bounds/non-UTF-8 range | Per-target invalid range; no content for that target |
| Corruption, invalid saved binding or identity-map mismatch | Fail the complete batch; emit no evidence cards from that terminal |
| Output or read-work limit | Complete usable prefix plus reason and next target index; if part of a range was emitted, include its next byte offset |
| Deadline/cancellation or transport failure | Existing typed terminal/cleanup behavior; do not relabel it a completed partial read |

A resume position only identifies the remainder of the caller's original request; it holds no session or durable
state. Stop before the next expensive step when the work limit cannot admit it. If even one bounded item/header
cannot fit the requested output budget, return a small typed budget refusal rather than an empty success. No
post-serialization clipping, fabricated complete result or full request echo. Core/SDK validate target correlation,
refs, emitted ranges and the remainder; compact presentation preserves every material outcome.

### Existing execution path

1. Add the read branch to the existing [framed worker](../../bins/eliot-searchd/src/framed_search.rs) after opening
   the root but before its unconditional pin_published call. A standalone ref needs no current/old generation,
   Search, Exact, QueryWindow or backend connection. Keep the root guard through terminal flush/stream closure.
2. Read the exact Prepared ObjectRef with the [object reader](../search-source/search-revision-store/FUNCTIONS.md).
   Use [inspect_prepared_utf8](../search-prep/search-unitizer/src/prepared.rs) to validate the real saved
   binding and derive namespace/ID/input/settings from it. When converting a current citation to a ref, preserve
   its checked Prepared association. Resolve neither an ID nor a path to the latest source as a substitute.
3. Preserve the source/prepared integrity and identity-map checks used by
   [visit_representation](../../bins/eliot-searchd/src/decoded_exact.rs), sharing a concrete reading helper where
   callers overlap, including the exact saved-text-versus-Source byte comparison. Read each distinct embedded
   Source at most once in the batch. The stored binding,
   not a request-supplied digest echo, establishes the source association. Missing either required object is
   unavailable; corruption/binding mismatch is failure. A raw-only ref without retained source-binding evidence
   does not acquire fabricated historical identity.
4. Validate requested half-open ranges and UTF-8 boundaries against the retained representation; an old hit's
   unit/range can anchor validation but does not confine a deliberately requested parent/adjacent read to one
   search chunk. Merge overlap for the same Prepared ref, keep different bindings separate, and return exact
   content/ranges with an unprocessed-tail/limit indication when applicable.
5. Produce a copyable self-contained read reference from verified facts. It must locate and validate the same
   retained representation after restart without a session lookup or new durable handle registry. Opaque
   encoding is presentation, not authentication or a retention promise. Keep complete SDK validation; use the
   [compact MCP projection](../../bins/eliot-search-mcp/FUNCTIONS.md#next-model-facing-projection) for agent output.

This binding proves the source registration and exact content/representation, not a historical CONTROL
row_revision or later path metadata. Historical path hints belong to Search results; standalone Read has no path
input or saved locator and emits none. Do not add a lookup/cache merely to recover an earlier display hint.

The first implementation still reads/hashes complete Source and Prepared objects; deduplicate that work within
the batch and measure it. Do not advertise cheap random I/O, zero-copy storage or large-file support from a bounded
returned slice. Keep cancellation, object ceilings and the stopped-root collector's existing exclusion. Broader
reader concurrency and format/storage improvements need their own actual lifetime and cost evidence.

## Next slice: paged catalogue

The next catalogue slice adds bounded saved-path/ID lookup and paging to CONTROL. Current
[source_inventory](../search-control-redb/src/publication.rs) returns a whole Vec; wrapping that in a paginated
response does not make the implementation paged. Resolve path ambiguity in the chosen published view before
reading. Add an ordered saved-path-to-source index in that same CONTROL publication for exact/prefix lookup;
the existing generation/source-ID key order is not a path index. Preserve native path/component semantics.
Other matching modes may use an explicitly bounded metadata scan with incomplete coverage, not a hidden full
catalogue allocation. A later path observation never retargets a previously emitted exact ref.

## Lifetime and windows

[Window](search-continuation/FUNCTIONS.md) owns paging, emitted-item expansion, expiry and prepared output state.
[Protocol](../search-provider-protocol/FUNCTIONS.md) owns terminal/cancellation races; [CLI](../../bins/eliot-search/FUNCTIONS.md)
owns safe presentation. Owned guards may span I/O; mutable shared borrows and writer/view/window locks may not.
Deadlines/counters pass to lower I/O without resets. Search alone needs scoring; Exact and bootstrap do not.

## Cutover and verification

Move direct query/reader/protocol consumers together. Remove old recipes, grants, tickets, permits, local BM25,
public planner/executor/handle frameworks and raw-score normalization when displaced. Keep useful range/identity/
selection checks. [Minimal commands](../../docs/implementation/WORKING_GUIDE.md#minimal-production-checks) apply after
code; [later cases](../../docs/implementation/TEST_CUTOVER.md) follow the connected product. No new run is claimed.
