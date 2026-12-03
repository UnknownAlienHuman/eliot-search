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

1. Add the read branch to the existing [framed worker](../../bins/eliot-searchd/src/framed_search.rs) after opening
   the root but before its unconditional pin_published call. A standalone ref needs no current/old generation,
   Search, Exact, QueryWindow or backend connection. Keep the root guard through terminal flush/stream closure.
2. Read the exact Prepared ObjectRef with the [object reader](../search-source/search-revision-store/FUNCTIONS.md).
   Use [inspect_prepared_utf8](../search-prep/search-unitizer/src/prepared.rs) to validate the real saved
   binding, then compare expected source namespace/ID/input and any supplied registration/unit facts. Resolve
   neither an ID nor a path to the latest source as a substitute.
3. Preserve the source/prepared integrity and identity-map checks used by
   [visit_representation](../../bins/eliot-searchd/src/decoded_exact.rs), sharing a concrete reading helper where
   callers overlap. Read each distinct embedded Source at most once in the batch. The stored binding,
   not a request-supplied digest echo, establishes the source association. Missing either required object is
   unavailable; corruption/binding mismatch is failure. A raw-only ref without retained source-binding evidence
   does not acquire fabricated historical identity.
4. Validate requested half-open ranges and UTF-8 boundaries against the retained representation; an old hit's
   unit/range can anchor validation but does not confine a deliberately requested parent/adjacent read to one
   search chunk. Merge overlap within the same revision, keep different revisions separate, and return exact
   content/ranges with an unprocessed-tail/limit indication when applicable.
5. Produce a copyable self-contained read reference from verified facts. It must locate and validate the same
   retained representation after restart without a session lookup or new durable handle registry. Opaque
   encoding is presentation, not authentication or a retention promise. Keep complete SDK validation; use the
   [compact MCP projection](../../bins/eliot-search-mcp/FUNCTIONS.md#next-model-facing-projection) for agent output.

This binding proves the source registration and exact content/representation, not a historical CONTROL
row_revision or later path metadata. Preserve available historical path hints without a current-state lookup.

The first implementation still reads/hashes complete Source and Prepared objects; deduplicate that work within
the batch and measure it. Do not advertise cheap random I/O, zero-copy storage or large-file support from a bounded
returned slice. Keep cancellation, object ceilings and the stopped-root collector's existing exclusion. Broader
reader concurrency and format/storage improvements need their own actual lifetime and cost evidence.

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
