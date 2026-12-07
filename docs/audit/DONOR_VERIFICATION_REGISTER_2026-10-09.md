# Donor evidence register

Inspected APIs, selected design, installed dependencies and executed behavior are separate facts.
Update the affected row with source/version/features/date when code adopts it; do not scan every donor each task.
[Previous register](https://github.com/UnknownAlienHuman/eliot-search/blob/6ae24197a1be8695ede5bb7d12dfaf97f5bca1fc/docs/audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md)
preserves the detailed earlier investigations. They are not new runs or current release claims.

<a id="installed-selected-and-optional"></a>
<a id="typed-configuration-donor-boundaries"></a>
## Main dependency baseline

Checked on 2026-12-03 against main `497b8fd67f79c2b732810f346e25019714778e50`,
[Cargo.toml](../../Cargo.toml), [Cargo.lock](../../Cargo.lock) and actual consuming source.
These are installed versions, not a claim that every dependency is the latest upstream release.

| Area | Installed / selected distinction |
|---|---|
| Qdrant client | Lock 1.20.0, direct Code/BM25 through the concrete bridge; workspace permits compatible 1.20 updates |
| redb | Vendored 4.5.0; typed control metadata/read snapshots, with [local patch provenance](../../vendor/redb/ELIOT_VENDOR.md) |
| Tokio / MCP | Tokio 1.54.1; rmcp 3.12.1 with server/macros/transport-io; actual consumers select runtime/I/O features |
| Markdown / XML | No pulldown-cmark or quick-xml package in this lock; current preparation is UTF-8 identity, not structural Markdown/XML |
| TOML | Typed toml 0.9.12+spec-1.1.0; toml_parser 1.1.7+spec-1.1.0 is transitive, not a separate selected config architecture |
| File walking / globs | Patched ignore 0.4.34; lock globset 0.4.22; existing acquisition consumers own their scope |

Do not interpret transitive crate presence as a connected feature. At adoption inspect exact API, features,
MSRV, license, advisories and artifact requirements; regenerate the lock with the consuming code, not in this docs cut.

On 2026-12-06 the exact `=` requirements were removed and the lock moved to the newest compatible releases
(rmcp 3.12.1, tokio 1.54.1, blake3 1.8.9, globset 0.4.22; rmcp no longer pulls chrono). The patched vendored forks
stay redb 4.5.0 (upstream 5.0.1 is a major release) and ignore 0.4.34 (upstream 0.4.35). Newer incompatible
releases of direct dependencies are not adopted yet: toml 1.x, windows-sys 0.101 and getrandom 0.4 in CONTROL.
Versions follow the [no-pin rule](../implementation/WORKING_GUIDE.md#no-version-pins).

<a id="plain-object-publication-donor"></a>
## Local lock and no-clobber publication — R062

Primary documentation read 2026-10-29:

| Source | Selected use and limits |
|---|---|
| [std File::try_lock](https://doc.rust-lang.org/std/fs/struct.File.html#method.try_lock), stabilized in 1.89 | One cooperating-process root lock; retain the same opened lock file. Platform semantics are not hostile-user protection. |
| [tempfile 3.27.0 NamedTempFile](https://docs.rs/tempfile/3.27.0/tempfile/struct.NamedTempFile.html#method.persist_noclobber) | Private final-parent stage and no-overwrite publication; may leave a stage link, is path-based, and does not establish universal crash durability. |

[Root](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#owned-metadata-stages) owns the selected
algorithm. The root owner consumes tempfile as a caret requirement. No dependency/source change or compiler/platform run occurred here.
The old custom Win32/NT finalizer and ancestor-lock investigation is historical: the explicit one-account private-
directory scope does not promise resistance to a hostile process with the same OS privileges.

<a id="qdrant-120-direct-bm25"></a>
## Qdrant scoring text

[Lexical](../../crates/search-lexical/FUNCTIONS.md) owns text/physical/query profiles;
[bridge](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md) owns SDK mapping and readback.
Earlier primary references: [client v1.20.0](https://github.com/qdrant/rust-client/releases/tag/v1.20.0),
[text-index builder](https://github.com/qdrant/rust-client/blob/v1.20.0/src/builders/text_index_params_builder.rs),
[text-query builder](https://github.com/qdrant/rust-client/blob/v1.20.0/src/builders/text_query_builder.rs).
These are retained inspection links, not reverified releases in R062. Rust gRPC normally uses 6334, not REST 6333;
use the configured same-host endpoint. Compile/run the exact adopted client/server together at implementation.

<a id="markdown-offset-iterator-released-fix-not-yet-adopted"></a>
## Markdown OffsetIter

The old R031 run belongs to the historical branch; current main has no Markdown parser dependency.
On 2026-12-03 inspected released [pulldown-cmark 0.13.6](https://github.com/pulldown-cmark/pulldown-cmark/releases/tag/v0.13.6)
(2026-10-30), commit `014b61d38d235f382935bb676bab872b7680afa2`:
[OffsetIter/code and offset cases](https://github.com/pulldown-cmark/pulldown-cmark/blob/014b61d38d235f382935bb676bab872b7680afa2/pulldown-cmark/src/parse.rs),
[heading/link events](https://github.com/pulldown-cmark/pulldown-cmark/blob/014b61d38d235f382935bb676bab872b7680afa2/pulldown-cmark/src/lib.rs)
and [features/MSRV](https://github.com/pulldown-cmark/pulldown-cmark/blob/014b61d38d235f382935bb676bab872b7680afa2/pulldown-cmark/Cargo.toml).
The pull iterator yields events and source ranges; RefDefs/LinkDef expose separate reference-definition spans.
Parsed link destinations are not necessarily raw use-site text. The parser does not provide complete section
spans or automatic GitHub anchor semantics. Parser-only use can omit default getopts/html features; inspected MSRV is 1.71.1.
The [first structural producer](../../crates/search-prep/README.md#first-structural-producer) selects its concrete
use. Adoption still needs a real retained-input/consumer path and a lock update; no parser/compiler run is claimed.

## Agent navigation donors

Primary docs and relevant code inspected on **2026-12-03**. Commit dates below identify the inspected default-branch
snapshots, not release versions. These are design/code observations, not ELIOT benchmarks or new dependencies.

| Donor / inspected snapshot | Reuse for this product | Limit the design must keep |
|---|---|---|
| [Aider repo map](https://aider.chat/docs/repomap.html), [repomap.py at 5dc9490](https://github.com/Aider-AI/aider/blob/5dc9490bb35f9729ef2c95d00a19ccd30c26339c/aider/repomap.py), main rechecked 2026-12-03; commit 2026-05-22 | Tree-sitter definitions/references connect files; task cues personalize ranking; signatures and critical lines help choose a body read. Per-file tags are cached with mtime checks | This is a structural prior, not a purpose explanation or semantically resolved call graph. Reuse facts and task-specific navigation, not a whole-collection ranking pass for every request. |
| [Serena memories/onboarding](https://oraios.github.io/serena/02-usage/045_memories.html), [maintenance rules at 46f5dca](https://github.com/oraios/serena/blob/46f5dca7a0847be965bee988b4efa3ca14cedb3b/src/serena/resources/memory_maintenance.md) | Human-readable Markdown notes preserve project purpose/rationale across sessions. A core entry links to topics with text saying when/why to read them; content is read deliberately | Onboarding is agent work and notes can become stale. Memory-link checks do not verify claims against code. ELIOT can use existing source guides and ordinary links without copying the memory schema or adding an onboarding agent. |
| [Serena symbol tools at 46f5dca](https://github.com/oraios/serena/blob/46f5dca7a0847be965bee988b4efa3ca14cedb3b/src/serena/tools/symbol_tools.py), [LSP API/rendering](https://github.com/oraios/serena/blob/46f5dca7a0847be965bee988b4efa3ca14cedb3b/src/serena/repl/api/lsp_api.py), [symbol cache](https://github.com/oraios/serena/blob/46f5dca7a0847be965bee988b4efa3ca14cedb3b/src/solidlsp/ls.py), 2026-11-27 | Overview → name-path/member resolution → selected body. Reference results identify the referencing symbol and nearby use-site text. Cached symbol trees use content hashes/cache versions | LSP/configuration/coverage affect results; live positions need retained bindings. Its shortening to names/counts is not complete ELIOT delivery. A name match or missing result is not semantic proof. |
| [RepoNav, EMNLP 2026](https://aclanthology.org/2026.emnlp-main.1474.pdf), [interface code at 2701691](https://github.com/CCChz233/reponav/blob/27016910705203e2b573f41079ba53ec87bf14a9/src/reponav/tools/reponav_search/tool.py), [syntax cues](https://github.com/CCChz233/reponav/blob/27016910705203e2b573f41079ba53ec87bf14a9/src/reponav/tools/reponav_search/navigation.py) | Located files can still lead to wrong functions. Anchors, sibling cues and an actionable outline/read step improve function localization in its tool-matched comparisons | Python localization/QA evidence, not Rust or universal task savings. File-score aggregation changes ranking; do not copy it or fixed result counts into ELIOT. Its name-based call cues are approximate. |
| [How Much Static Structure Do Code Agents Need? A Study of Deterministic Anchoring, ISSTA 2026 / arXiv v2](https://arxiv.org/pdf/2606.26979v2), cited here earlier as "CodeAnchor"; abstract rechecked 2026-12-03 | Call and inheritance topology placed next to the source reduced interaction rounds, so source-local caller/parent cues can cut repeated navigation | Python and one agent harness. Added tags cost about ten percent more input tokens with diminishing returns: fewer rounds do not imply fewer tokens. ELIOT can expose selected source-backed cues without injecting comments into originals or returning whole dependency neighborhoods. |
| [DeepWiki MCP](https://docs.devin.ai/work-with-devin/deepwiki-mcp), checked 2026-12-03 | Separate read_wiki_structure, read_wiki_contents and ask_wiki_question (old ask_question remains an alias): orient by topics, then consult explanation | This documents a hosted generated-wiki interface, not its indexing implementation or pinned evidence guarantee. Borrow staged discovery; do not require whole-repository model synthesis. |
| [QMD MCP at 8be0c42](https://github.com/tobi/qmd/blob/8be0c42395c02ff73bce6d6c2e67d7905b0a771c/src/mcp/server.ts), [README](https://github.com/tobi/qmd/blob/8be0c42395c02ff73bce6d6c2e67d7905b0a771c/README.md), main rechecked 2026-12-03 | Query chooses results, then maps each to a snippet/location; get reads selected line ranges and multi_get batches reads | Snippet formatting does not select a smaller result prefix. Its multi_get file-size skips and duplicated text/structured output are not ELIOT requirements. Paths/short docids lack immutable source binding; do not copy the full model pipeline. |
| [Zoekt API at d3b208e](https://github.com/sourcegraph/zoekt/blob/d3b208e5cdb0eb319522b29b777a8bd14905731d/api.go), [wire](https://github.com/sourcegraph/zoekt/blob/d3b208e5cdb0eb319522b29b777a8bd14905731d/grpc/protos/zoekt/webserver/v1/webserver.proto), main rechecked 2026-12-03 | FileMatch groups line/chunk matches under a file; separate search-stopping limits, post-sort document/match display caps and context lines; Search and StreamSearch | Match verification reads indexed shard content, not a fresh hash of original files. Execution/display caps can omit work/results and must remain visible; they are not a mechanism for understanding project purpose. |
| [Sourcegraph Code Navigation](https://sourcegraph.com/docs/code-navigation), checked 2026-12-03 | Separate text/syntax navigation from language-indexed symbol identity; preserve multiple definition candidates | Even precise references depend on revision, configuration and index coverage; empty results do not prove no usage. Hosted/service topology is not selected for ELIOT. |
| [Sourcegraph Stream API](https://sourcegraph.com/docs/api/stream-api), [query result units](https://sourcegraph.com/docs/code-search/queries), checked 2026-12-03 | Separate result unit/count, match/progress events and context controls; display can stop emitting matches while search statistics continue | A display prefix is not task completion; count:all can still time out. Borrow the separation and revision-scoped navigation, not service topology, arbitrary defaults or a background job platform. |
| [Qdrant groups](https://qdrant.tech/documentation/search/search/#grouping-api), [QueryPointGroups API](https://api.qdrant.tech/api-reference/search/query-points-groups), checked 2026-12-03 | limit is the requested maximum group count (best effort); group_size bounds points per group; the best point ranks each group. Existing ELIOT source_id can group documents, with narrow payload projection and a keyword index | Group limits are best-effort; no group-offset paging. SourceId groups one revision only within the current pinned generation. Test actual requested-document recall; never infer absence from a short result. |
| [GitHub Blackbird architecture](https://github.blog/engineering/architecture-optimization/the-technology-behind-githubs-new-code-search/), 2023-02-06, rechecked 2026-12-03 | Shards produce/verify/rank documents; query service aggregates them; highlighting, pagination and rendering follow | This historical description has a bounded top-100, not exhaustive retrieval. Its distributed index/crawler is not the local implementation to copy. |

The selected pattern is authored purpose/reading routes plus reusable source structure, exact targeted reading
and supported relations. Aider demonstrates structural landmarks; Serena demonstrates deliberate reuse of purpose
and route knowledge; Sourcegraph distinguishes the actual strength of navigation facts. These mechanisms support
an agent's working model. No donor makes a document-count example the product architecture.

ELIOT's first connected route uses existing guides, retained Read and source-mapped Markdown sections/links, then
adds a concrete code producer for definition/caller work. Native Qdrant grouping remains an option for a genuine
document-selection task. Reuse maintained APIs in existing owners; do not import a full agent application, generated
wiki pipeline, graph database or universal wrapper. Neither these observations nor a donor's reported performance
prove ELIOT context savings or select a replacement engine.

Two vendor guides corroborate the interface choices:
[Anthropic tool design](https://www.anthropic.com/research/writing-tools-for-agents) (2025-09-11) recommends
meaningful results, consolidating routine API steps into useful tools and task-level measurements;
[context engineering](https://www.anthropic.com/research/effective-context-engineering-for-ai-agents)
(2025-09-29) describes loading content on demand from lightweight references and warns about exploration cost.
Neither proves a speed/token improvement for this product.
[NoLiMa, ICML 2025](https://proceedings.mlr.press/v267/modarressi25a.html) evaluates retrieval without direct
lexical overlap; it motivates including such tasks, not extrapolating its model results to all 2026 agents.
Semantic retrieval is required by the [architecture](../architecture/README.md#discovery); the
[acceptance tasks](../implementation/TEST_CUTOVER.md#agent-navigation-comparison) include queries without the
source's words.

The new interface inference is narrow: preserve a hit's exact location, offer its named container/read range, and
let the agent inspect siblings or selected relations when needed. RepoNav motivates testing correct-function
selection, while the anchoring study is counterevidence to loading more structure unconditionally. Neither selects a new
retriever, compulsory tool sequence or generated project overview. The query owner owns the actual contract.

### Rust outline donor

[Tree-sitter 0.27.2](https://github.com/tree-sitter/tree-sitter/releases/tag/v0.27.2) and
[tree-sitter-rust 0.24.2](https://github.com/tree-sitter/tree-sitter-rust/releases/tag/v0.24.2) were the latest released
versions on 2026-12-03. Inspected the [Rust API at 3fb7be4](https://github.com/tree-sitter/tree-sitter/blob/3fb7be49145acfb07e33b61ed5689e2b6771b2e9/lib/binding_rust/lib.rs)
and [grammar query at 77a3747](https://github.com/tree-sitter/tree-sitter-rust/blob/77a3747266f4d621d0757825e6b11edcbf991ca5/queries/tags.scm).
Parser::parse_with_options and QueryCursor::matches_with_options accept progress callbacks; captures provide
name/full-node byte ranges. The query does not supply signatures or impl-parent identity, and call-name captures
are not semantic resolution. The [code owner](../../crates/search-prep/search-code-enricher/FUNCTIONS.md) selects
direct parser/query use with the existing deadline/cancel flag, without the tags crate's different flag type.

Open upstream reports [#6066](https://github.com/tree-sitter/tree-sitter/issues/6066) and
[#6067](https://github.com/tree-sitter/tree-sitter/issues/6067) describe delayed callbacks on pathological
JavaScript/TypeScript trees. They are not ELIOT/Rust measurements; they prevent inferring hard interruption bounds
from the callback API alone. These dependencies and grammar compatibility remain unqualified in this repository.

<a id="qdrant-capabilities-used-by-the-plan"></a>
## Qdrant capabilities used by the plan

Executed on 2026-12-03 on Windows against a throwaway Qdrant 1.20.0 server (the binary of the earlier
qualification runs) with private ports and storage, over REST. Requests follow the
[OpenAPI schema of v1.20.3](https://github.com/qdrant/qdrant/blob/v1.20.3/docs/redoc/master/openapi.json). The gRPC
types of [rust-client 1.20.0](https://github.com/qdrant/rust-client/blob/v1.20.0/src/qdrant.rs) carry the same
operations: `PrefetchQuery` holds a nested `Query` whose variants include `Text`, `Nearest`, `Fusion` and `Rrf`,
and `QueryPointGroups` has `prefetch`. These are functional checks on three or four points, not ELIOT runs.

| Plan item | Request | Observed |
|---|---|---|
| Today and W5 | One collection with a named dense vector, a `code`-tokenized text index with `bm25` scoring, keyword and integer payload indexes | Accepted |
| Today | BM25 `text` query with `using` the text field | Ranked the matching point |
| W5 | Prefetch a BM25 text query and a dense query, fuse with `rrf` | One fused ranking |
| W4 | The same hybrid query with a filter on a keyword-array field (`path_prefixes` any of `src`) | Only points in scope |
| W3 | Close a source's open points with `set_payload valid_to = 2` by filter, insert its new point with `valid_from = 2`, query with the validity filter | View 1 returned the old point, view 2 the new one |
| W4 | `query/groups` with prefetch, RRF and `group_by = source_id` | One group per source |
| W3 | Delete by filter `valid_to <= 2` | Only the closed point was removed |
| W5 | Named multivector with `max_sim` and int8 scalar quantization; one query vector against units of three and one passage vectors; hybrid with parametrized `rrf` (`k = 60`) | Accepted; MaxSim ranking; fused ranking |
| W5 | Points inserted without vectors; BM25 query on them; `has_vector` count; hybrid over a partly embedded collection | Searchable lexically; counted as missing vectors; fused query succeeded |
| W5 | `update_vectors` over REST with raw JSON bodies (rechecked 2026-12-04) | A three-passage and a one-passage multivector were accepted and left the payload, including a `valid_to` set before the update, unchanged. Any two-passage multivector, in an upsert or in `update_vectors`, was refused with "indices: must be unique": REST JSON reads `[[…],[…]]` as a sparse vector's `indices` and `values` |
| W5 | `update_vectors` through qdrant-client 1.20.0 over gRPC (2026-12-04, scratch crate on the repository's lockfile) | Multivectors of one, two and three passages accepted (status Completed); `source_id`, `valid_from` and `valid_to` unchanged after each update |

The earlier entry here, "`update_vectors` rejects a multivector", was wrong: its failing request carried exactly
two passages. W5 writes vectors with `update_vectors` through the bridge's gRPC client.

The Qdrant server is Apache-2.0; release v1.20.3 (2026-12-01) ships `qdrant-x86_64-pc-windows-msvc.zip`, which
W2 packages.

**redb multi-process mode.** Executed on 2026-12-03 on Windows with the vendored redb 4.5.0 in a scratch crate: a
writer process kept the database open and committed while separate processes opened it read-only. With the
default `ConcurrencyMode::ExclusiveWriter`, which ELIOT uses, the reader processes failed with "Database already
open. Cannot acquire lock". With `ConcurrencyMode::SingleWriter` on both sides they opened it, read each committed
value, and a read transaction opened before a commit kept its snapshot. W3 relies on this. Rechecked on
2026-12-04 with readers opened as `plain_control.rs` opens them (`open_read_only_with_backend` over redb's `FileBackend`):
same result. In `SingleWriter` mode the vendored `ReadOnlyDatabase::has_persistent_savepoints` (ELIOT's patch)
returned "The storage backend does not support this operation", so initialization and stopped-root maintenance,
which call it, keep `ExclusiveWriter`.

### Continuation, scope and counterexample review, 2026-12-04

Documentation/source inspection only; no new Qdrant, parser or redb execution is claimed. The earlier small
probes do not qualify pagination, full-source closure, recovery or ranking quality. The selected recipes replace
their source-wide mutation example with exact durable IDs and use grouping only for bounded nominations.

| Pinned evidence | Consequence for the selected plan |
|---|---|
| [QueryPointGroups](https://api.qdrant.tech/v-1-20-x/api-reference/search/query-points-groups) and [1.20 group driver](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/shard/src/grouping/driver.rs) | Grouping has no offset; the driver has five collect and five fill requests. Group before truncating for first-page source diversity, but probe all-short grouped lists with same-filter raw point queries before ending an approximate interval. No donor round count becomes a product result ceiling. |
| [QueryBatchPoints](https://api.qdrant.tech/api-reference/search/query-batch-points), [QueryPoints](https://api.qdrant.tech/api-reference/search/query-points), [range filters](https://qdrant.tech/documentation/search/filtering/#range), [Scroll](https://qdrant.tech/documentation/manage-data/points/#scroll-points) | Independent lane lists preserve attribution; fixed RRF is private to the result owner. Hash buckets partition bounded nominations; singleton collisions use ID-keyset Scroll. No deep offset or growing exclusion list. |
| [1.20 generated API](https://github.com/qdrant/rust-client/blob/v1.20.0/src/qdrant.rs), `IdfParams`, `QueryPoints`, `LookupLocation` | Corpus is one Filter; batching output does not page that filter and lookup is not a membership join. Use scalar interned membership-set bindings plus bounded exact selector pages. Keep IDF at the explicitly declared generation-wide visible lane-kind population. |
| [Keyword prefix index](https://qdrant.tech/documentation/manage-data/indexing/#prefix-matching), [prefix filtering](https://qdrant.tech/documentation/search/filtering/#match-prefix) | Prefix support exists; it is case-sensitive and byte-wise. Enable the index explicitly and encode native component boundaries; compile relative roots only with exact catalogue proof. Substring/near-spelling matching is not implied. |
| [Filtered multivector HNSW](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/segment/tests/integration/multivector_filtrable_hnsw_test.rs), [quantized multivector HNSW](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/segment/tests/integration/multivector_quantization_test.rs), [dispatch](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/segment/src/index/hnsw_index/hnsw/read_view/dispatch.rs) | Actual 1.20 source exercises approximate MaxSim HNSW, including quantized vectors. Retain the unit multivector model; set/read back per-slot HNSW/quantization instead of disabling it. Dispatch may choose a scan for small/unindexed/exact cases. This is inspected donor evidence, not a new ELIOT recall/latency result. |
| [Multi-vector course](https://qdrant.tech/course/multi-vector-search/module-1/multi-vector-in-qdrant/) versus pinned source above | The course's blanket claim that HNSW cannot work with MaxSim is contradicted by those implementation paths. The proposed separate semantic-point redesign was rejected: it would add identity/publication work without the claimed necessity. |
| [CreateVectorName](https://api.qdrant.tech/api-reference/collections/create-vector-name), [empty VectorsConfig](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/collection/src/operations/types.rs), [vector-name schema](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/collection/src/collection/vector_name_schema.rs) | The vectorless baseline is Multi(empty); additive named slots are supported. Create schema first, configure existing-slot quantization/HNSW separately, and select it only after publisher-owned effect resolution/readback. Old pinned slots remain usable. |
| W5 slot on a populated collection (executed 2026-12-07, same kind of throwaway 1.20.0 server, REST) | `PUT /collections/c/vectors/{slot}` with `{"dense":{size,distance,multivector_config}}` on 5 vectorless points; per-slot `PATCH` int8 + HNSW; `PUT /points/vectors` on 3 points; a second slot; `POST /points/query/groups` with `group_by=source_key`, MaxSim, validity filter and `kind` | Slot created and read back; payload (`kind`, `source_key`, `valid_from`, `valid_to`) unchanged by `update_vectors`; `has_vector` count 3; closed point returned at g=4, excluded at g=6; vectorless and other-kind points never returned. A batch naming an absent ID fails with `Not found` after writing the other IDs. Not yet through the bridge's gRPC code |
| [Awaited startup](https://github.com/qdrant/qdrant/blob/v1.20.0/src/main.rs), [shard WAL recovery](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/collection/src/shards/local_shard/mod.rs), [collection deletion](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/storage/src/content_manager/toc/collection_meta_ops.rs) | Startup awaits collection/shard load. With `prevent_unoptimized=false`, WAL replay is synchronous through its end; true may queue a tail. Drain root request actors, prove owned standalone server death, then next-start recovery/readback can fence old attempts. Deletion joins workers but has bounded reference draining and async `.deleted` purge: logical absence is not physical erasure. External endpoints are outside the automatic stop path. |
| Vendored [read-only snapshots](../../vendor/redb/src/db.rs), [transaction tracker](../../vendor/redb/src/transaction_tracker.rs) | A fresh SingleWriter-mode read transaction sees a later external commit while the old transaction retains its snapshot. Thread explicit mode through classification, every RO/RW open and final CAS. Drop transactions before their read-only database; closing the database releases its lock. |

The [continuation owner](../../crates/search-query/search-continuation/FUNCTIONS.md) owns input/selector pairing,
append-only discovery, disk state, lifetime and approximate exhaustion. The
[scope owner](../../crates/search-query/search-access/FUNCTIONS.md#bounded-scope-compilation) owns exact selectors;
[CONTROL](../../crates/search-control-redb/FUNCTIONS.md) owns immutable membership sets and source-bound field references;
name bytes remain in catalogue metadata or their existing Prepared owner. Long titles/author lists/headings
require bounded name units, not an unlimited card payload. This follows from
ELIOT's no-ceiling contract; it is not a new donor feature.

Representation counterexamples are fixed in their owners: Tree-sitter's
[pinned u32 input/node coordinates](https://github.com/tree-sitter/tree-sitter/blob/3fb7be49145acfb07e33b61ed5689e2b6771b2e9/lib/include/tree_sitter/api.h)
produce an outline-only gap beyond the donor's representable range; full retained text stays available. The
[PDF reader](https://docs.rs/pdfium-render/0.9.6/pdfium_render/pdfium/struct.Pdfium.html#method.load_pdf_from_reader)
uses bounded cached Read/Seek over retained segments and explicit non-evidence page boundaries. Streamed Exact
also pages its KMP pattern/prefix table; a streamed request alone would not remove its whole-literal allocation.
Note self-history and membership-scoped reverse-link resolution are documented in the existing query owner.

<a id="simplicity-review-2026-12-04"></a>
### Simplicity review, 2026-12-04

Source/API inspection and independent counterexamples only; no new performance or correctness run. These are
ELIOT design decisions derived from the evidence, not claims that donors implement its storage schema.

| Evidence read | Selected reduction or necessary boundary |
|---|---|
| Existing [CONTROL source/evidence schema](../../crates/search-control-redb/FUNCTIONS.md#one-source-row-and-one-point-binding-table) and shared point-ID allocator | Project SourceCard from the published source row; remove the separate card table/ID/count. One tagged evidence table handles Body/Name locations; total points is the checked body/name sum. |
| (SCIP not selected since 2026-12-06; kept as coordinate evidence) [SCIP Document/Occurrence/SymbolInformation](https://github.com/scip-code/scip/blob/adc986ab802468b6eec607ddf26b2aa21e6d32c7/docs/scip.md), [Zed outline](https://github.com/zed-industries/zed/blob/3cf88a828b8948aad01881a19fd7b5993d8816c9/docs/src/outline-panel.md) | SCIP normally omits Document.text and declares coordinate encoding; display_name/signature documentation are separate metadata. Keep Prepared names/structure at their owner and bind exact ranges, without copying them into CONTROL or treating normalized labels as raw excerpts. Zed's kind/name-to-location navigation supports the same small Inspect projection. |
| [Zoekt Simplify/constants](https://github.com/sourcegraph/zoekt/blob/d3b208e5cdb0eb319522b29b777a8bd14905731d/query/query.go), [partial evaluation](https://github.com/sourcegraph/zoekt/blob/d3b208e5cdb0eb319522b29b777a8bd14905731d/doc/design.md) | Fold validated selection into Empty, proven All or paged exact selectors before backend work. Whole-view selection needs no enumeration of all membership-set IDs; a configured default is not automatically All. Reuse the existing selector compiler, not a generic optimizer. |
| Vendored [redb snapshots](../../vendor/redb/src/db.rs), [transaction durability/page bookkeeping](../../vendor/redb/src/transactions.rs) | After W3c versions the complete query closure, keep root/view locks and captured header with short RO lookups. Keep application intervals: fresh readers can see staged batches. Scratch sessions have one private owner and bounded batch commits; unlimited Durability::None would accumulate unpersisted bookkeeping and is not selected. CONTROL remains durable. |
| Qdrant [QueryBatch](https://github.com/qdrant/rust-client/blob/v1.20.0/src/qdrant.rs) and [group driver](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/shard/src/grouping/driver.rs) | Reuse each window's query encoding across selector/bucket probes; keep one lossless source_key payload rather than repeating its namespace/source components. Preserve group-first diversity and all-lane probe semantics; dropping probe lanes would change actual nominations, not just shorten code. |

The [plan](../implementation/README.md) routes to each algorithm's owner. READMEs route to that rule rather than
copying it; the structural map is an Inspect view over existing facts/indexes, not another stored summary.
This removes competing state and instructions while retaining exact scope, evidence, unfinished-work and
publication invariants. No new engine, service, cache framework or dependency is selected.

### Release freshness recheck, 2026-12-04

Latest stable release endpoints were read again; these are upstream facts, not dependency upgrades or new runs.

| Donor | Latest observed stable | Selected consequence |
|---|---|---|
| [Qdrant server](https://github.com/qdrant/qdrant/releases/tag/v1.20.3) | 1.20.3, 2026-12-01 | Package the supported current patch; API counterexamples above are pinned to the 1.20.0 floor. |
| [Rust client](https://github.com/qdrant/rust-client/releases/tag/v1.20.0) | 1.20.0, 2026-10-22 | Current lock/API inspection still matches. |
| [redb](https://github.com/cberner/redb/releases/tag/v5.0.1) | 5.0.1, 2026-12-02 | Main remains patched 4.5.0. A code upgrade must preserve local patch behavior and old table encodings; 5.x changes selected Option encodings/compaction API, and 5.0.1 changes read-only integrity-open behavior. No silent vendor swap in this plan update. |
| [FastEmbed](https://github.com/Anush008/fastembed-rs/releases/tag/v7.8.0) | 7.8.0, 2026-11-22 | Selected offline user-model route unchanged. |
| [Tree-sitter](https://github.com/tree-sitter/tree-sitter/releases/tag/v0.27.2) | 0.27.2, 2026-11-07 | Selected producer still has u32 structural coordinates. |
| [pulldown-cmark](https://github.com/pulldown-cmark/pulldown-cmark/releases/tag/v0.13.6) | 0.13.6, 2026-10-30 | Selected W6 version includes the nested-image-wikilink quadratic-parse fix. |
| [pdfium-render](https://docs.rs/pdfium-render/0.9.6/pdfium_render/) | 0.9.6 | Selected Read/Seek route unchanged; pin the packaged PDFium binary separately. |

<a id="semantic-donors"></a>
## Semantic donors

Selected for [W5](../implementation/README.md#w5) on 2026-12-03. Nothing is installed yet; add them with the code as
caret requirements, never exact pins.

| Donor | Inspected | Use and limit |
|---|---|---|
| [intfloat/multilingual-e5-small](https://huggingface.co/intfloat/multilingual-e5-small) | Model metadata: MIT licence, 94 languages; `onnx/` holds `model.onnx`, `tokenizer.json` and the tokenizer files; `config.json`: hidden size 384, 12 layers, 512 positions; the model card says each input starts with `query: ` or `passage: ` and tokenizes with `max_length=512` (rechecked 2026-12-04) | The embedding model. Inputs need the `query: ` and `passage: ` prefixes; at most 512 tokens per passage |
| [fastembed 7.8.0](https://github.com/Anush008/fastembed-rs), 2026-11-22, Apache-2.0 | Local ONNX text embeddings; lists the multilingual-e5 models and BAAI/bge-m3; loads user-supplied model files through `try_new_from_user_defined`; CPU and DirectML execution | The runtime. Pins `ort` to exactly 2.0.0-rc.15. Load packaged files only, never its default model download. Network-free loading was read from the README, not executed |
| [ort 2.0.0-rc.15](https://github.com/pykeio/ort), 2026-10-19, MIT OR Apache-2.0 | ONNX Runtime bindings; `download-binaries` is a default feature | Release candidate. Disable the build-time download and ship the runtime library |
| [tokenizers 0.23.2](https://crates.io/crates/tokenizers), 2026-09-03, Apache-2.0 | Reads the model's tokenizer files; fastembed 7.8.0 requires `^0.23.2` | Comes with fastembed. The newer 1.0.0-rc.5 (2026-11-20) is a release candidate that fastembed does not use |

Vector search runs in Qdrant (see above); no separate vector index is needed.

<a id="document-extraction-donors"></a>
## Document extraction donors

Selected for [W7](../implementation/README.md#w7): pdfium-render over PDFium. Inspected 2026-12-03 from
crates.io, README, docs.rs and GitHub; nothing is installed yet.

| Candidate | Inspected | Limit |
|---|---|---|
| [pdfium-render 0.9.6](https://crates.io/crates/pdfium-render), 2026-11-21, MIT OR Apache-2.0 | Selected. Bindings to PDFium with page text, character and segment types. PDFium loads at runtime by default and a `static` feature exists; Windows is supported. PDFium itself is BSD-style licensed | The PDFium library is shipped with the package. docs.rs for 0.9.6 lists `PdfPageTextChar::tight_bounds`, `loose_bounds` and `origin` (rechecked 2026-12-04; not executed) |
| [pdfium-binaries chromium/8193](https://github.com/bblanchon/pdfium-binaries/releases), 2026-11-30, MIT packaging | Prebuilt PDFium, including `pdfium-win-x64.tgz` | The library W7 ships |
| [pdf_oxide 0.3.78](https://crates.io/crates/pdf_oxide), 2026-09-08, MIT OR Apache-2.0 | Text, Markdown and HTML conversion; reading-order strategies (XY-cut, structure tree, geometric); characters and spans with bounding boxes | Not selected: pure-Rust status unconfirmed, version 0.3 |
| [lopdf 0.47.0](https://crates.io/crates/lopdf) and [pdf-extract 0.12.1](https://crates.io/crates/pdf-extract), MIT | Page-level text without positions | Fallback only: no coordinates |
| mupdf 0.8.0 | AGPL-3.0 | Excluded by the licence policy in [deny.toml](../../deny.toml) |
| [html2text 0.17.4](https://crates.io/crates/html2text), [docx-rs 0.4.22](https://crates.io/crates/docx-rs), [quick-xml 0.42.0](https://crates.io/crates/quick-xml), all MIT | HTML to plain text; DOCX reading; XML pull parsing | The ELIOT producer must map coordinates and losses itself |

<a id="code-and-history-donors"></a>
## Code relation and history donors

Candidates for [W9](../implementation/README.md#w9) to [W11](../implementation/README.md#w11) and
[W8](../implementation/README.md#w8), inspected 2026-12-03. None is installed.

| Candidate | Inspected | Limit |
|---|---|---|
| [scip](https://github.com/sourcegraph/scip), Apache-2.0 | **Not selected (2026-12-06).** Protocol types for SCIP index files; producers run the project's toolchain | No producer records the content binding ELIOT needs, and a second index is not wanted: W10 uses its own syntax relations in Qdrant plus the optional code-graph import below |
| codebase-memory-mcp (the user's local code-graph MCP server) | Rechecked 2026-12-07 on 0.9.0 (`cli get_graph_schema diagnostics=full`, `cli query_graph`): read-only Cypher with cursor paging; node properties `name`, `qualified_name`, `file_path`, `start_line`, `end_line`; **File nodes carry only `name`, `qualified_name`, `file_path`, `extension`: no modification time and no content hash** (the 2026-12-06 note of a `last_modified` property was wrong); edges DEFINES, DEFINES_METHOD, CALLS (`callee`, `confidence`, `strategy`, `line`, `candidates`), IMPORTS (`local_name`), IMPLEMENTS, USAGE; values are strings; an edge pattern needs a labelled source node | Optional W10 producer. Binding by anchor text at the stated line of the retained revision ([recipe](../../crates/search-prep/search-code-enricher/FUNCTIONS.md#w10-code-relations)); ELIOT never calls its indexing/write tools |
| Tree-sitter grammars, all MIT: [tree-sitter-python 0.25.0](https://crates.io/crates/tree-sitter-python) and [tree-sitter-go 0.25.0](https://crates.io/crates/tree-sitter-go) ship `queries/tags.scm`; tree-sitter-typescript 0.23.2, tree-sitter-javascript 0.25.0, tree-sitter-c 0.24.2, tree-sitter-cpp 0.23.4 and tree-sitter-java 0.23.5 exist | The same parser/query route as the [Rust outline donor](#rust-outline-donor) | `tags.scm` was checked for Python and Go only. Several grammars were last released in 2024–2025: check compatibility with tree-sitter 0.27 at adoption |
| [gix](https://github.com/GitoxideLabs/gitoxide) (0.91.0 inspected 2026-11-22), MIT OR Apache-2.0 | A pure-Rust Git implementation with object, commit and revision-walk access without the `git` executable; `Repository::blame_file` behind the `blame` feature | gix-blame describes itself as very early. Open repositories read-only with isolated configuration (W11) |
| [notify 9.0.0](https://crates.io/crates/notify), 2026-11-21, CC0-1.0 | File-change notifications through ReadDirectoryChangesW on Windows | CC0-1.0 is not in the `deny.toml` allow list. W8 uses the existing polling reconcile; adopt this only with a licence decision |

<a id="analog-systems"></a>
<a id="qdrant-update-mode-and-generation-cleanup"></a>
<a id="native-bm25-and-separate-statistics-scope"></a>
## Other owner evidence

[Publication](../../crates/search-index-qdrant/search-publication/FUNCTIONS.md) owns mutation uncertainty and whole-
generation cleanup; [selection](../../crates/search-query/search-access/FUNCTIONS.md) owns candidate versus IDF scope.
Git history is read through gix without the `git` executable (W11); the older controlled-child Git recipe and
R060's hook diagnostic are historical only. [Client](../../crates/search-provider-client/FUNCTIONS.md)
retains Tokio I/O evidence. Re-read only the source relevant to a changed assumption.
Application crypto/key-management donors are not selected under [local scope](../architecture/LOCAL_SCOPE.md).
