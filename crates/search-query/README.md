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
that original view for Continue/Expand; its fixed top-64/TTL behavior is the legacy implementation replaced by
the selected [W3/W4 disk frontier](search-continuation/FUNCTIONS.md#selected-w3w4-continuation-contract).
Qualification scope is recorded in the registry.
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
The request declares documents or passages. Document mode emits one source identity with a verified body
passage when one actually nominated it; name-only matches remain locations/status. Passage mode keeps each
unit identity and a per-page diversity preference, with deferred hits still reachable. The current shipped
window-wide cap is replaced by W3/W4's [continuation contract](search-continuation/FUNCTIONS.md): that owner
alone specifies group-first nominations, fusion/class preferences, underfill probes and append-only discovery.
Exact scoped path/basename lookup uses the catalogue. A transport page does not limit the result stream.

W4 projects each versioned `generation_sources` row as the logical SourceCard; the row is the source authority, not
a second card table, card ID or card count. It carries source status and membership bindings. Bounded `name_unit`
points are rebuildable search projections with one shared point-ID/evidence row carrying a tagged Body or Name
location. `NameOrigin` binds a name point either to a catalogue metadata revision/field/range or to an exact
Prepared metadata/structure field/record/range. Prepared headings, symbols and content-extracted title/author
labels stay in the immutable Prepared artifact; CONTROL binds the exact Prepared source/profile and does not copy
those strings into metadata pages. Qdrant `name_text` is derived from the origin for search and is not body
evidence. A normalized label is not a body quotation; only a separately verified genuine retained body/container
mapping can supply a body Read location. The canonical name-field range is not that mapping.

Body units remain separate. W5 vectorizes both unit kinds, but a name-unit hit returns its NameOrigin location and
never a fabricated body excerpt. Catalogue rows and name-only results still exist for empty, binary, unsupported
and failed-extraction inputs. A name/path result carries only the location(s) of membership(s) matching the
request and the source's processing status; it has no fabricated body quote, body-excerpt range or Read ref into
an unavailable body. Resolve exact full path, exact basename and path-prefix requests through the pinned catalogue
and selected membership before ranking; preserve all ambiguous matches as explicit choices. Name-text nominations
are lexical evidence from source-global fields; they do not absorb membership paths or claim typo tolerance. Keep
provenance distinct between a direct catalogue path/membership match and a `name_text` lane nomination.
For unknown names/keywords, a caller can start from collection
orientation and authored guide cues or ask a natural-language meaning query; structure and links guide the next
Read without requiring an invented keyword. Purpose/why passages are ordinary verified source text, not inferred
intent metadata.

Ranked body responses carry an excerpt of up to 512 verified UTF-8 bytes with an absolute range inside the cited
body unit. For semantic body nominations, the unit-level multivector score is not itself an excerpt location: use
the cached full-precision passage vectors and their exact saved byte ranges to choose the local best passage, then
verify and emit that same passage range. A no-literal-overlap semantic hit may not fall back to the unit start.
Name-unit nominations resolve their tagged NameOrigin and do not run body-passage excerpt selection. A semantic
name range is relative to that origin; it never becomes a body range because the point uses a common ID or vector
slot. The bridge preserves lane memberships/ranks for emitted name/body/semantic signal tags; a fused score alone
does not establish which lane matched.

One query/window selects exactly one compatible vector model profile. If no selected point has eligible vectors,
report `lexical_only`; when some sources lack vectors, report `partial_hybrid` with the missing coverage; report
`full_hybrid` only when the selected scope is covered. New background vectors can affect nominations in later
continuation batches, but they do not reorder the already returned prefix or create a frozen global ranking.
Model A and B vectors never share one semantic lane merely because dimensions match.
Report body and name coverage separately. Complete vectors for a binary source's name units do not establish
body coverage: its absent/unsupported body remains an explicit producer gap. Counts refer to the pinned source
view and chosen profile, with a stated observation; if that denominator cannot be measured or maintained,
report unknown rather than deriving coverage from the returned hits.

Long input queries use bounded UTF-8 windows and retain each window's exact query-byte range. For E5, tokenize
each query window with the selected profile and include `query: ` plus special tokens in its 512-token budget;
split at token-safe boundaries and continue through the remaining query tail instead of truncating. Each window
gets bounded lane nominations paired with bounded selector pages. Query/scope progress records actual root
nominations, and joint nomination coverage becomes complete only after both inputs reach EOF and every
window/selector pair has run. These are separate from vector coverage and approximate candidate-frontier
exhaustion. Results retain the window range that nominated them, and scores across windows are not comparable or
globally sorted.

## Scope and IDF

Current SearchRequest has query/limit only; source IDs and saved path/class scope are implemented for Exact.
W4 adds stable CollectionId membership selection to ranked Search. Compile it with exact path/class selectors
through [bounded scope compilation](search-access/FUNCTIONS.md#bounded-scope-compilation), whose paged membership
catalogue is authoritative and whose backend scope predicate is the scalar `scope_set_id`. Translate a precise
path prefix into a backend path predicate only when the filesystem-root plus collection-relative locator
equality is proven; otherwise use bounded source selectors. This selection contract also applies to the current
scoped Exact path.

[Selection](search-access/FUNCTIONS.md) owns base population versus request-only candidate narrowing.
Default is not explicit empty. Unknown/incomplete selection never widens. Collection selection narrows candidate
sources but never changes the fixed generation-wide IDF population; request-only filters remain. See
[bounded scope compilation](search-access/FUNCTIONS.md#bounded-scope-compilation) for selector paging and
statistics scope. Incompatible score populations are not sorted together.

## Evidence and coordinates

[Evidence](search-candidate-validator/FUNCTIONS.md) resolves backend hints in the pinned metadata snapshot, verifies
actual retained bytes and keeps raw/decoded/extracted coordinate domains distinct. A missing or corrupt object is
not a fallback live pathname. A location-only response makes no claim about body verification; any operation
returning quoted text uses the retained reader. Measure actual integrity/read cost, not just returned bytes.

## Ranking and completeness

Preserve each bounded lane batch's RRF order and lane ranks. Scores from different continuation intervals or
different vector-coverage states are not globally comparable; continuation appends newly discovered batches and
never reorders an emitted prefix. Bounded top-k/ANN nominations are not an exhaustive denominator or complete
negative. Do not add exact-count/refill/proof machinery to make them look complete. [Exact](search-exact/FUNCTIONS.md)
scans its declared retained inventory independently and names representation, coverage and gaps.

## Required navigation and later producers

Purpose-aware orientation, scoped discovery, structure, relations and direct source-range reads are required outcomes. Direct read,
inventory/outline and follow handlers are not implemented by the current Search/Exact/window routes. Connect
them through the same selection and retained-reader owners; do not create a second evidence path or result store.
Comparison consumes actual facts; syntax/name/literal observations are not compiler-resolved semantics.
Select concrete parser/indexer producers for the supported formats/languages; their absence is visible, not a
reason to call the whole navigation product delivered. No public planning framework is needed.

## Next slice: direct retained read

Planned, not implemented. This is the first foundation for the connected
[guide/structure/read outcome](../../docs/implementation/README.md#next-product-work), not its completion.
Use the existing retained reader, protocol/client and CLI/MCP. Existing Search citations already contain Prepared
refs and ranges, so direct reading needs no search-engine or ranking change.

<a id="one-shot-search-cutover"></a>
### Existing Search as an entry point

Keep the current passage Search and its verified excerpts, count meaning and window anchors. Encode a reusable
read ref from its actual Prepared ObjectRef; ship the emitter and reader together. A caller can then read a known
range after session exit, without rerunning Search or keeping a window alive. Exact/outline/location producers can
emit the same ref when they have an actual supported Prepared artifact. Raw-only/gap results cannot invent one.

A future location-only projection may avoid body I/O when a task only needs locations; a useful verified excerpt
may save another call. Choose by the complete task, not a universal metadata-only rule. Document grouping is an
engine option for an actual document-selection task, not a prerequisite to orientation or Read. Any later change
in result unit or shape must move its protocol/window consumers together and keep selected work visible.

### First public contract

Add Read to the existing one-shot request/outcome, SDK and worker. MCP exposes `eliot_read` with
`targets: [{read_ref, start, end}]`; CLI exposes `read --range REF START END [--range REF START END ...]` with
existing root/daemon settings. Validate the nonempty request, ranges and complete frame before body I/O.
The existing timeout/cancellation covers the whole request. No `max_output_bytes` parameter is selected.
These names are implementation choices, not available commands.

Emitted readable locations supply the values for `read_ref/start/end`; a shared source header can carry the ref
once while its locations carry ranges. Lines, headings and symbol names help selection; the caller needs neither
coordinate arithmetic nor another metadata lookup. Reuse this target shape for a fragment, section, definition
or use site; no separate node handle or reference registry is needed.

The reference spelling is `r1:<object-format>:<byte-length>:<blake3>`: Prepared kind is implied, numeric fields
are canonical decimal without leading zeroes, and the digest is 64 lowercase hexadecimal characters. Validate
against existing Prepared ObjectRef limits; currently object-format is 1. Reject unknown versions/malformed refs
before storage I/O. A reference emitter uses the actual Prepared ObjectRef from its checked source binding;
Read verifies the addressed artifact and its embedded PreparedBinding. The ref is a locator, not a claim that the body was just
verified. The binding supplies source namespace/ID, registration revision, input ObjectRef and settings.
No generation, session, current-state lookup or new reference registry is needed to read it.

Read groups returned content once per Prepared ref: a verified binding/header and sorted, non-overlapping exact
text spans. Per-target outcomes retain the input index, status, header index and delivered range. Each delivered
range must be covered by that header's span union. Merge overlap only for the same Prepared ref; different source
bindings remain separate. CLI/MCP render this same validated result without a second full diagnostic copy.

Raw-only/gap results have no invented Prepared ref. Standalone Read omits QuerySummary and source_info lookup,
even if the reusable client enables those options. Saved path hints belong to catalogue-backed operations;
the artifact has no path locator to recover. Read proves its stored registration/content binding, not a historical CONTROL row_revision
or live filesystem state. Do not open a published view or a backend just to read an explicit retained reference.

### Batch and failure behavior

Half-open ranges address saved UTF-8 text. Validate bounds and UTF-8 boundaries, including a valid empty range.
Delivery progresses in input-target order so a next-target/byte position identifies one exact remaining suffix.
Reuse verification for targets sharing a representation; process representation groups without keeping every
whole object body in memory. Today's per-object size checks are ceilings that
[W3](../../docs/implementation/README.md#w3) removes; Read adds none of its own and never turns sizes into a
per-request quota that stops before later accepted targets.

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
Preserve OutputLimit through framing when such a page is incomplete. If even the header cannot fit, fail rather than return empty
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

This reader initially hashes complete Source and Prepared objects, so a tiny returned range is not cheap random
I/O; W3's segmented objects remove that cost. Keep cancellation and the stopped-root collector's exclusion; do
not conceal that cost by returning less requested work.

<a id="next-slice-paged-catalogue"></a>
## Guide, outline and link navigation

Planned consumers of the same retained reader and prepared artifact, not a new project/graph store:

- Resolve an explicit saved guide/path or path-prefix scope against one pinned published inventory. Reuse the
  selection owner's native path/component semantics. Current locator/admitted-selection tables describe current
  state, not historical published project membership. Never use them to retarget an old citation.
- If an entry guide is unknown, return available guide candidates and observed structure from that scope. Existing
  README/architecture/ADR guidance is ordinary content, not required configuration. Read a selected purpose or
  responsibility passage and the descriptive text around its links. This gives the agent reasons for the next read;
  an outline of filenames alone does not meet the orientation outcome.
- Inspect a known Prepared ref for its reusable heading/section/link records. The
  [Markdown producer](../search-prep/README.md#first-structural-producer) belongs in the existing versioned Prepared
  artifact. Current v1 contains no structure; keep old text readable and report unavailable structure without
  query-time reparsing. A requested section uses the same exact-range Read path.
- The structural map is an Inspect projection over the selected catalogue, Prepared outlines and source-backed
  reverse relations. Reuse the reverse-link index and only the aggregates needed to avoid scanning the corpus for
  each orientation request; do not persist a parallel map summary/cache. Authored guides remain ordinary sources,
  and an absent guide or relation producer stays an explicit gap rather than inferred intent.
- Follow names the exact origin read ref and a link-record index emitted by Inspect. That index identifies one
  occurrence only inside this immutable Prepared artifact. Read its destination from the verified stored record,
  never from caller-supplied destination text. Check the embedded source namespace/ID and Prepared binding against
  PublishedView::source, then resolve using that captured source locator inside the explicit scope. Preserve
  unresolved, external and unsupported-fragment outcomes. Resolve at Follow time so a new view cannot reuse a
  stale target edge. Do not fetch URLs/open live files; Markdown links into code are authored routes, not callers.

Each catalogue operation pins one view and returns its full publication identity: generation namespace plus
sequence from PublishedView.generation. The existing Search evidence's bare sequence is insufficient. A subsequent
lookup/Follow repeats both expected values; if either differs, report view-changed and let the caller reorient.
Also check the origin's exact source/prepared binding in that view. Do not add retained-view sessions,
leases or historical generation lookup just for this path. Already emitted exact refs remain directly readable
under their own retained binding. Standalone outline/read by exact ref needs no published view; resolving a path
or relative link does.

Path resolution, loading the selected outline and reading requested purpose/route cues are internal steps of one
Inspect operation under the same view. Scope orientation may include verified introduction/link excerpts from
candidate guides where they help the choice. Ambiguous guides remain candidates; do not choose authority from a
filename or read every candidate body. Do not expose ResolvePath/LoadOutline/ReadCue as a mandatory RPC chain.
The query core composes existing owners; MCP/CLI only project that result.

The first small scoped task may use the existing bounded inventory traversal, with its real cost recorded.
Current [source_inventory](../search-control-redb/src/publication.rs) returns a whole Vec and is not a scalable
paged lookup. Extend the same CONTROL publication with an ordered saved-path index when path workloads require
it; wrapping the Vec in response pages is not that implementation. Preserve ambiguity and native path semantics.
Do not require that index, a new project registry or a Qdrant schema change before proving the connected route.

### Reverse-link resolution

Reverse links resolve from each origin membership path in its pinned collection/view; the origin's SourceId
alone cannot choose among membership-relative bases. Store the origin source, collection membership/path,
Prepared binding, link use-site, original destination and fragment. Key incoming lookup by
`(PublishedView identity, CollectionId, normalized target path)` using that collection's native path semantics;
carry the fragment on each link record and validate it only after resolving the target path. Preserve unresolved
local destinations in the same path-keyed index so they can resolve when a target membership is created again.
Keep resolved incoming counts separate from unresolved destination counts. In a new view, move an edge to the
unresolved path bucket when its target moves or disappears, and resolve it again if that path is recreated; do not
follow a moved target by SourceId alone. Recompute relative destinations when an origin membership moves. A target
structure/fragment change refreshes affected fragment bindings and resolution aggregates for the new view,
including unchanged origins. Keep old pinned-view results unchanged, and update only affected links through the
catalogue/reverse index rather than rescanning every source.

### From a fragment to its reading context

Inspect accepts an exact Prepared ref with an optional known, nonempty UTF-8 range. Load its saved structure once
through the existing artifact reader. With no range, expose the source outline. With a range, validate its bounds
and find the smallest recorded section/definition extent containing the whole range, preserving equally applicable
candidates. A heading's own span and its section span are different read choices. If a fragment crosses sibling
elements, expose that fact and their intersecting locations; never label it as belonging only to the first one.

Keep the original fragment's location without repeating its text; return the relevant name/kind, available parent
location and complete Read arguments for each choice, sharing the source header. Include a signature or authored
cue only when the producer/reader supplies it. Exact ranges disambiguate repeated names. Siblings and broader
outlines are explicit Inspect requests, not automatically read bodies. An incomplete delivery page retains exact
continuation and its incomplete status; narrowing hints or a summary/count do not replace requested entries.

Use the same private container lookup for Search and DecodedUtf8 Exact hits with available structure. Raw Exact
needs a checked identity or explicit mapping to that Prepared representation; raw offsets alone are insufficient.
For a displayed Search excerpt, use SearchExcerpt.start/end, not the larger EvidenceMetadata unit range; keep
that unit independently inspectable. For DecodedUtf8 Exact, use representation_start/end of the actual match,
not its line excerpt. A caller inspecting a whole unit still gets that whole range's boundary/ambiguity handling.
The container describes the located text; it is not a separately ranked symbol or proof of relevance. A Prepared
display label can be normalized; retain the record's exact source range separately and use it for Read only when
the producer supplies that mapping.
Keep rank, requested result unit, citation and verified excerpt unchanged; attach the local navigation cue, not
a full outline per hit. No query-time parsing, document regrouping or ranking change is required. For a supported
Prepared ref, missing structure/coverage or no recorded container leaves the original range directly readable
with the gap explicit. Raw-only results do not acquire an invented Prepared ref.
This lookup is planned with the structural producer; it does not block shipping the direct reader first.

<a id="version-bound-notes"></a>
## Version-bound notes

W12a stores machine-readable citations in an optional fenced `eliot-citations` block inside the ordinary Markdown
note. The versioned JSON Lines block has one header record and one record per citation with a human-readable
path, the exact emitted `r1` Read ref and its half-open range. The block travels with the note if the file moves;
the path is for display/navigation and never replaces the retained reference. Reuse the exact Read-ref parser and
range validation in the [first public contract](#first-public-contract). During note import/indexing, derive CONTROL
citation rows keyed by note `(SourceNamespaceId, SourceId, revision)` for staleness and lookup. Those rows are
rebuildable from the note block; they are not the sole citation binding and do not create a new service or wire
protocol. Parse the block as machine metadata rather than body/name search text so opaque object digests do not
pollute note retrieval; keep its original byte range readable if a user requests it.

The Read ref resolves to its exact `(SourceNamespaceId, SourceId, Prepared ObjectRef, representation)` binding;
the stored range identifies the cited bytes. Compare that target source revision with current state only to mark
the note changed, deleted, unavailable or unchecked. Never retarget an old citation to the latest head. The saved
inputs can be checked for staleness but do not prove that a note found every dependency or that its claims are
supported. An ordinary mutable Markdown link without the block remains navigation, not proof of a cited revision.

Treat a citation from a note to any revision of that same `(SourceNamespaceId, SourceId)` as self-history. Keep
the original ref for history and staleness display, but exclude it from evidence or support counts for that note's
claims across all revisions. A different namespace is a different source even when path and bytes match.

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
