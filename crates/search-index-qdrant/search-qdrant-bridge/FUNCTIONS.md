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

The selected W2/W3 profile explicitly sets and verifies collection
`optimizer_config.prevent_unoptimized=false`; managed startup also pins `cluster.enabled=false` in its server
configuration. Do not infer those settings from current defaults. This keeps newly written unoptimized points
eligible and makes owned-server restart synchronously recover its complete WAL before serving. The
[publisher's managed-server fence](../search-publication/FUNCTIONS.md#managed-server-dispatch-fence) additionally
requires root/request drain, actual process death, exact ownership and post-recovery readback; readiness alone
is not a dispatch fence. These are selected changes, not claims about already implemented managed startup.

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

SourceCard is an output projection of the versioned published source row, not another table, ID or Qdrant point. Allocate SourceId at catalogue admission, before
retention succeeds. Every source, including empty, binary, unavailable and unsupported content, gets its logical
card and searchable name input from available metadata. Do not fabricate a Source/Prepared ObjectRef.

Publish bounded `name_unit` points for the actual global basename, title, authors, identifiers and later
heading/symbol names. The name producer streams fields into bounded UTF-8 work partitions with exact
field/range/version bindings; it does not concatenate every name into a giant card or truncate a metadata tail.
Keep lexical partitioning independent of model windows. The shared point-evidence lookup selects a tagged Name
location: catalogue-owned metadata pages or the exact Prepared field/structure record. Do not copy Prepared
name text into CONTROL. A genuine body mapping remains separate from a normalized display label.
A name hit is a location/status result; metadata bytes never become invented body evidence. A verified body
excerpt requires an independently nominated body unit.

Body `unit` points retain their exact Source/Prepared/unit/range bindings. Both kinds use the same existing
physical-generation point-ID allocator, validity intervals and sealed source-current-point root. Name-only edits
replace name points; body-only edits replace body points; a shared scope/locator change replaces all affected
points. Publication owns the fixed complete closure. Document count is source_count; count body/name points
separately and derive the remote total by checked addition.

```text
retrieval_text                      # body unit only
name_text                           # bounded name unit only; never membership paths
kind                                # name_unit | unit
source_key                          # canonical hex of namespace bytes || source bytes
scope_set_id                        # immutable CONTROL set of (CollectionId, source_class)
source_locator_key                  # lossless native component key, not display text
candidate_bucket                    # u32(BLAKE3(stable 16-byte point ID)[0..4])
valid_from / valid_to                # same published-view semantics on every lane
passages(profile_slot)              # named MaxSim vectors for this bounded body/name unit
```

`source_key` is collision-free fixed-width namespace bytes plus source bytes; validate/decode it once against
the exact CONTROL binding. Do not also store its component namespace/source IDs or another evidence-routing
payload: `kind` and the point-ID lookup already select the tagged location. This W3/W4 schema replaces the
Stage-2 source_id payload through the normal physical-profile change. Never dedupe by content or by SourceId
without its namespace. A point carries a scalar set ID, not an unbounded array of every collection,
relative path and class. Authoritative memberships and interned sets are paged in CONTROL. The
[scope compiler](../../search-query/search-access/FUNCTIONS.md#bounded-scope-compilation) produces bounded exact
set/locator predicates or source-key pages, preserving collection/path/class correlation. It never clones body
points per membership or assumes Qdrant can join another collection/table.

Create/read back the W4 text and keyword/integer indexes with explicit Cached residency, including `scope_set_id`, `source_key`, `kind`, validity
and `candidate_bucket`. In the W4 physical profile, enable payload-aware HNSW for `scope_set_id` and `kind`
so W5 can use those existing filter indexes; other filter indexes keep it explicitly disabled. The Stage-2
profile is replaced normally when these fields arrive. `source_locator_key` uses a keyword index with prefix support enabled at creation;
component-delimited encoding and proof of relative-root translation belong to the scope owner. A raw string
prefix or a filter on an unindexed field is not the selected path implementation. The full candidate-bucket
u32 range is exactly representable by Qdrant's integer payload type.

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

The legacy classified layout has a scalar `source_class`; W4 replaces it with the immutable set binding and
pinned per-membership facts. Class comes from paths relative to the corresponding collection root. Every lane
uses the same compiled exact selector and validity, and only matching memberships supply the post-fusion class
preference. Keep the old physical profile readable until normal replacement completes.

The shipped `MAX_HITS_PER_SOURCE` prefix is removed. Document nomination groups by source before the bounded
result limit; passage diversity only defers entries on the continuing spool. The
[window owner](../../search-query/search-continuation/FUNCTIONS.md#ranked-nominations-and-document-diversity)
owns group-underfill probing, bucket splitting and ID-keyset singleton Scroll. QueryGroups itself has no
continuation offset and has finite internal rounds; it is not the total document stream.

`TextQuery` ranks documents containing any query token. A full-text `MatchText` filter requires all filter-query
subwords in any order. With Code tokenizer, ranking queries also receive joined camel/snake tokens while filters
receive subwords only. Therefore typed required/excluded text filters are not exact identifiers or phrases.

<a id="document-discovery-cutover"></a>
## Document grouping

W4 searches bounded name units through `name_text` and body units through `retrieval_text`. W5 adds separate
name/body semantic lanes using the captured compatible named slot. All lanes apply the same compiled selector,
pinned validity and their exact kind before nomination. Names from a source without body text remain searchable
by words or available metadata meaning; they do not claim a body excerpt. Exact full path/basename and directory
component/prefix lookup use the pinned catalogue first and preserve every ambiguity. Near spelling is not a
capability guaranteed by either Code tokenization or E5.

For document mode, call `QueryPointGroups` independently for each active lane with `group_by=source_key`,
`group_size=1`, `limit=B`; return independent ranked groups and their nominated point IDs. This prevents B units
of one large file from exhausting the initial candidate list. Return groups and their original ranks unchanged;
[continuation](../../search-query/search-continuation/FUNCTIONS.md#ranked-nominations-and-document-diversity)
owns fusion and preferences. The bridge adds no second combiner.

For passage mode, `QueryBatchPoints` supplies independent bounded point lists; name-unit results are separate
navigation. Pack ready ordinary lane/probe tasks in one bounded batch and retain its response-index-to-task map;
each subquery keeps its own query/filter. Group calls remain separate. Preserve lane/rank provenance and query-window/selector/batch
identity. Never infer a contributing signal from Qdrant's already-fused score. An all-short group batch triggers
the window owner's same-filter raw-point saturation probe before an interval can end; that probe has its own
ranks/batch, because [the pinned group driver](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/shard/src/grouping/driver.rs)
spends only finite collect/fill rounds. Neither short groups nor short ANN nominations prove corpus absence.

## Scope and IDF

Each lexical lane's `IdfParams.corpus` is the same generation-wide visible population for that kind: body units
for body BM25, name units for name BM25, with the pinned validity filter. Selected collections, relative paths,
class, selector pages and candidate buckets affect candidates only. State this statistics scope explicitly; it
is a selected ranking tradeoff, not selected-union IDF. One ordinary shard keeps one statistics population.

The [pinned Rust API](https://github.com/qdrant/rust-client/blob/v1.20.0/src/qdrant.rs) accepts one corpus Filter;
QueryBatch does not page the filter input, and lookup APIs do not provide a CONTROL membership join. Therefore
large unions use the scope owner's bounded selector cursor with fixed statistics, not a giant repeated MatchAny,
per-page IDF or a silent whole-corpus candidate query. Unknown/empty selection never widens. Fields need their
actual indexed producers; bounded response size alone does not bound all server search/statistics work.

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
a later slot uses its profile's dimensions/distance. Dense creation carries dimension/distance/multivector
config, not quantization or HNSW settings. Before filling the slot, set its vector-specific `UpdateCollection`
parameters and verify readback: scalar int8 (quantile 1.0, Cached), original vectors Cold, HNSW
`m=16`, `ef_construct=100`, `full_scan_threshold=10000`, `max_indexing_threads=0`, `payload_m=16`,
`inline_storage=false`, graph memory Cached. These are initial engineering settings, not measured optimal values
or data quotas; the donor chooses its documented thread count when zero is selected. Do not use deprecated
on_disk/always_ram fields. Multivectors do not support inline vector storage.

Pinned Qdrant 1.20 has [filtered multivector HNSW](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/segment/tests/integration/multivector_filtrable_hnsw_test.rs)
and [quantized multivector HNSW](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/segment/tests/integration/multivector_quantization_test.rs).
Do not disable the main graph (`m=0`) based on the course's broader ColBERT advice or claim MaxSim always scans.
Conversely, [dispatch](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/segment/src/index/hnsw_index/hnsw/read_view/dispatch.rs)
can choose a plain scan for small cardinality, absent indexes or exact search; `limit=B` is no upper bound on
comparisons. Query with explicit `exact=false`, `indexed_only=false` (newly filled vectors remain eligible) and
`hnsw_ef=128`; use quantization with rescoring enabled and oversampling 1.0 initially. Record settings and actual
index readiness with latency/recall later; these source facts are not an ELIOT scale result. Treat slot creation/configuration as a publisher-owned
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

Qdrant text statistics and optimization can change observed ranking. Stage 3B reclaims closed points only below
the safe live-view floor; long views may retain them. Do not promise immediate cleanup or frozen BM25 scores.

## Cleanup and process boundary

Delete a retired collection only after publication proves no durable/current/pending/future target, live guard or
unresolved attempt can use it. Delete terminally, verify exact absence, never reuse name and retain cleanup row on
uncertainty. Logical absence is not physical erase proof.

An explicit local endpoint is connect-or-error; never adopt, start a replacement for, or stop that external
server. Without an override, [W2](../../../docs/implementation/README.md#w2) starts the packaged owned server.
Do not require the legacy supervisor. Qdrant Edge is not selected.

## Verification

After source changes run locked check/Clippy for the bridge and real publication/query/daemon consumers.
After the connected path exists, distinguish fresh-no-index, valid-empty and missing-current states; then execute vectorless
creation; complete explicit schema/readback; HNSW disabled; Pinned/Cached/Cold profiles; minimal payload/no vectors;
InsertOnly replay/conflict; Code tokenizer document/ranking/filter behavior; k/b validation; any-token TextQuery;
all-token filters; whole/scoped IDF; deterministic canary; cancellation; old-view use; and delete/absence.
R052 changes docs only.
