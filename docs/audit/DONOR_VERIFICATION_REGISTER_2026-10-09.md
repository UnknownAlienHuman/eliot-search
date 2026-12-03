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
| [Aider repo map](https://aider.chat/docs/repomap.html), [repomap.py at 5dc9490](https://github.com/Aider-AI/aider/blob/5dc9490bb35f9729ef2c95d00a19ccd30c26339c/aider/repomap.py), 2026-05-22 | Compact definitions/signatures, cached syntax facts and budgeted selection before reading bodies | Name-overlap graph is heuristic. Uncached ranking traverses candidate files; estimated tokens and 15% fit tolerance make its map budget soft. Do not copy repo-wide PageRank into each ELIOT request. |
| [Serena symbol tools at 46f5dca](https://github.com/oraios/serena/blob/46f5dca7a0847be965bee988b4efa3ca14cedb3b/src/serena/tools/symbol_tools.py), 2026-11-27 | Per-file overview; find_symbol defaults to no body; path/kind narrowing; short reference snippets | LSP/workspace dependencies and readiness affect results. Character caps are not token caps; an oversized overview can refuse instead of paging. Live-workspace locations must be bound to retained revisions. |
| [QMD MCP at 8be0c42](https://github.com/tobi/qmd/blob/8be0c42395c02ff73bce6d6c2e67d7905b0a771c/src/mcp/server.ts), [README](https://github.com/tobi/qmd/blob/8be0c42395c02ff73bce6d6c2e67d7905b0a771c/README.md), 2026-11-20 | Compact search hits with a line/location, direct get and multi_get; lexical search independent of optional model reranking | The inspected batch handler limits individual files/lines but has no aggregate response bound. Paths/short docids do not supply ELIOT's immutable source-binding contract. Borrow the interaction, not the complete model pipeline. |
| [Zoekt API at d3b208e](https://github.com/sourcegraph/zoekt/blob/d3b208e5cdb0eb319522b29b777a8bd14905731d/api.go), [query syntax](https://github.com/sourcegraph/zoekt/blob/d3b208e5cdb0eb319522b29b777a8bd14905731d/doc/query_syntax.md), 2026-12-02 | Code-oriented search with directory/Git indexers; file/repository narrowing; match/context/display limits; whole-file content on request | It does not provide universal document structure or a standalone arbitrary retained-reader API. Search limits and display limits have different completeness consequences. |
| [Sourcegraph Code Navigation](https://sourcegraph.com/docs/code-navigation), checked 2026-12-03 | Separate text/syntax navigation from language-indexed symbol identity; preserve multiple definition candidates | Even precise references depend on revision, configuration and index coverage; empty results do not prove no usage. Hosted/service topology is not selected for ELIOT. |

These observations select a small route: direct reusable references and bounded batches; paged catalogue/scoped
discovery; source-mapped Markdown sections/links; optional precise code producers. Reuse libraries/protocols with
actual consumers, not full donor applications or a universal abstraction over their APIs. Embeddings/reranking
remain measured optional work; no evidence here selects a replacement search engine.

Two vendor guides corroborate the interface choices:
[Anthropic tool design](https://www.anthropic.com/research/writing-tools-for-agents) (2025-09-11) recommends
meaningful compact results, ranges/filtering and task-level measurements;
[context engineering](https://www.anthropic.com/research/effective-context-engineering-for-ai-agents)
(2025-09-29) describes loading content on demand from lightweight references and warns about exploration cost.
Neither proves a speed/token improvement for this product.
[NoLiMa, ICML 2025](https://proceedings.mlr.press/v267/modarressi25a.html) evaluates retrieval without direct
lexical overlap; it motivates including such tasks, not extrapolating its model results to all 2026 agents or
requiring embeddings. The [local comparison](../implementation/TEST_CUTOVER.md#agent-navigation-comparison) must
measure the actual implementation against competent targeted file reading.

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
