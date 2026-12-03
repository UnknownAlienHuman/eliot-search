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
| Tokio / MCP | Tokio 1.53.3; rmcp 3.9.0 with server/macros/transport-io; actual consumers select runtime/I/O features |
| Markdown / XML | No pulldown-cmark or quick-xml package in this lock; current preparation is UTF-8 identity, not structural Markdown/XML |
| TOML | Typed toml 0.9.12+spec-1.1.0; toml_parser 1.1.4+spec-1.1.0 is transitive, not a separate selected config architecture |
| File walking / globs | Patched ignore 0.4.34; lock globset 0.4.21; existing acquisition consumers own their scope |

Do not interpret transitive crate presence as a connected feature. At adoption inspect exact API, features,
MSRV, license, advisories and artifact requirements; regenerate the lock with the consuming code, not in this docs cut.

<a id="plain-object-publication-donor"></a>
## Local lock and no-clobber publication — R062

Primary documentation read 2026-10-29:

| Source | Selected use and limits |
|---|---|
| [std File::try_lock](https://doc.rust-lang.org/std/fs/struct.File.html#method.try_lock), stabilized in 1.89 | One cooperating-process root lock; retain the same opened lock file. Platform semantics are not hostile-user protection. |
| [tempfile 3.27.0 NamedTempFile](https://docs.rs/tempfile/3.27.0/tempfile/struct.NamedTempFile.html#method.persist_noclobber) | Private final-parent stage and no-overwrite publication; may leave a stage link, is path-based, and does not establish universal crash durability. |

[Root](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#owned-metadata-stages) owns the selected
algorithm. Pin tempfile with actual code. No dependency/source change or compiler/platform run occurred here.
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
| [CodeAnchor study, ISSTA 2026 / arXiv v2](https://arxiv.org/pdf/2606.26979v2), Tables 2–3 and limitations | Source-local caller/parent cues can reduce repeated navigation; denser annotations can instead increase tokens without better localization | Python and one agent harness. Fewer rounds do not imply fewer tokens. ELIOT can expose selected source-backed cues without injecting comments into originals or returning whole dependency neighborhoods. |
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
lexical overlap; it motivates including such tasks, not extrapolating its model results to all 2026 agents or
requiring embeddings. The [local comparison](../implementation/TEST_CUTOVER.md#agent-navigation-comparison) must
measure the actual implementation against competent targeted file reading.

The new interface inference is narrow: preserve a hit's exact location, offer its named container/read range, and
let the agent inspect siblings or selected relations when needed. RepoNav motivates testing correct-function
selection, while CodeAnchor is counterevidence to loading more structure unconditionally. Neither selects a new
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

<a id="analog-systems"></a>
<a id="qdrant-update-mode-and-generation-cleanup"></a>
<a id="native-bm25-and-separate-statistics-scope"></a>
## Other owner evidence

[Publication](../../crates/search-index-qdrant/search-publication/FUNCTIONS.md) owns mutation uncertainty and whole-
generation cleanup; [selection](../../crates/search-query/search-access/FUNCTIONS.md) owns candidate versus IDF scope.
Historical Git acquisition retains the controlled-
child recipe and R060's narrowly executed hook diagnostic. [Client](../../crates/search-provider-client/FUNCTIONS.md)
retains Tokio I/O evidence. Re-read only the source relevant to a changed assumption.
Application crypto/key-management donors are not selected under [local scope](../architecture/LOCAL_SCOPE.md).
