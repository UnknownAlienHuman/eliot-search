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
Current ranked results retain at most two units from each registered source; limit counts units, not documents.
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
not a fallback live pathname. The planned document cards below use only indexed locations; their text is verified
on Read. Measure actual integrity/read cost, not just returned bytes.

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

Planned, not implemented. Connect document discovery to direct reading through the existing bridge, pinned
CONTROL rows, object reader, protocol/client and CLI/MCP. The requested documents/ranges determine the work;
formatting does not select a smaller task. No model-output budget or aggregate integrity-read quota is added.

### One-shot Search cutover

`limit` becomes the number of distinct source documents, with one best candidate unit/location per document.
Use the existing Qdrant grouped query as the primary route: `group_by=source_id`, `group_size=1`, `limit=N` in
one pinned generation. Initially search the whole published collection with unweighted BM25 and whole-collection
IDF; SearchRequest has no scope field yet. Remove unconditional code/document/vendor penalties and their three
query lanes. Subsequent explicit filters narrow candidates before grouping, without claiming isolated IDF.
Class remains available metadata for explicit filtering,
not a universal relevance prior. The [bridge](../search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#document-discovery-cutover)
owns the native request and required group-key index. Do not flatten multiple passages and call them N documents.

Resolve every returned group/point through `PublishedView::resolve_point`; check group/source routing against
that pinned capture. Return a compact document card with rank, saved path (or its unavailable state), source
identity, candidate unit/range and a reusable read ref. The unit range uses absolute half-open UTF-8 byte offsets
in the named Prepared representation. CONTROL already contains those fields; it contains no
invented title, heading or exact substring match. Cards report indexed locations, not verified quotations.
Default discovery reads no Source/Prepared bodies. Text and wider context come from the explicit Read operation.
Keep object/binding verification there, instead of hashing every whole document to print its location.

Return every selected card in order. N=10 with ten returned groups means ten cards, regardless of document size,
JSON escaping or how much context a later Read requests. Qdrant's grouped limit is best-effort; fewer returned
groups are a retrieval shortfall, not proof that the scope has no more matching documents. Corrupt routing fails;
missing retained bodies are discovered by Read and cannot silently replace a selected document with another.
Include requested_documents and returned_documents in the result and retain them in Search window metadata.
Their difference reports underfill; delivery Complete never proves that N documents were returned or that the
corpus was exhausted. Do not add a refill/planning loop to conceal donor limitations. Test the real backend.

Use the same explicit document-count meaning in CLI, MCP and `WindowQuery::Search`; retain their existing defaults.
Move the
DTO, validators, retained window cards and consumers together; no adapter-only grouping. The current full-text
SearchHit cannot be reused with an empty invented excerpt: add the indexed-location shape at its existing owner.
Search windows page the same selected document cards through Continue. Read accepts their exact refs and desired
ranges. A location card is not an Expand anchor: reject that combination and use Read, without creating another
expansion state model. Raw/DecodedUtf8 windows retain their verified anchors and independent match/coverage meaning.

The private frame ceiling remains a transport guard. The accepted compact document-card shape must fit the
supported small result count as a complete response. Encode the entire selected set or fail explicitly; do not
use prepare_complete's current prefix-dropping behavior for document Search. For larger
result deliveries use actual paging, preserving the selected set and order, or reject unsupported capacity.
Qdrant groups have no offset paging: a window can page the already selected set, not discover an unseen next top-k.

### First public contract

Add Read to the existing one-shot request/outcome, SDK and worker. MCP exposes `eliot_read` with
`targets: [{read_ref, start, end}]`; CLI exposes `read --range REF START END [--range REF START END ...]` with
existing root/daemon settings. Validate the nonempty request, ranges and complete frame before body I/O.
The existing timeout/cancellation covers the whole request. No `max_output_bytes` parameter is selected.
These names are implementation choices, not available commands.

The reference spelling is `r1:<object-format>:<byte-length>:<blake3>`: Prepared kind is implied, numeric fields
are canonical decimal without leading zeroes, and the digest is 64 lowercase hexadecimal characters. Validate
against existing Prepared ObjectRef limits; currently object-format is 1. Reject unknown versions/malformed refs
before storage I/O. Search encodes the actual Prepared ObjectRef from its pinned CONTROL row; Read verifies the
addressed artifact and its embedded PreparedBinding. The ref is a locator, not a claim that the body was just
verified. The binding supplies source namespace/ID, registration revision, input ObjectRef and settings.
No generation, session, current-state lookup or new reference registry is needed to read it.

Read groups returned content once per Prepared ref: a verified binding/header and sorted, non-overlapping exact
text spans. Per-target outcomes retain the input index, status, header index and delivered range. Each delivered
range must be covered by that header's span union. Merge overlap only for the same Prepared ref; different source
bindings remain separate. CLI/MCP render this same validated result without a second full diagnostic copy.

Raw-only/gap results have no invented Prepared ref. Standalone Read omits QuerySummary and source_info lookup,
even if the reusable client enables those options. Saved path hints belong to Search; the artifact has no path
locator to recover. Read proves its stored registration/content binding, not a historical CONTROL row_revision
or live filesystem state. Do not open a published view or a backend just to read an explicit retained reference.

### Batch and failure behavior

Half-open ranges address saved UTF-8 text. Validate bounds and UTF-8 boundaries, including a valid empty range.
Delivery progresses in input-target order so a next-target/byte position identifies one exact remaining suffix.
Reuse verification for targets sharing a representation; process representation groups without keeping every
whole object body in memory. The existing per-object size checks remain capacity guards. Do not turn their sum
into a per-request quota that stops before later accepted targets. Measure total actual reads/hashes separately
from live working memory and returned text.

| Condition | Result |
|---|---|
| Malformed request/ref, unknown version or unsupported representation | Typed request failure; no implicit decode/fallback |
| Missing Prepared or its required Source | Per-target unavailable with the missing kind; process the other targets |
| Other object/store I/O errors | Preserve the owner's typed failure; a transient failure is not missing evidence |
| Invalid/out-of-bounds/non-UTF-8 range | Per-target invalid range; no content for that target |
| Corruption, invalid saved binding or identity-map mismatch | Fail the complete terminal; emit no evidence from it |
| Real transport frame fills | Explicit delivery page and exact next target/byte position; the original request remains unfinished |
| Deadline/cancellation or transport failure | Existing typed terminal/cleanup behavior; never completed work |

Only a real delivery-page boundary may split a requested range. Its delivered part is a contiguous prefix and
its next byte offset is that prefix's end; spans from earlier targets beyond a gap do not make it complete.
The optional remainder is `next: {target_index, byte_offset}` relative to this call's targets: it names the first
unfinished target and first undelivered byte (its original start at a between-target boundary). Omit next only
after every target has an outcome. Resume by submitting targets[next.target_index..] with the first start replaced
by next.byte_offset; new-call indices restart at zero. Span coalescing is per reply, with no cross-call memory.
Preserve OutputLimit
through framing when such a page is incomplete. If even the header cannot fit, fail rather than return empty
success. Reuse the existing capped encoder for frame safety; no model-budget planner or size-lookahead search.
SDK validation checks target correlation, refs, ranges and the remainder. Never clip serialized JSON or text.

### Existing execution path

1. Add Read to the [framed worker](../../bins/eliot-searchd/src/framed_search.rs) after opening the root and before
   pin_published. Keep the root guard through terminal flush/stream closure; Read needs neither Qdrant nor a view.
2. Read the exact Prepared ObjectRef through the [object reader](../search-source/search-revision-store/FUNCTIONS.md).
   Use [inspect_prepared_utf8](../search-prep/search-unitizer/src/prepared.rs) to validate the actual saved binding.
3. Reuse the concrete integrity/identity-range checks in
   [visit_representation](../../bins/eliot-searchd/src/decoded_exact.rs), including the exact saved-text-versus-Source
   comparison. Verify the required Source; missing is unavailable, corruption is failure, latest/live is no substitute.
4. Validate and return the requested ranges, not merely the search unit. Reuse buffers within a representation,
   merge overlap and release whole bodies before the next group. Additional groups are not refused because earlier
   objects consumed an invented total-read allowance.
5. Return verified text/binding through the same SDK and [compact output](../../bins/eliot-search-mcp/FUNCTIONS.md#next-model-facing-projection).
   Ship the real read consumer with its ref emitter and update schemas/examples/Skill together.

This reader initially hashes complete Source and Prepared objects; a tiny returned range is not cheap random I/O.
Measure that cost. Keep cancellation, per-object guards and the stopped-root collector's exclusion. Improve the
actual retained reader if it loses to bounded file reading; do not conceal that cost by returning less requested work.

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
