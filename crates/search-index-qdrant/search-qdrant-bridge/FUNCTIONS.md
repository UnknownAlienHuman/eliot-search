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

Compile the locked SDK with real consumers. Source inspection is not build evidence.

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

Shipped constants (model.rs:9-23) and their D1 status:

| Constant | Value | Status |
|---|---|---|
| `MAX_PAGE_POINTS`, `MAX_PAGE_BYTES` | 128 points, 1,048,576 bytes | default batch size for InsertOnly pages; persisted in each pending page, configurable per `BackendLimits`; not a corpus limit |
| `MAX_REQUEST_BYTES`, `MAX_RESPONSE_BYTES` | 1,048,576 and 2,097,152 protobuf bytes | gRPC message sizes (transport pages); a larger result pages or splits across calls, never truncates |
| `MAX_QUERY_BYTES`, `MAX_HITS`, `DEFAULT_HITS` | 4,096 UTF-8 bytes, 64, 10 | defects removed by W3d (paged query input, caller page size); 10 stays the CLI default page |
| `MAX_POINT_TEXT_BYTES` | 65,536 | default maximum text of one point; the unitizer splits longer text on UTF-8 boundaries into more points recorded per range, so no content is refused |
| `MAX_HITS_PER_SOURCE` (backend/query.rs:18) | 2 | defect: replaced by the per-page diversity preference (default 2), deferred hits remain available on later pages |

These are execution limits, not physical/scoring identity. A response wire cap does not claim equal decoded heap
size. Count and field validation apply after bounded decoding as well.

Pure Backend::batch_request_bytes uses the same private SDK encoder as insert_only and actual encoded_len with
the final persisted collection name. Count/per-unit/aggregate lower bounds precede SDK allocation; complete request
size is checked before dispatch. Publication charges its complete durable encoding independently and splits only
between whole units before persisting pages. No handwritten protobuf-size formula or truncated unit is accepted.

The concrete methods are connect, create_generation, verify_schema, insert_only, verify_points, count_exact,
query_text, exists and delete_generation. W3c adds `close_points(collection, ids: &[[u8; 16]], valid_to: u64)`
(one SetPayload request per page of ids, wait=true; a failure after send is UnknownDispatch like insert),
`delete_closed_points(collection, floor: u64)` (one Delete-by-filter `valid_to <= floor`, wait=true) and
extends verify_points to compare `valid_from` and `valid_to` (absent or the exact value) for `validity1` profiles;
the publisher's use is in the [CONTROL delta lifecycle](../../search-control-redb/FUNCTIONS.md#w3c-table-layouts-and-delta-lifecycle). Connection checks authentication without adopting a collection.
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

Follow [local product scope](../../../docs/architecture/LOCAL_SCOPE.md). Accept only a same-host loopback endpoint;
there is no remote endpoint, transport fallback or auto-discovery mode. `Backend::connect(endpoint, api_key,
limits, deadline, cancelled)` (backend.rs:49) takes an endpoint string and nothing else: the bridge contains no
process, lock or file code. Two sources produce that string, chosen by the daemon before connecting:

