# Qdrant bridge — exact 1.20 vectorless scoring-text boundary

`search-qdrant-bridge` is the only package allowed to depend directly on `qdrant-client`. Vendor schema/request/
response/filter/point types remain private. Publication and query share one daemon-owned client/runtime.

## Dependency cut

The bridge uses the Rust SDK API introduced in **1.20**. Cargo resolves a compatible SDK from the lockfile.
Startup requires a stable Qdrant server **1.20.0 or later** and verifies authentication. Publication and query
then verify the actual collection profile. The version floor marks availability of the Code tokenizer and BM25
text queries. See the [Windows run](../../../docs/audit/ANALYSIS_REGISTRY.md#qdrant-update-2026-11-17) for measured versions.

Official Rust tag `v1.20.0` provides the selected surface:

- vectorless `CreateCollectionBuilder`; the required zero-entry named-map point container;
- `TextIndexParamsBuilder`, `KeywordIndexParamsBuilder`, `Memory`;
- `CreateFieldIndexCollectionBuilder`;
- `TextQueryBuilder`, `Query::new_text`, `QueryPointsBuilder`;
- `SearchParamsBuilder::idf`;
- `UpsertPointsBuilder::update_mode(UpdateMode::InsertOnly)`;
- explicit payload/vector response selectors.

Compile the exact pinned patch with real consumers. Source inspection is not build evidence.

## Concrete current boundary

The root exports Backend, BackendLimits, PointInput and Hit. The backend privately owns one reusable channel and
runtime and uses the SDK's public generated clients, with finite encoding/decoding caps. The high-level SDK wrapper
sets unlimited response decoding and owns private client callbacks, so it is not used as a cap workaround. No SDK
patch, custom protocol stack, vendor type in a public signature or per-operation runtime is added.

All operations receive the original absolute Instant and AtomicBool. A private bounded wait polls the same pinned
RPC future, not a new attempt, checking cancellation/deadline between bounded timer slices. Each actual request
carries the remaining gRPC timeout. Dropping a dispatched future is not server rollback or termination.

The following concrete ceilings describe the currently shipped bridge only. W3 removes data/result/query-size
ceilings by paging inputs and outputs and by segmenting stored text. Keep a fixed internal point batch and the
8 MiB transport frame as working/page sizes; neither is a maximum result count or a reason to omit later work.
The shipped 64-hit prefix, unit-text/source/object limits and request/response caps are replacement targets,
not selected product limits. Candidate discovery and caller page delivery have separate cursors.

Public ceilings are: complete page 128 points / 1,048,576 bytes, request 1,048,576 protobuf bytes, response 2,097,152
protobuf bytes, query 4,096 UTF-8 bytes, 64 returned hits (CLI default 10), and complete unit text at most 65,536 bytes.
These are fail-only execution ceilings, not physical/scoring identity. A response wire cap does not claim equal
decoded heap size. Count and field validation apply after bounded decoding as well.

Pure Backend::batch_request_bytes uses the same private SDK encoder as insert_only and actual encoded_len with
the final persisted collection name. Count/per-unit/aggregate lower bounds precede SDK allocation; complete request
size is checked before dispatch. Publication charges its complete durable encoding independently and splits only
between whole units before persisting pages. No handwritten protobuf-size formula or truncated unit is accepted.

The concrete methods are connect, create_generation, verify_schema, insert_only, verify_points, count_exact,
query_text, exists and delete_generation. Connection checks authentication without adopting a collection.
verify_points compares IDs, complete text, source ID and the captured class for classified generations, with no
vectors. query_text returns only IDs, source routing, the indexed class and a finite ranking score.
The daemon checks each returned source ID and class against the same pinned CONTROL capture.

BackendError::code is content-free. A possibly dispatched create/insert/delete failure or incomplete wait result
returns UnknownDispatch; publication keeps the durable pending target unserved. Matching readback alone never
clears an unresolved writer. No backend ledger, qualification receipt or automatic fallback is retained.
create_generation is composite: once collection creation succeeds, every subsequent index-request, index-operation
or schema-readback failure also returns UnknownDispatch. It must not let the publisher settle applied=false and
lose the already-created target obligation merely because a later step failed before its own dispatch.

The Rust client connects over gRPC: the ordinary local endpoint is `http://127.0.0.1:6334`, not the REST/health
port 6333. Keep the configured transport/port explicit; no protocol probing/fallback. See the
[official Rust quickstart](https://qdrant.tech/documentation/quickstart/) and
[port definitions](https://qdrant.tech/documentation/installation/#networking). Connect/publication use
ExecutionContext even before any published view exists; only Search adds BM25 scoring.

## Local connection

Follow [local product scope](../../../docs/architecture/LOCAL_SCOPE.md). Accept only the selected same-host
loopback endpoint; there is no remote endpoint, transport fallback or auto-discovery mode. Today the operator owns
server startup, storage and listener configuration, and ELIOT neither starts nor kills that server. An explicit
`--qdrant-url` keeps that meaning. Otherwise [W2](../../../docs/implementation/README.md#w2) has ELIOT start the
packaged server with its own loopback configuration, check that server's identity and stop it only through
`stop-backend` or stopped-root maintenance. A loopback client URL does not establish the server's other bindings;
keep deployment configuration separate from application code.

Pass an existing API key directly to the SDK only when that local server requires it. Missing/wrong credentials
fail the connection; no key generation, vault, lease, rotation or anonymous retry. No credentials in argv/status/errors.
One daemon-owned client serves publication/query. Connect needs execution state, not a view or supervisor binding.

## Connection versus index readiness

| Observed state | Application behavior |
|---|---|
| Plain root, no committed current generation | Connection and first build may proceed. Search reports not indexed yet, not a successful empty result. |
| Committed current generation | Verify its exact collection/schema and matching metadata before installing the view. |
| Current metadata names a missing/incompatible/corrupt collection or evidence | Refuse serving that view; report the cause. Never adopt an arbitrary collection or silently treat it as a fresh root. |
| Verified committed empty generation | It is a valid view; an empty result may be genuine. Distinguish this from a failed or unfinished build. |
| Connection/version/auth failure | Report backend unavailable/incompatible; no local search fallback or readiness receipt. |

Absence of current does not imply that no build is pending. Resolve existing pending/uncertain effects through
the publisher before replacement; reconnecting must not allocate another generation by itself.
Derive these states from root/current/view metadata; do not create a readiness service or durable state machine.
Foundation help/version/root inspection do not require Qdrant. An explicit later rebuild uses the publisher and
retained source; connect must not erase state or run an implicit rebuild.

## Physical profile V1

Stage 2 creates one vectorless one-shard collection and one scoring text field. Use exact builder semantics:

```rust
let text = TextIndexParamsBuilder::new(TokenizerType::Code)
    .lowercase(true)
    .ascii_folding(false)
    .phrase_matching(false)
    .disabled_stemmer()
    .enable_hnsw(false)
    .memory(Memory::Pinned)
    .bm25_scoring()
    .build();

CreateFieldIndexCollectionBuilder::new(collection, "retrieval_text", FieldType::Text)
    .field_index_params(text)
    .wait(true)
```

Verify readback shows:

```text
tokenizer=Code
lowercase=true
ascii_folding=false
phrase_matching=false
stemmer=Disabled
stopwords=None
min/max token length=None
nested=None
scoring=BM25
enable_hnsw=false
memory=Pinned (Stage 2)
```

Text/keyword payload indexes default HNSW to true and memory to Pinned; omission is not accepted as a profile.
Stage 3A may select `Pinned`, `Cached` or `Cold` per declared corpus class, but it sets and measures the choice
explicitly. An incompatible text-index/physical resource-profile change creates a fresh generation. W5's additive
named-vector slots are a compatible schema extension and do not by themselves force a new generation; existing
slots are immutable and remain available to views that selected them.

Stage 2 has one file and no candidate filter, so it creates no ceremonial source/access indexes. Stage 3A creates
only filter indexes used by real scope clauses. Exact keyword indexes use `KeywordIndexParamsBuilder` with
`enable_hnsw(false)`, explicit memory and no prefix/tenant optimization unless a concrete query shape requires it.

Do not use deprecated `on_disk`, dummy vectors, sparse vector schema, custom shards or aliases.

## Private operations

```text
connect(endpoint, optional actual key, bounded transport, ExecutionContext)
create_vectorless_generation(name, exact physical profile)
create_scoring_text_index(field, exact params)
create_required_filter_indexes(exact params)
insert_only_points(name, fixed bounded batch, wait=true)
retrieve_exact_points(name, ids)
query_text(name, TextQuery, candidate_filter, idf_corpus, response_projection, limit)
collection_info/exists(name)
delete_collection_terminal(name)
```

No generic data-plane trait, provider registry, qualification token, alias manager or bridge mutation ledger.

## W3/W4 point and response shape

The selected W4 point schema represents source identity, source metadata and prepared body as separate facts.
Allocate each stable `SourceId` at catalogue admission, before acquisition/retention succeeds. Every catalogued
source gets exactly one `source_card`, including sources with no Source head/ObjectRef, empty files, binary or
unsupported content, and preparation/extraction gaps. A no-head card has the source identity, name, memberships
and explicit status, but no fabricated Source/Prepared ObjectRef. Each saved prepared unit gets a separate `unit`
point. A source card has no fabricated body text, passage vector or excerpt; a metadata-only name hit returns only
the location(s) of memberships that matched the request and the source status. Units route to evidence through
the exact pinned `(source_namespace_id, source_id, point_id)` row. Never merge equal content across independent
namespaces as one source.

```text
retrieval_text                      # unit only
name_text                           # source-global basename/title/authors/identifiers; never membership paths
kind                                # source_card | unit
source_namespace_id
source_id
source_key                          # canonical hex of namespace bytes || source bytes
candidate_bucket                    # u32(BLAKE3(stable 16-byte point ID)[0..4]) as Qdrant integer
memberships: [
  { collection_id, relative_path, source_class }
]
valid_from / valid_to                # same published-view semantics on every lane
source_status / source metadata     # source card only, source-specific
prepared routing fields             # unit only
passages(profile_slot)                # one named multivector per profile, unit only
```

Use the stable `CollectionId`, not the mutable collection label, in each membership. Because path and class
belong to a particular collection membership, represent them together inside each membership object. Qdrant's
`NestedCondition` must correlate every requested `collection_id`, `relative_path` and `source_class` predicate
against one object in the `memberships` array. Separate conditions on parallel arrays can match collection A
with path/class from collection B and leak a source outside the requested scope; see Qdrant's
[nested-filter correlation example](https://qdrant.tech/documentation/tutorials-search-engineering/index-dynamic-payloads/#tie-key-to-value-with-a-nested-filter).
Create the exact integer/keyword/nested payload indexes used by the selected scope and verify their readback.
Do not clone body points per collection membership. The source card and each unit carry the membership payload
needed to filter that point; identity remains one namespace/source pair.

`source_key` is a fixed-width, collision-free encoding of the two 16-byte identity values; grouping or deduping
by `source_id` alone can merge unrelated roots. Within one namespace, attach every matching membership to the
same source/card/unit identity. Paths/classes are per-membership values, not properties of the content cache.
`candidate_bucket` hashes the immutable generation-bound point ID (not its raw prefix: current point IDs share
the generation sequence in their leading bytes). The full 32-bit space is exactly representable by Qdrant's
signed 64-bit integer payload type.

Qdrant 1.20 gRPC requires the vectors container to be present even for a vectorless point. Use the official
`PointStruct::new(id, NamedVectors { vectors: Default::default() }, payload)` constructor. It sets the outer
container and named-map oneof, with zero vector entries and no dense/sparse values. Omitting the outer container
is rejected as ExpectedSomeVectors; an absent inner oneof is rejected as NoVectorProvided. This is protocol
framing, not a numeric-vector fallback. The shared actual encoded_len preflight includes these required bytes.
Server conversion/source support and corrected native SDK qualification are separate evidence; an optional
SDK field alone never proves that omission is accepted by the server.

Query explicitly requests:

```rust
.with_vectors(false)
.with_payload(vec!["source_namespace_id", "source_id", "source_key", "kind"])
```

Do not return vectors or `retrieval_text`; retained evidence/object reads supply excerpts. Bound response points and
payload bytes before allocation/output.

## Query-scoring profile

The shipped bridge currently multiplies BM25 scores by the source-class factor in each class lane. W4 keeps the
existing factors (`primary=1.0`, `documentation=0.65`, `vendor=0.35`) as a preference after fixed unit-weight RRF;
it does not use class as an RRF lane weight. For one bounded batch, compute RRF with `k=2`, then apply the class
factor once using the pinned catalogue membership facts that match this request's exact scope. When a source has
several matching classes, choose its highest-preference matching class deterministically. Apply explicit class
filters to the same correlated membership. Classify by path relative to that collection root, not absolute-path
ancestors.

Index schema and query BM25 parameters are distinct. Stage 2 fixes query-time:

```text
k=1.2
b=0.75
```

Client validates finite `k >= 0` and finite `0 <= b <= 1` before building `TextQuery`. Changing only k/b does not
rebuild the collection; capture the query profile in `RequestContext`. Do not set a baseline score threshold.

The legacy classified layout adds a scalar `source_class` index. W4 makes class a field of each nested
membership, because a source can be present at different paths/classes in overlapping collections. Classify the
path relative to that membership's collection root; an ancestor outside the root cannot make the source vendored.
Index the nested class field used by the candidate filter and validate that each returned source matches the
same membership object that matched the request.

The post-fusion class preference does not create a separate physical corpus or redefine source identity. Each
candidate lane filters the requested nested membership before nomination and uses the same base population in
`idf.corpus`. A query bucket or caller path prefix narrows candidates only; it never changes the BM25 population.
Keep the current legacy scalar profile readable until its normal publication replacement completes.

The shipped `MAX_HITS_PER_SOURCE` prefix and Query Groups refill path are legacy. W4's document result is the
independent source card; body and semantic nominations remain unit results until the result owner maps them to
their exact source identity. Passage mode may use a per-page/batch diversity target (default two) to show other
sources first, but every deferred nomination remains on the continuation spool and becomes visible later; it is
not a window-wide cap. Document mode counts one card per source identity. Qdrant Query Groups has no offset
pagination, so it does not back the continuing document stream. The adaptive bucket frontier and ID-keyset
singleton Scroll live in the [window owner](../../search-query/search-continuation/FUNCTIONS.md#selected-w3w4-continuation-contract).

`TextQuery` ranks documents containing any query token. A full-text `MatchText` filter requires all filter-query
subwords in any order. With Code tokenizer, ranking queries also receive joined camel/snake tokens while filters
receive subwords only. Therefore typed required/excluded text filters are not exact identifiers or phrases.

<a id="document-discovery-cutover"></a>
## Document grouping

Selected in [W4](../../../docs/implementation/README.md#w4), name/document discovery searches the independent
`source_card` points through the `name_text` BM25 lane. A known full path resolves through the catalogue; a name
hit on a card with no prepared body returns metadata/status only, never a fake excerpt or read range. Body and
semantic lanes search `unit` points. Each lane applies the same view and selected nested-membership filter before
its bounded nomination call. A source card is one result per `(source_namespace_id, source_id)`, not one result
per collection membership or content digest.

Resolve an exact full path, exact basename or path-prefix request through the pinned catalogue and selected
membership before ranked discovery. Preserve every ambiguous match as an explicit candidate; do not choose by
BM25 score, and preserve catalogue-path provenance separately from a `name_text` lane match. The fuzzy `name_text`
lane contains source-global basename/title/authors/identifier text, not membership-relative paths. In document
mode, reduce each body/semantic ranked list to its first point per
`source_key` before RRF; its first/best unit is the optional passage evidence for that source card. Fuse
name/body/semantic lane ranks by `source_key`, never by their different Qdrant point IDs. Extra high-ranked units
from one source must not increase that source's RRF score. In passage mode, fuse body and semantic lanes by unit
point ID; the name lane is a document/navigation result and does not enter the passage RRF score.

Use bounded query-text windows for arbitrarily long input; record each exact UTF-8 byte range and, for the E5
lane, split with the selected tokenizer so prefix, special tokens and text fit within 512 input tokens. Run one
bounded batch for each query window and continue through all windows before claiming query coverage. `QueryPoints`
RRF exposes a fused score, not the identity of each contributing prefetch lane. Use the official
[QueryBatchPoints API](https://api.qdrant.tech/api-reference/search/query-batch-points) to fetch the bounded
name/body/semantic lists independently in one request. The bridge returns those lists and the query result owner uses
Qdrant's default RRF exactly (`sum(1 / (2 + rank0))`, zero-based rank), with unit lane weights and stable
result-identity tie-breaking (source key for documents, point ID for passages). In document mode, reduce each lane to the first point per `source_key` at its original
returned rank before fusion; passage mode fuses body/semantic lanes by unit point ID and treats name cards as
separate navigation results. Apply the matching-membership source-class factor once after fusion and then use a
stable ID tie-break. Keep one private combiner in that result owner; the bridge does not repeat fusion or class
weighting. This combiner does not implement lexical or semantic scoring. Preserve lane
membership/rank as provenance; never infer a lane from the fused score or words in the displayed excerpt. Scores
are comparable only inside one batch. The result owner preserves final rank/page order and truthful signal
provenance.

## Scope and IDF

For each lexical lane, the IDF base is the selected collection union and pinned validity view intersected with
that lane's relevant point kind (`unit` for body, `source_card` for name). Candidate filtering adds the exact
selected correlated membership and request-only path/class/kind/bucket narrowing. Thus a bucket partition or
caller path scope never shrinks the base statistics population. If the base is the entire physical collection,
omit redundant base clauses, not request-only filters. Explicit empty returns without RPC; unknown/incomplete
selection never widens. The
[scope owner](../../search-query/search-access/FUNCTIONS.md) defines selection, not grants or restricted users.
Every actual filter field is indexed. One ordinary shard keeps one BM25 statistics population. Qdrant's
`IdfParams.corpus` takes a `Filter` defining the points used for IDF; keep the bucket out of it
([current generated Rust API](https://docs.rs/qdrant-client/latest/src/qdrant_client/qdrant.rs.html)).

## Stage 2/3A immutable generation

```text
create exact vectorless collection
→ create/verify scoring text index
→ create/verify only required filter indexes
→ InsertOnly fixed point batches with wait=true
→ exact point/payload/count/schema readback
→ deterministic TextQuery canary with expected order
→ return settled generation observation
```

This is the fresh-generation path. After [W3](../../../docs/implementation/README.md#w3), per-source publication
updates the current collection through validity intervals. W5 adds a named passage-vector schema slot to that
collection and fills point values incrementally; this compatible extension leaves its text projection, point IDs,
payloads and earlier vector slots intact.

### W5 named vector slots

Stage 2 creates a vectorless collection whose Qdrant `VectorsConfig` is `Multi(empty)`. For the first semantic
profile, and for every later model profile, register a distinct named slot with the pinned Qdrant 1.20 client
`CreateVectorNameRequest` / `DenseVectorCreationConfig` (`create_vector_name`), not `UpdateCollection.vectors_config`.
The Qdrant 1.20.0 server applies `CreateVectorName` by inserting the named definition into `VectorsConfig::Multi`;
adding a dense slot to an empty map is supported. A `Single` config is the different unnamed-vector case and is
also converted to a named map while preserving its existing slot. See the server's
[`add_vector_to_config`](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/collection/src/collection/vector_name_schema.rs)
and [`VectorsConfig`](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/collection/src/operations/types.rs), plus
the pinned Rust client's [`CreateVectorNameRequest` and dense creation config](https://github.com/qdrant/rust-client/blob/v1.20.0/src/qdrant.rs)
and [`create_vector_name`](https://github.com/qdrant/rust-client/blob/v1.20.0/src/qdrant_client/points.rs).

For the selected E5 profile, create a 384-dimensional `Cosine` named multivector with the `MaxSim` comparator;
a later model slot uses its own profile's declared dimensions and distance. The dense
creation config carries dimension, distance and multivector config, but not scalar quantization. Configure that
named vector's int8 scalar quantization through the vector-specific `UpdateCollection` parameter diff, then read
back and verify the exact slot schema and quantization. Treat slot creation/configuration as a publisher-owned
pending external effect: resolve any uncertain outcome and verify exact readback before a publication metadata
view selects the profile. Do not add a bridge mutation ledger. Once selected, populate or refresh vector values
with `update_vectors`; it changes vector values only, leaving payload and validity intervals unchanged. Missing
values remain truthful partial semantic coverage while the background work proceeds.

An older view queries its recorded named slot. It must accept extra registered compatible slots and must not remove
or reinterpret its own slot when a new profile is added. Retain each prior slot and model artifact until existing
publication/view pins no longer reference them; the current, pending and live-window ownership contract is in the
[W5 profile recipe](../../search-prep/README.md#w5-semantic-passage-preparation).

Readback alone does not prove scorer/index wiring. The text projection and physical resource profile are immutable
once visible; a selected-state change that is incompatible with them creates a new never-reused collection.
Additive W5 named-vector slots are the explicit compatible extension above. The current Stage 2/3A fresh-generation
path uses generation-bound IDs; W3 adds publication validity without an occurrence-matching platform. Initial
build retry repeats identical InsertOnly input and accepts only exact matching readback. An unaccepted candidate
collection is never served or name-reused; W3 preserves the last committed view under its pending-effect rules.

The publication readiness operation is verify_canary(name, expected PointInput, saved query word, original
deadline/cancellation). It is independent of user search and validates one actual saved unit identifier,
not a locally reproduced token stream. The identifier is a complete bounded Unicode alphanumeric/underscore run
containing an alphanumeric character, with no adjacent alphanumeric character or underscore. Under the selected profile, the official
Code tokenizer uses the same subword/joined path for documents and ranking queries, with no stopword/stemmer/
length clipping. Source: Qdrant commit 222b2e44ab1c3f17e8246396ead6558e45041df7,
tokenizers/code.rs:10-25,87-116,133-150; tokenizers/mod.rs:262-266; tokenizers/tokens_processor.rs:55-62.

The real TextQuery has a HasId singleton candidate filter, limit 1, whole-generation IDF corpus=None, source_id-only
payload and vectors=false. Success requires exactly the expected point/source routing and finite positive server
score. Singleton order makes no tie assumption. Empty/nonpositive results return ReadinessNotProven; they never
prove a tokenless corpus or permit publication. The publisher can independently establish tokenlessness only
from all actual retained units: CodeTokenizer emits no tokens for separators/underscore-only runs. This is not
inferred from an empty response. Text with alphanumeric characters but no known bounded identifier remains
readiness-unproven. A true zero-point generation instead requires exact zero count plus complete saved
inventory/evidence/schema validation, without a sentinel or readiness RPC. User query_text belongs to search.

Qdrant text statistics can include stale updated/deleted data until segment optimization. Stage 3B deletes closed
points after each publication, so that window stays short, and checks mutation readback.

## Cleanup and process boundary

Delete a retired collection only after publication proves no durable/current/pending/future target, live guard or
unresolved attempt can use it. Delete terminally, verify exact absence, never reuse name and retain cleanup row on
uncertainty. Logical absence is not physical erase proof.

An explicitly configured local endpoint is used when it answers; otherwise the server ELIOT starts on demand
([W2](../../../docs/implementation/README.md#w2)). Do not require the legacy supervisor. Qdrant Edge is not selected.

## Verification

After source changes run locked check/Clippy for the bridge and real publication/query/daemon consumers.
After the connected path exists, distinguish fresh-no-index, valid-empty and missing-current states; then execute vectorless
creation; complete explicit schema/readback; HNSW disabled; Pinned/Cached/Cold profiles; minimal payload/no vectors;
InsertOnly replay/conflict; Code tokenizer document/ranking/filter behavior; k/b validation; any-token TextQuery;
all-token filters; whole/scoped IDF; deterministic canary; cancellation; old-view use; and delete/absence.
R052 changes docs only.
