# Code entrypoints and change map

This maps code present on current main; it is not a task queue. [Implementation sequence](README.md#next-product-work)
owns planned work and [the registry](../audit/ANALYSIS_REGISTRY.md#resume) owns the next task and scoped evidence.
Follow the selected task's Code links, its owner recipe and the callers below.

## Real binaries

| Package / target | Actual entrypoint |
|---|---|
| `eliot-search` | [entry.rs](../../bins/eliot-search/src/entry.rs) → [app.rs](../../bins/eliot-search/src/app.rs) / [search_command.rs](../../bins/eliot-search/src/search_command.rs); [manifest](../../bins/eliot-search/Cargo.toml) |
| `eliot-searchd` | [entry.rs](../../bins/eliot-searchd/src/entry.rs) → [app.rs](../../bins/eliot-searchd/src/app.rs), [bootstrap.rs](../../bins/eliot-searchd/src/app/bootstrap.rs) and [native_root_command.rs](../../bins/eliot-searchd/src/native_root_command.rs); [manifest](../../bins/eliot-searchd/Cargo.toml) |
| `eliot-search-mcp` | [entry.rs](../../bins/eliot-search-mcp/src/entry.rs) → [server.rs](../../bins/eliot-search-mcp/src/server.rs), [window.rs](../../bins/eliot-search-mcp/src/window.rs) and [wire.rs](../../bins/eliot-search-mcp/src/wire.rs); [manifest](../../bins/eliot-search-mcp/Cargo.toml), [owner](../../bins/eliot-search-mcp/FUNCTIONS.md) |

Each package defines only its binary target. A package or retained workspace crate does not imply an implemented
handler.

<a id="existing-dispatch-to-replace"></a>
## Current operator dispatch

The CLI parses in `app.rs`. Root operations run an owned `eliot-searchd` child; `watch` repeatedly invokes its
bounded Index operation. Search, Exact and session use the serviced framed child. Daemon settings and operation
dispatch pass through `app/bootstrap.rs` and `native_root_command.rs`.

| CLI operation | Daemon route | Current implementation |
|---|---|---|
| inspect, initialize, check owner, discard incomplete root | matching root operation | `native_root_command::run` → `search-runtime-owner` / `search-control-redb` |
| `index [PATH]` or `watch` | `--index` | `index_command` → `index_sources` → selection scan, retain and prepare → `published_corpus::publish` |
| `retain-file` | `--retain-file` | `retain_file` → safe acquisition → immutable object readback → current-source commit |
| `prepare-source` | `--prepare-source` | `prepared_source::run` → retained read / prepare / artifact write → preparation commit |
| `publish-prepared` | `--publish-prepared` | `published_corpus::run` → build/readback → current publication and view |
| `search` | `--search-stdio` Search frame | `search_command::run` → `QueryClient` → `framed_search` → `verified_query` |
| `exact --raw` | `--search-stdio` RawExact frame | `search_command::run_raw_exact` → `framed_search` → `raw_exact` |
| `exact --decoded-utf8` | `--search-stdio` DecodedUtf8 frame | `search_command::run_decoded_utf8` → `framed_search` → `decoded_exact` |
| `session` | `--session-stdio` | `OwnedQuerySession` → `framed_search/session` and `window` |
| collect objects, archive export/import | matching maintenance operation | `collect_objects`, `archive_export`, `archive_import` → retained-object verification and CONTROL owners |

<a id="public-query-wiring"></a>
## Public query wiring

When an operation's request, result or exposed representation changes, connect these existing consumers in the
same change. A producer-only change using an unchanged public shape needs only its actual consumers.

| Boundary | Current code |
|---|---|
| Wire values and decoding | [DTOs](../../crates/search-provider-protocol/src/dto.rs), [frame codec](../../crates/search-provider-protocol/src/frame.rs) |
| Owned-child SDK | [provider-client](../../crates/search-provider-client/src/lib.rs) |
| Daemon dispatch | [framed search](../../bins/eliot-searchd/src/framed_search.rs), [session](../../bins/eliot-searchd/src/framed_search/session.rs) |
| CLI parse and adapter | [app](../../bins/eliot-search/src/app.rs), [search/Exact commands](../../bins/eliot-search/src/search_command.rs) |
| MCP handlers and schemas | [server](../../bins/eliot-search-mcp/src/server.rs), [window](../../bins/eliot-search-mcp/src/window.rs), [wire/schema](../../bins/eliot-search-mcp/src/wire.rs) |
| Agent instructions and delivery | [canonical Skill](../../integrations/eliot-search/skills/eliot-search/SKILL.md), [package source](../../integrations/eliot-search/README.md) |

MCP and CLI reach the same client/daemon query path. Extend it; neither adapter owns another search engine.

## Work by path

These rows locate existing routes and their canonical rules. Planned behavior belongs to the selected work section.

| Path | Current entrypoints / owner |
|---|---|
| W1 — Search and Exact read-reference emitters | [CLI](../../bins/eliot-search/src/search_command.rs), [daemon Search](../../bins/eliot-searchd/src/verified_query.rs), [daemon Exact](../../bins/eliot-searchd/src/decoded_exact.rs), [protocol](../../crates/search-provider-protocol/src/dto.rs), [client](../../crates/search-provider-client/src/lib.rs). A standalone Read handler/ReadRef is not present; W1 adds `bins/eliot-searchd/src/retained_read.rs`. |
| W2 — managed Qdrant | [daemon bootstrap](../../bins/eliot-searchd/src/app/bootstrap.rs) (`PublicationOptions::finish`), [CLI options](../../bins/eliot-search/src/app.rs), [MCP entry](../../bins/eliot-search-mcp/src/entry.rs), [bridge connection](../../crates/search-index-qdrant/search-qdrant-bridge/src/backend.rs) (`Backend::connect`, backend.rs:49), [package builder](../../integrations/eliot-search/scripts/build-packages.ps1). |
| W9/W10 — outline and code relations | No producer yet: preparation in [daemon `prepared_source`](../../bins/eliot-searchd/src/prepared_source.rs), records in the [Prepared codec](../../crates/search-prep/search-unitizer/src/prepared.rs), points in the [bridge](../../crates/search-index-qdrant/search-qdrant-bridge/src/model.rs) (`PointInput`, model.rs:102-110; payload in codec.rs:55-70); rules in the [outline/relations recipe](../../crates/search-prep/search-code-enricher/FUNCTIONS.md). |
| W11 — history | No producer yet: admission in [Index scan](../../bins/eliot-searchd/src/native_root_command.rs), rules in the [source recipe](../../crates/search-source/README.md#identity-and-current-state). |
| W3b — acquisition and preparation | [Index scan and retain](../../bins/eliot-searchd/src/native_root_command.rs), [safe reader](../../crates/search-source/search-safe-reader/src/lib.rs), [object store](../../crates/search-source/search-revision-store/src/lib.rs), [prepare handler](../../bins/eliot-searchd/src/prepared_source.rs), [Prepared codec](../../crates/search-prep/search-unitizer/src/prepared.rs). |
| W3c — publication | [Daemon publisher](../../bins/eliot-searchd/src/published_corpus.rs), [CONTROL publication](../../crates/search-control-redb/src/publication.rs), [Qdrant bridge](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md), [publisher rules](../../crates/search-index-qdrant/search-publication/FUNCTIONS.md). The old publication package was removed; its rule page identifies the actual daemon/CONTROL publisher. |
| W7 — document preparation and Exact | Current preparation is [daemon `prepared_source`](../../bins/eliot-searchd/src/prepared_source.rs) and the [Prepared codec](../../crates/search-prep/search-unitizer/src/prepared.rs); current Exact is [search-exact rules](../../crates/search-query/search-exact/FUNCTIONS.md) plus `raw_exact.rs` / `decoded_exact.rs`. Extracted PDF production and routing are not present. The [PDF owner notes](../../crates/search-prep/README.md#w7-pdf-extraction-memory-and-coordinates) are requirements, not implemented code. |
| W12a — notes and structural navigation foundations | [query rules](../../crates/search-query/README.md), [Prepared rules](../../crates/search-prep/README.md), [published inventory](../../crates/search-control-redb/src/publication.rs), [candidate evidence validation](../../crates/search-query/search-candidate-validator/FUNCTIONS.md). ReadRef, note citation binding, Inspect and Follow handlers are not present; root `Inspect` only inspects data-root state. |
| Root ownership and locking | [plain root](../../crates/search-runtime/search-runtime-owner/src/plain_root.rs), [Root rules](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md), [plain CONTROL](../../crates/search-control-redb/src/plain_control.rs), [CONTROL rules](../../crates/search-control-redb/FUNCTIONS.md). |
| Source identity and membership | [source family](../../crates/search-source/README.md), [source registry](../../crates/search-source/search-source-registry/src/lib.rs), [CONTROL publication](../../crates/search-control-redb/src/publication.rs). |
| Preparation ranges and units | [materializer](../../crates/search-prep/search-materializer/FUNCTIONS.md), [unitizer](../../crates/search-prep/search-unitizer/src/prepared.rs), [prep plan](../../crates/search-prep/README.md). |
| Search, selection, continuation and evidence | [query family](../../crates/search-query/README.md), [candidate validator](../../crates/search-query/search-candidate-validator/FUNCTIONS.md), [continuation](../../crates/search-query/search-continuation/FUNCTIONS.md), [daemon evidence resolver](../../bins/eliot-searchd/src/verified_query.rs). |
| MCP/native Skill delivery | [MCP owner](../../bins/eliot-search-mcp/FUNCTIONS.md), [package and Skill source](../../integrations/eliot-search/README.md). The registry owns delivery evidence and client scopes. |
| Stopped-root maintenance and archives | [daemon handlers](../../bins/eliot-searchd/src/collect_objects.rs), [archive handlers](../../bins/eliot-searchd/src/archive_export.rs), [retention rules](../../crates/search-runtime/search-retention/FUNCTIONS.md). |

Use the [caller-search method](WORKING_GUIDE.md#find-callers-before-changing-a-boundary) inside the selected
owner. Do not restore removed handlers or packages because an older map, test or historical revision names them.

<a id="new-modules"></a>
## New modules the programs add

These files do not exist yet. Each program creates its own under the name below and declares it from the bin root
`entry.rs` (daemon) or the crate's `prepared.rs` / `lib.rs`; the linked recipe defines its contents.

| Module | Program | Recipe |
|---|---|---|
| `bins/eliot-searchd/src/retained_read.rs` | W1 | [Read](../../crates/search-query/README.md) |
| `bins/eliot-searchd/src/managed_qdrant.rs`, `bins/eliot-searchd/src/win32.rs` | W2 (win32 also W8) | [managed Qdrant](../runtime/QDRANT_NATIVE_WINDOWS.md#win32-boundary) |
| `bins/eliot-searchd/src/scan_staging.rs` | W3b | [source family](../../crates/search-source/README.md) |
| `bins/eliot-searchd/src/published_delta.rs`, `crates/search-control-redb/src/publication/delta.rs` | W3c | [CONTROL](../../crates/search-control-redb/FUNCTIONS.md) |
| `bins/eliot-searchd/src/components.rs` | first of W2, W5, W7 | [package components](../../integrations/eliot-search/README.md#package-components) |
| `bins/eliot-searchd/src/embedding.rs` | W5 | [code locations](../../crates/search-prep/README.md#producer-code-locations) |
| `search-unitizer/src/prepared/codec2.rs`, `search-unitizer/src/structure/markdown.rs` | W6 (codec 2 is shared by W6, W7, W9–W11) | [code locations](../../crates/search-prep/README.md#producer-code-locations) |
| `bins/eliot-searchd/src/pdf_extract.rs`, `bins/eliot-searchd/src/owned_child.rs` | W7 (owned_child also W10) | [code locations](../../crates/search-prep/README.md#producer-code-locations) |
| `bins/eliot-searchd/src/worker.rs` | W8 | [worker](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md) |
| `search-unitizer/src/structure/rust_tags.rs` | W9/W10 | [code locations](../../crates/search-prep/README.md#producer-code-locations) |
| `bins/eliot-searchd/src/code_graph.rs`, `search-unitizer/src/structure/graph_facts.rs` | W10 | [code locations](../../crates/search-prep/README.md#producer-code-locations) |
| `bins/eliot-searchd/src/history.rs`, `search-unitizer/src/structure/commit_record.rs` | W11 | [code locations](../../crates/search-prep/README.md#producer-code-locations) |

`search-unitizer` is `crates/search-prep/search-unitizer`. When two programs need the same new module, whichever lands
first creates it and the other extends it.

## Keep the implementation small

The registered connected baseline and qualification limits are in the [work register](../audit/ANALYSIS_REGISTRY.md#work-register)
and its [verification evidence](../audit/ANALYSIS_REGISTRY.md#evidence-status). A code route or helper check alone
does not establish a user result. The removed projection-planner/publication package's rule page remains policy;
the concrete publisher is the daemon/CONTROL pair linked above. Build the actual owners and remove displaced
code with its callers.