| Source | When | Server ownership |
|---|---|---|
| Explicit `--qdrant-url URL` | the operator passes it | operator-owned: connect or report the error; never started, adopted, replaced or stopped; no managed-server fallback |
| Managed endpoint `http://127.0.0.1:<grpc_port>` from `qdrant/endpoint` | no `--qdrant-url` | the packaged server that the daemon starts on demand ([algorithm](../../../docs/runtime/QDRANT_NATIVE_WINDOWS.md#managed-start-algorithm), [files](../../search-runtime/search-runtime-owner/FUNCTIONS.md#managed-qdrant-files)) |

**Process and crate.** The `eliot-searchd` daemon (new `bins/eliot-searchd/src/managed_qdrant.rs`) resolves the
endpoint with `managed_qdrant::resolve(root_guard, explicit_url, deadline, cancel) -> Endpoint { url, hosted_by:
Option<ServerId> }` immediately before each `Backend::connect` (published_corpus.rs:752, verified_query.rs:326). It
never runs in the bridge, the CLI or the MCP process; those start the daemon.

**Operations that resolve (and may start) the managed server** when no URL is given: ranked Search and window
opens (verified_query.rs:326 path), Index and watch iterations, publish-prepared and archive-import (into the
destination root). Operations that never touch Qdrant: help/version, inspect/initialize-data-root, Read, raw/Decoded
Exact, retain-file, prepare-source, collect-objects, archive-export, `stop-backend`.

**Code points that today require `--qdrant-url` and change in W2:**

| Where | Today | W2 |
|---|---|---|
| bins/eliot-searchd/src/app/bootstrap.rs:195-214 `PublicationOptions::finish` | `PublishPrepared`/`Index`/`ArchiveImport` fail `publication_selection` without a URL; Search/Session pass an optional endpoint | the endpoint is optional for all five; `PublicationRequest.endpoint` (bins/eliot-searchd/src/app.rs) becomes `Option<String>` |
| bins/eliot-searchd/src/framed_search.rs:96-97 and framed_search/window.rs:73 | a missing endpoint returns `QUERY_ENDPOINT_REQUIRED` | call `managed_qdrant::resolve` and pass its `url`/`api_key`; the code is deleted |
| bins/eliot-searchd/src/published_corpus.rs:750-752 (`api_key()` + `Backend::connect`) | explicit URL and `ELIOT_QDRANT_API_KEY` | `resolve` first; a managed endpoint connects with `api_key = None` |
| bins/eliot-search/src/app.rs:391-418 `validate_request_selection`, :455-509 `PublicationRequest::take_option`, usage lines :1253-1265 | `matches!(command, PublishPrepared \| Index \| Search \| ArchiveImport) != publication.endpoint.is_some()` -> `USAGE_ERROR` | URL optional; usage shows `[--qdrant-url URL]`; `bins/eliot-search/src/app/watch.rs` forwards it only when given |
| bins/eliot-search-mcp/src/entry.rs:33 (`MCP_QDRANT_URL_REQUIRED`), :18 | ranked requests fail without a URL | omit `--qdrant-url` from the daemon argv; delete the error code |
| integrations/eliot-search/scripts/build-packages.ps1 `-QdrantUrl` | optional already (line 156); README says pass it | omit it for the managed default; supplying it bakes the explicit URL |

**Server marker (W2).** The one bridge addition for W2 is

    Backend::ensure_server_marker(&self, server_id: [u8; 16], deadline: Instant, cancelled: &AtomicBool)
        -> Result<(), BackendError>

The name is `eliot-server-` followed by 32 lowercase hex characters, which passes `collection_name` (model.rs:137).
It calls `exists(name)`. When the collection is absent, it sends a `CreateCollection` carrying `collection_name`,
`shard_number: Some(1)`, `replication_factor: Some(1)` and the [physical profile V1](#physical-profile-v1) optimizer
setting `prevent_unoptimized=false`, with no vectors and no payload index. Like every other collection ELIOT
creates, the marker has that setting read back, and then `exists(name) == true` is required. A create that the server refuses because the collection already exists (a
concurrent client) counts as success once `exists` is true; any other failure returns its `BackendError`. The marker
is never recorded in CONTROL, never published and never retired. The publisher deletes only collections named by
its own CONTROL rows, so it never touches the marker.

A loopback client URL does not establish the server's other bindings; keep deployment configuration separate from
application code. Pass an existing API key directly to the SDK only when the local server requires it. Missing or
wrong credentials fail the connection; no key generation, vault, lease, rotation or anonymous retry. No credentials
in argv/status/errors. The managed server is written without an API key. One daemon-owned client serves
publication/query.

**Roots whose current generation lives on an operator server.** An explicit `--qdrant-url` keeps working
unchanged. The same root opened without a URL reaches the managed server, where the current physical collection
does not exist: Search reports `INDEX_REQUIRED`-class "backend has no current generation" (read-only Search never
repairs a missing backend), and the next `index` takes the existing [confirmed-missing-generation](../search-publication/FUNCTIONS.md#confirmed-missing-derived-generation)
route: a fresh never-reused physical generation is built completely on the managed server and committed. The old
operator collection is left untouched: its cleanup obligation carries `hosted_by = 0` (external) and is executed
only by a run that connects with an explicit URL; meanwhile it blocks nothing. No data copy between servers exists.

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
close_points(name, ids page, valid_to = h, wait=true)   # W3c: SetPayload {valid_to: h} on a PointsIdsList
delete_closed_points(name, floor, wait=true)            # W3c: Delete with filter range valid_to <= floor
retrieve_exact_points(name, ids)                         # W3c: also returns valid_from/valid_to for readback
query_text(name, TextQuery, candidate_filter, idf_corpus, response_projection, limit)
collection_info/exists(name)
delete_collection_terminal(name)
```

No generic data-plane trait, provider registry, qualification token, alias manager or bridge mutation ledger.

## W3/W4 point and response shape

SourceCard is an output projection of the versioned published source row, not another table, ID or Qdrant point. Allocate SourceId at catalogue admission, before
retention succeeds. Every source, including empty, binary, unavailable and unsupported content, gets its logical
card and searchable name input from available metadata. Do not fabricate a Source/Prepared ObjectRef.

Publish bounded `name` points for the actual global fields that exist: at W4 only the catalogue basename; W6 adds
headings, W7 PDF title/authors/identifiers and W9 symbols through the same producer. The name producer streams fields into bounded UTF-8 work partitions with exact
field/range/version bindings; it does not concatenate every name into a giant card or truncate a metadata tail.
Keep lexical partitioning independent of model windows. The shared point-evidence lookup selects a tagged Name
location: catalogue-owned metadata pages or the exact Prepared field/structure record. Do not copy Prepared
name text into CONTROL. A genuine body mapping remains separate from a normalized display label.
A name hit is a location/status result; metadata bytes never become invented body evidence. A verified body
excerpt requires an independently nominated body unit.

Body points (`kind` = `body`) retain their exact Source/Prepared/unit/range bindings. Both kinds use the same existing
physical-generation point-ID allocator, validity intervals and sealed source-current-point root. Name-only edits
replace name points; body-only edits replace body points; a shared scope/locator change replaces all affected
points. Publication owns the fixed complete closure. Document count is source_count; count body/name points
separately and derive the remote total by checked addition.

<a id="physical-profile-identity"></a>
### Physical profile identity

A physical profile is a sorted set of feature tokens recorded as a string with the physical generation
(`physical_generations.profile`, for example `"text1+validity1"`; absent = the legacy Stage-2 profile, empty set).
The bridge builds exactly the collection, indexes and payload fields each token implies and verifies them by
readback before a view is installed. Each program adds its own token in the same change, so programs land in any
order and nothing renumbers: `text1` (the BM25 text index above, always), `validity1` (W3c), `bucket1` (W3d:
`candidate_bucket`), `scope1` (W4: kind `name`, scope/locator fields and indexes), `relation1` (W10). W5 vectors are additive slots, not a token. A token
change or removal is an incompatible physical-profile change: the next Index builds a fresh physical generation
through the complete-generation route.

**Shared point projection.** The existing complete-generation publisher (today profile `text1`, payload
`source_id`, `retrieval_text`, optional `source_class`; codec.rs:55-70, schema.rs:12-13) and the planned W3c
source-local publisher write the same projection through the same bridge `PointInput`; neither owns a private
payload. W4, W5, W9 and W10 add kinds/fields to this one table, usable by either publisher.

| Field | Qdrant payload type | Points | Payload index (explicit Cached residency, HNSW off unless stated) | Token |
|---|---|---|---|---|
| `retrieval_text` | string | `body` | text: Code tokenizer, BM25, `Memory::Pinned` (profile above) | text1 |
| `kind` | string `body`, `name` or `relation` | all | keyword; payload-aware HNSW enabled (W5 filters) | validity1 or scope1 (whichever the profile has; both imply it) |
| `source_key` | string, hex of namespace bytes ‖ source bytes | all | keyword (grouping and exact selection) | validity1 or scope1 |
| `valid_from` | integer (i64) = PublicationSeq at birth | all | integer, `range=true`, `lookup=false` | validity1 |
| `valid_to` | integer (i64) = PublicationSeq at close; **absent while the point is open** | all | integer, `range=true`, `lookup=false` | validity1 |
| `name_text` | string, bounded name unit | `name` | text, same params as `retrieval_text` | scope1 |
| `scope_set_id` | integer (u64 allocator, kept below 2^63) | `body`, `name`, `relation` | integer, `lookup=true`; payload-aware HNSW enabled | scope1 |
| `source_locator_key` | string, lossless component-delimited native locator | all | keyword with `prefix=true` set at creation | scope1 |
| `candidate_bucket` | integer, `u32(BLAKE3(16-byte point ID)[0..4])` (exact in the integer type), computed by the codec from `PointInput.id` | all | integer, `range=true` | bucket1 |
| `relation_kind` | string: `link`, `citation`, `definition`, `reference`, `call`, `implementation`, `import`, `commit` | `relation` | keyword | relation1 |
| `relation_producer` | string `<producer>@<identity>`, exactly: `tree-sitter-tags@<grammar crate> <resolved version>` (`tree-sitter-tags@tree-sitter-rust 0.24.2`), `codebase-memory-mcp@<serverInfo.version>` (`codebase-memory-mcp@0.9.0`), `markdown@<structural_profile>` (`markdown@1`), `history@<structural_profile>` (`history@3`). Follow's `producer` and `coverage[].producers` show it verbatim | `relation` | keyword | relation1 |
| `binding` | string: `name_resolved`, `graph_resolved`, `unbound` (code relations; Prepared RELATION `coverage` 1–3). Absent on `citation` and `commit` points (`coverage` 4 `recorded`); history Follow computes `blob_bound`/`path_only` per result by comparing `blob_id` with the file revision's git blob id, never stored | `relation` | keyword | relation1 |
| `strategy`, `confidence` | string; float = the RELATION per-mille value / 1000, at most three decimals ([conversion](../../search-prep/README.md#relation-confidence)): the imported graph's resolver strategy and confidence (`graph_resolved` only) | `relation` | none | relation1 |
| `prepared_ref` | string `r1:<object-format>:<byte-length>:<blake3>` | `relation` | none | relation1 |
| `range_start`, `range_end` | integer, byte range in the Prepared artifact | `relation` | none | relation1 |
| `target_key` | string: links `<collection_id>/<normalized relative path>`; code `name:<target name>` ([lookup](../../search-query/README.md#code-relation-lookup)) | `relation` | keyword | relation1 |
| `target_source_key` | string, set only while the target membership exists in the view | `relation` | keyword | relation1 |
| `fragment` | string, link fragment as authored | `relation` | none | relation1 |
| `path_key`, `blob_id` | string: changed repository-relative path and new git blob id hex, absent for `D` (history `commit` relations, from the record's path line) | `relation` | keyword | relation1 |
| `cited_ref` | string `r1:` ref of the cited Prepared artifact (`citation` only) | `relation` | keyword | relation1 |
| `cited_start`, `cited_end` | integer, cited byte range in that artifact (`citation` only) | `relation` | none | relation1 |
| `ordinal` | integer, 0-based record index inside the note's `eliot-citations` block (`citation` only) | `relation` | none | relation1 |

This table owns the payload names; the [query recipe](../../search-query/README.md#reverse-link-resolution) uses
them unchanged.

**Fields per profile.** A point carries exactly the fields of its profile's tokens:

| Profile | Point fields | `PointInput` (model.rs:102-110) |
|---|---|---|
| `text1` (today's legacy collections) | `retrieval_text`, `source_id`, and `source_class` in classified generations (codec.rs:55-70) | unchanged |
| `text1+validity1` (W3c, before W4) | `retrieval_text`, `kind = "body"`, `source_key`, `valid_from`, `valid_to` once closed, and `source_class` exactly as in classified `text1` generations. `source_id` is replaced by `source_key`; there are no name points yet | `source_namespace_id` (the codec writes `source_key` = lowercase hex of the 16 namespace bytes ‖ 16 source bytes), `valid_from`, `PointBody::Body`; `source_class` stays |
| `+scope1` (W4) | adds `name` points with `name_text`, and `scope_set_id` and `source_locator_key` on every point; drops `source_class` (class comes from the pinned membership pages) | `scope: Some(ScopeInput)`, `PointBody::Name`; `source_class: None` |
| `+bucket1` (W3d) | adds `candidate_bucket` on every point, computed by the codec from `id` | no new field |
| `+relation1` (W10) | adds `relation` points with `name_text` (the target name) and the relation fields above | `PointBody::Relation(RelationInput)` |

**Input shape.** The first program that needs more than today's fields replaces `PointInput` (model.rs:102-110)
with this shape; each later program fills its own parts. The codec (codec.rs:55-70) takes the generation's token
set, the same value `create_generation` received, and writes exactly the fields of the per-profile table. Every
`Some` or present value below is written under the payload key of the same name in the payload table; `None`
writes nothing.

```rust
pub struct PointInput<'a> {
    pub id: [u8; 16],
    pub source_namespace_id: SourceNamespaceId, // -> `source_key` (validity1/scope1)
    pub source_id: SourceId,                    // -> `source_id` (text1 only) and `source_key`
    pub source_class: Option<SourceClass>,      // -> `source_class` (until scope1)
    pub valid_from: u64,                        // -> `valid_from` (validity1); complete builds pass 0
    pub scope: Option<ScopeInput<'a>>,          // scope1
    pub body: PointBody<'a>,                    // -> `kind`
}
pub struct ScopeInput<'a> { pub scope_set_id: u64, pub source_locator_key: &'a str }
pub enum PointBody<'a> {
    Body { retrieval_text: &'a str },           // kind "body"
    Name { name_text: &'a str },                // kind "name" (scope1)
    Relation(RelationInput<'a>),                // kind "relation" (relation1); no `retrieval_text`
}
pub enum RelationKind { Link, Citation, Definition, Reference, Call, Implementation, Import, Commit } // snake_case
pub enum RelationBinding { NameResolved, GraphResolved, Unbound }                                    // snake_case
pub struct RelationInput<'a> {
    pub name_text: &'a str,                     // target name, lexical name lane
    pub relation_kind: RelationKind,
    pub relation_producer: &'a str,
    pub binding: Option<RelationBinding>,       // None for citation and commit
    pub strategy: Option<&'a str>,              // graph_resolved only
    pub confidence: Option<f64>,                // graph_resolved only (per-mille / 1000)
    pub prepared_ref: &'a str,                  // r1:...
    pub range_start: u64,
    pub range_end: u64,
    pub target_key: &'a str,
    pub target_source_key: Option<&'a str>,
    pub fragment: Option<&'a str>,
    pub path_key: Option<&'a str>,              // commit
    pub blob_id: Option<&'a str>,               // commit
    pub cited_ref: Option<&'a str>,             // citation
    pub cited_start: Option<u64>,               // citation
    pub cited_end: Option<u64>,                 // citation
    pub ordinal: Option<u64>,                   // citation
}
```

`valid_to` is never part of the input; `close_points` sets it. `candidate_bucket` is computed from `id`
(`bucket1`).

`source_class` keeps today's keyword index (schema.rs:13) wherever it is present, so the current class-lane
scoring works unchanged until W4. verify_points compares `source_key`, `kind`, `valid_from`, `valid_to` and, when
present, `source_class` for `validity1` profiles.

A `relation` point carries its **target name in `name_text`** (the lexical name lane), so a name query with
`kind` in (`name`, `relation`) finds both; the payload binds the exact source and range and CONTROL
`generation_evidence` repeats the binding under a third tag `Relation`. Qdrant is the relation index: there is no
separate store. Legacy (`text1` only) points have no `kind`: they are `body`.

Beyond the per-profile fields above (from `scope1` on, that excludes `source_class`), do not also store a
namespace ID, SourceId, class or any evidence-routing field: `kind` and the point-ID
lookup in CONTROL select the tagged location. `source_key` is collision-free fixed-width namespace bytes plus
source bytes; validate/decode it once against the CONTROL binding. Never dedupe by content or by SourceId without
its namespace. A point carries a scalar `scope_set_id`, not an array of collections, paths and classes.

**Validity interval.** A point is born open: `valid_from = h` and no `valid_to`. Closing sets `valid_to = h'` by
exact point-ID list (`SetPayload` with a `PointsIdsList`, fixed pages; never by `source_key`, because the
replacement points carry the same `source_key` and must stay open). Both values are integers checked as exact
safe integers `0..=9,007,199,254,740,991` before payload or filter conversion (Qdrant Range bounds are
doubles); readback rejects nonintegral values. The complete-generation publisher writes `valid_from = 0` and no
`valid_to` on every point, so a fresh generation already satisfies the filter.

**The view filter** at captured `(p, g)` is applied identically to every lane (BM25 body, BM25 name, vectors)
and, without the scope selector, as the `idf.corpus` filter:

```text
must:
  - range valid_from <= g
  - filter:                      # nested
      should:
        - is_empty valid_to      # open point
        - range valid_to > g     # closed after g
  - match kind == <lane kind>
  - <scope selector from the scope compiler>   # not part of idf.corpus
```

**Who bumps the profile, and old collections.** The first source-local-capable binary treats a current generation
without the `validity1` token as legacy: it is served unchanged (the Stage-2 query path with no validity filter,
requesting payload `source_id`, which stays valid because that collection is immutable) and never receives a delta.
The next `index` builds a complete generation with the new tokens through the existing complete-generation
route (fresh never-reused physical generation, `valid_from = 0`), commits it, and retires the old collection by
the normal cleanup. Selecting a token set is the publisher's `create_generation(name, tokens)` argument; nothing
else bumps a profile.

Create/read back the text and keyword/integer indexes above with explicit residency; the full
candidate-bucket u32 range is exactly representable by Qdrant's integer payload type. The component-delimited
encoding and proof of relative-root translation belong to the scope owner. A raw string prefix or a filter on an
unindexed field is not the selected path implementation.

Qdrant 1.20 gRPC requires the vectors container to be present even for a vectorless point. Use the official
`PointStruct::new(id, NamedVectors { vectors: Default::default() }, payload)` constructor. It sets the outer
container and named-map oneof, with zero vector entries and no dense/sparse values. Omitting the outer container
is rejected as ExpectedSomeVectors; an absent inner oneof is rejected as NoVectorProvided. This is protocol
framing, not a numeric-vector fallback. The shared actual encoded_len preflight includes these required bytes.
Server conversion/source support and corrected native SDK qualification are separate evidence; an optional
SDK field alone never proves that omission is accepted by the server.

Query explicitly requests `["source_key", "kind"]` from a `scope1` collection, `["source_key", "kind",
"source_class"]` from a `text1+validity1` collection, and `["source_id", "source_class"]` from a `text1`
collection as today:

```rust
.with_vectors(false)
.with_payload(vec!["source_key", "kind"])   // scope1; add "source_class" for text1+validity1
```

Do not return vectors or `retrieval_text`; retained evidence/object reads supply excerpts. Bound response points and
payload bytes before allocation/output.

## Query-scoring profile

The shipped bridge currently multiplies BM25 scores by the source-class factor in each class lane. W4 keeps the
existing factors (`primary=1.0`, `documentation=0.65`, `vendor=0.35`; W11 adds `history=0.65`) as a preference after fixed unit-weight RRF;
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
ranks/batch, because [the group driver (v1.20.0 source)](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/shard/src/grouping/driver.rs)
spends only finite collect/fill rounds. Neither short groups nor short ANN nominations prove corpus absence.

## Scope and IDF

Each lexical lane's `IdfParams.corpus` is the same generation-wide visible population for that kind: body units
for body BM25, name units for name BM25, with the pinned validity filter. Selected collections, relative paths,
class, selector pages and candidate buckets affect candidates only. State this statistics scope explicitly; it
is a selected ranking tradeoff, not selected-union IDF. One ordinary shard keeps one statistics population.

The [Rust client API](https://github.com/qdrant/rust-client/blob/v1.20.0/src/qdrant.rs) accepts one corpus Filter;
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

**Starting state.** Today's create request sends no vectors config at all: `schema::create_collection` leaves
`vectors_config` as `None` (the bridge test at tests.rs:90 asserts `is_none()`). The server then holds its default,
an empty named-vector map (in the inspected v1.20.0 source). Collection readback shows that map either as an absent `vectors_config` or as an empty
`ParamsMap`, and `schema::verify` accepts exactly those two forms (schema.rs:88-91). W5 starts from that state on
every existing collection, populated or not.

For the first semantic profile, and for every later model profile, register a distinct named slot with the Qdrant
Rust client's `CreateVectorNameRequest` / `DenseVectorCreationConfig` (`create_vector_name`), not
`UpdateCollection.vectors_config`. In the server source inspected at tag v1.20.0, `CreateVectorName` inserts the
named definition into `VectorsConfig::Multi`, and adding a dense slot to an empty map is supported. The
populated-collection case remains the required executed check in the evidence table below. After the slot exists,
`schema::verify` must accept a `ParamsMap` that holds exactly the registered slots. A `Single` config is the different unnamed-vector case and is
also converted to a named map while preserving its existing slot. See the server's
[`add_vector_to_config`](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/collection/src/collection/vector_name_schema.rs)
and [`VectorsConfig`](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/collection/src/operations/types.rs), plus
the Rust client's [`CreateVectorNameRequest` and dense creation config](https://github.com/qdrant/rust-client/blob/v1.20.0/src/qdrant.rs)
and [`create_vector_name`](https://github.com/qdrant/rust-client/blob/v1.20.0/src/qdrant_client/points.rs).

For the selected E5 profile, create a 384-dimensional `Cosine` named multivector with the `MaxSim` comparator;
a later slot uses its profile's dimensions/distance. Dense creation carries dimension/distance/multivector
config, not quantization or HNSW settings. Before filling the slot, set its vector-specific `UpdateCollection`
parameters and verify readback: scalar int8 (quantile 1.0, Cached), original vectors Cold, HNSW
`m=16`, `ef_construct=100`, `full_scan_threshold=10000`, `max_indexing_threads=0`, `payload_m=16`,
`inline_storage=false`, graph memory Cached. These are initial engineering settings, not measured optimal values
or data quotas; the donor chooses its documented thread count when zero is selected. Do not use deprecated
on_disk/always_ram fields. Multivectors do not support inline vector storage.

The Qdrant server source (tag v1.20.0, inspected) has [filtered multivector HNSW](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/segment/tests/integration/multivector_filtrable_hnsw_test.rs)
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

#### Slot naming, profile identity and adding a slot

**Identity.** The vector profile JSON, its canonical bytes and `profile_id` are defined once in the
[preparation recipe](../../search-prep/README.md#w5-semantic-passage-preparation) ("Embedding profile identity"). The
full canonical text is stored in CONTROL `published_view_profiles`; Qdrant stores only the slot name.

**Slot name** = `v-` + the first 16 hex characters of `profile_id` (for example `v-3fa2c1d09b7e4a55`): a pure
function of the identity, so two processes derive the same name and a different model, prefix or pooling can never
share a slot. The name is used as the vector key in `create_vector_name`, `update_vectors` and `using`.

**Adding a slot to a populated collection.** The collection already holds lexical points (no vectors). Order:
(1) `CreateVectorName` with the dense multivector config (dims, distance, `MaxSim` comparator) as the one pending
publisher operation (journal the dispatch intent before the call, wait for completion, then read the collection
config back and compare dims/distance/comparator with the identity); (2) `UpdateCollection` for the slot's own
HNSW/quantization (below) and read it back; (3) commit the `published_view_profiles` row at a reserved
`PublicationSeq h > g` selecting this slot; (4) fill vector values with `update_vectors` in foreground Index after
lexical publication, advancing `vector_fill_progress` (resumable on the next Index; W8 later moves the same fill
to the background worker). Points without a value in the slot are searchable lexically and counted as missing, so
a populated collection stays valid at every step.

**Per-slot settings** are set by `UpdateCollection.vectors_config` for that slot only, never as a collection
default: scalar int8 quantization (quantile 1.0, Cached), original vectors Cold, HNSW `m=16`,
`ef_construct=100`, `full_scan_threshold=10000`, `max_indexing_threads=0`, `payload_m=16`, graph memory Cached.
A later model that wants other settings gets its own slot and settings.

**Evidence status** (what is executed versus read from source; the donor-register rows are in
[Qdrant capabilities](../../../docs/audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#qdrant-capabilities-used-by-the-plan)):

| Behavior | Status |
|---|---|
| named multivector `max_sim` + int8, query, hybrid `rrf`; points without vectors searchable and counted missing; validity close by `set_payload` and view filter | executed 2026-12-03/04 on a scratch server (REST; REST over a few points) |
| `update_vectors` over gRPC leaves payload and validity unchanged | executed 2026-12-04 on a scratch collection (1, 2, 3 passages) |
| `CreateVectorName` on an **empty** Multi map | source reading (vector_name_schema.rs) |
| `CreateVectorName` on a **populated** collection (5 vectorless points with payload indexes), a second slot added beside a filled one; per-slot `UpdateCollection` (int8, HNSW `m=16`, `ef_construct=100`) read back; then `update_vectors` on that slot leaving `kind`, `source_key`, `valid_from`, `valid_to` intact; `has_vector` count = filled points only | executed 2026-12-07 over REST on a throwaway Qdrant 1.20.0 (private ports and storage): server behavior, not yet the bridge's gRPC code |
| `update_vectors` batch naming one absent point | executed 2026-12-07: the call fails with `Not found: No point with id …` **after** writing the batch's other points; the filler's recovery rule is in the [preparation recipe](../../search-prep/README.md#w5-semantic-passage-preparation) |
| filtered `QueryPointGroups` (`group_by = source_key`, `group_size=1`) with a MaxSim lane, `exact=false`, `indexed_only=false`, `hnsw_ef=128`, rescoring, and the validity filter above (nested `is_empty`/range) plus `kind` | executed 2026-12-07 (REST): a point closed at 5 is returned at g=4 and excluded at g=6; points without a value and points of another `kind` are never returned |
| filtered/quantized multivector HNSW behavior at scale | upstream source tests only; no ELIOT recall/latency result |

The REST runs establish the server behavior. W5's own tests repeat the same three checks through the bridge's gRPC
client on a throwaway server with private ports and storage, on a collection created by the real
`create_generation`; a difference from the REST result stops W5 until this recipe is corrected. REST request bodies
used: `PUT /collections/{c}/vectors/{slot}` `{"dense":{"size":N,"distance":"Cosine","multivector_config":{"comparator":"max_sim"}}}`
(the undecorated form is rejected), `PATCH /collections/{c}` `{"vectors":{"{slot}":{"hnsw_config":…,"quantization_config":…}}}`,
`PUT /collections/{c}/points/vectors`, `POST /collections/{c}/points/query/groups`. Multivector values must be JSON
floats; integer literals are misparsed as a sparse vector.

### Generation immutability and readiness canary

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

The real TextQuery has a HasId singleton candidate filter, limit 1, whole-generation IDF corpus=None, routing-key-only
payload (`source_id` for `text1`, `source_key` for `validity1`) and vectors=false. Success requires exactly the expected point/source routing and finite positive server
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
server. Without an override the daemon starts and owns the packaged server (see
[Local connection](#local-connection)); the bridge itself holds no process handle and stops nothing. Do not
require the legacy supervisor. Qdrant Edge is not selected.

## Verification

After source changes run locked check/Clippy for the bridge and real publication/query/daemon consumers.
After the connected path exists, distinguish fresh-no-index, valid-empty and missing-current states; then execute vectorless
creation; complete explicit schema/readback; HNSW disabled; Pinned/Cached/Cold profiles; minimal payload/no vectors;
InsertOnly replay/conflict; Code tokenizer document/ranking/filter behavior; k/b validation; any-token TextQuery;
all-token filters; whole/scoped IDF; deterministic canary; cancellation; old-view use; and delete/absence.
R052 changes docs only.
