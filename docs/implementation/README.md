# Implementation sequence

[Architecture](../architecture/README.md) and [local scope](../architecture/LOCAL_SCOPE.md) define the product.
This page owns delivery order and cross-owner values. Use [code map](CODE_MAP.md) to find existing files and
[working guide](WORKING_GUIDE.md) for checks/updates. The [registry](../audit/ANALYSIS_REGISTRY.md#resume) owns current progress.

## Connected path

The current binaries expose four root operations, explicit file/tree index, retain-file, retained-only
prepare-source, publish-prepared, foreground watch and framed read-only Search/Raw/DecodedUtf8 Exact. The connected path reaches source/current row, complete preparation/current outcome,
Qdrant generation/current evidence/view and verified excerpts/citations. Publication returns generation
state/counts; Search and Raw/DecodedUtf8 Exact are read-only query operations. Their exact native scopes belong in the registry;
Same-session Continue/Expand/expiry, stopped-root collect-objects and plain archive-export/import are connected too. The
[registry](../audit/ANALYSIS_REGISTRY.md#work-register) owns their exact qualification scopes and remaining work;
connected commands do not imply an installed baseline or completion of the product. MCP/native-Skill delivery
is DONE in Stage 6's recorded client scopes; prior V1 completion retains its earlier selected scope.

```text
selected source → stable acquired bytes → immutable ObjectRef/current SourceRecord
→ prepared representation or explicit gap → Qdrant generation + matching published evidence
→ Search / scoped retained-source Exact → verified excerpt → CLI or MCP
```

One OS account, one machine, plain storage. No encrypted profile, key handoff, pairing/grants or multi-user system.
Preserve user data and unpublished #598 work without depending on it. A boundary is a responsibility, not a required crate.

## Selected implementation

The current engine is local Qdrant with native Code/BM25; redb owns control metadata and immutable objects own
source/prepared evidence. CLI/MCP reach existing query owners through an owned stdio child. Stage 3A publishes
fresh complete collections and the root lock serializes operations. These are current mechanisms, not product
invariants or evidence that the large-corpus requirements are complete.

An embedded engine such as Tantivy is an unselected replacement candidate, not an installed dependency, parallel
backend or fallback. Evaluate a replacement only as a small real ingest/search/read/edit/old-view/restart path
against the working baseline. Inspect the donor's actual scope, update/snapshot and exact-match semantics; compare
workflow quality, update cost, I/O, memory/disk, deployment and owned code. A winning cutover must preserve retained
data and remove the displaced route/dependencies. Do not build a provider framework or multiple prototypes first.

## Next product work

The December 2026 product priorities extend the recorded V1/AD1 scope; the following outcomes are not delivered.

The first useful slice is document discovery plus direct reading. Reuse Qdrant's native source grouping and
existing CONTROL locations for document cards, then the saved UTF-8 artifact for requested text. This removes
unit-count ambiguity and unnecessary body verification during discovery. No new reference database, parser
platform or backend replacement is required.

| Order / user result | Change the existing path | Stop condition |
|---|---|---|
| 1. Find N documents and read selected retained ranges | [Query recipe](../../crates/search-query/README.md#next-slice-direct-retained-read), native grouped bridge query, protocol/client, daemon and CLI/MCP; move Search window consumers with the new cards | N counts distinct documents; discovery returns their locations without body I/O; Read returns requested old bytes after restart without Search/window/Qdrant; task correctness and the agent/file comparison pass |
| 2. Find paths and narrow discovery | Paged CONTROL catalogue and selection, Search/bridge, then compact scoped Exact output through its core owners | A known path leads to a read; pages do not materialize the population; filters apply before top-k; scope never widens; formatting preserves Exact coverage and output-committed window cursors |
| 3. Read sections and follow document links | [Preparation](../../crates/search-prep/README.md#first-structural-producer) plus Inspect/Read/Follow consumers | Markdown headings, enclosing sections and link occurrences have exact retained offsets; local resolution and unsupported fragments are distinct |
| 4. Add code/document depth for a demonstrated task | Concrete syntax, language-index or format producer using the same representation/reader | Outlines and relations save work on the comparison tasks; producer coverage and ambiguity remain visible |

Each slice includes a short [agent/file-navigation comparison](TEST_CUTOVER.md#agent-navigation-comparison).
Update the packaged Skill only when its real tool/schema exists. This table selects connected outcomes, not new
crates, services, DTO hierarchies or placeholder handlers.

SearchRequest is also used by Search windows: move their count/card validation in the same cutover. Continue pages
the selected cards; Read opens their text, while Expand keeps only its verified Raw/DecodedUtf8 anchors.
Exact/window scan semantics remain unchanged. Compact formatting never discards requested
items or stands in for correct paging. Basic Skill corrections for available selectors can land independently;
new Search/Read instructions ship with the working handlers.

The first outcome remains unqualified until the real 10,000-document comparison passes. The current CONTROL,
publication and QuerySummary source ceilings must support that corpus; smaller wiring tests cannot close it.

Ranked scope is not a DTO-only extension. The new document query uses one BM25 grouping request with whole-collection
IDF and removes the current unconditional source-class scoring lanes. Expose the already indexed source_class
as explicit candidate narrowing through the shared request and grouped query. General source-ID/path sets remain
unsupported until their real indexed
projection is connected. Do not post-filter top-k or serialize an entire path scope as an unbounded ID list. Candidate
narrowing does not isolate scoring statistics; report the actual population. Existing default search must work.

Address measured scale costs alongside these slices: page catalogues, reuse unchanged bodies/preparation, avoid
unnecessary no-op acceptance and share valid verified reads. Measure initial/no-op/small-edit and concurrent
reading on representative mixed collections. The current 4096-source/8 MiB-object caps, full generation replacement,
full-object verification and exclusive root ownership are limits, not qualified large-corpus behavior.

Choose the smallest mechanism that meets those workloads. Prefer maintained engine commit/snapshot/segment
facilities over new custom publication history. Qdrant-specific Stage 3B remains conditional; engine replacement
is an unselected measured option, not a prerequisite to navigation. Do not add unguarded upserts or drop locks.
The [donor evidence](../audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#agent-navigation-donors) explains what to reuse.
This update changes documentation only; progress remains in the existing registry.

<a id="minimal-cross-owner-values"></a>
## Cross-owner values

| Value | Meaning |
|---|---|
| PlainRootGuard | Current root-owner type retaining the root path and process-lock handle |
| ObjectRef | Format version, kind, content address and exact length; no crypto profile |
| SourceRecord | Source identity, non-reset row/registration guard, retained reference and selection facts |
| PreparedRef | Exact input ObjectRef, transform identity and artifact/outcome |
| PhysicalTextIndexProfile | Actual Qdrant schema/resource settings and retrieval-text composition |
| QueryScoringProfile | Request-time BM25 settings; not a reason to rebuild |
| PublishedView | Exact physical collection/profile and matching owned redb read snapshot |
| EvidenceRef | Point/source/prepared binding, representation and range |
| Execution context | Original absolute deadline, cancellation and finite work; root APIs take these directly |
| RequestContext | Discovery execution plus pinned view/selection; Search adds scoring; standalone Read uses execution plus its exact refs without a view |

These are meanings, not an instruction to create a public type or crate for every row. Root/object/preparation/
publication use execution state only. Lower I/O cannot reset budgets. Exact needs no scoring. Continue/Expand use
the window's original view/results, not the latest index. Stage 2/3A has no intra-generation sequence/validity model.

<a id="owners"></a>
## Owners

| Responsibility | Owning recipe |
|---|---|
| Invocation/settings | [Daemon bootstrap](../../bins/eliot-searchd/src/app/bootstrap.rs), [settings rules](../../crates/search-config/FUNCTIONS.md) |
| Root/lock/shared file publication | [Root](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md) |
| Immutable bytes | [Objects](../../crates/search-source/search-revision-store/FUNCTIONS.md) |
| Acquisition/current source/inventory | [Source family](../../crates/search-source/README.md) |
| Transformation/unit ranges | [Materializer](../../crates/search-prep/search-materializer/FUNCTIONS.md), [unitizer](../../crates/search-prep/search-unitizer/FUNCTIONS.md) |
| Text meaning/index profile | [Lexical](../../crates/search-lexical/FUNCTIONS.md) |
| Qdrant SDK/readback | [Bridge](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md) |
| Publication/recovery/generation cleanup | [Publisher](../../crates/search-index-qdrant/search-publication/FUNCTIONS.md) |
| Typed metadata/read snapshots | [Control](../../crates/search-control-redb/FUNCTIONS.md) |
| Selection/evidence/query | [Query family](../../crates/search-query/README.md) |
| Framing/client/presentation | [Protocol](../../crates/search-provider-protocol/FUNCTIONS.md), [client](../../crates/search-provider-client/FUNCTIONS.md), [CLI](../../bins/eliot-search/FUNCTIONS.md) |
| Composition | [Daemon](../../bins/eliot-searchd/FUNCTIONS.md) |
| Offline maintenance/import | [Maintenance](../../crates/search-runtime/search-retention/FUNCTIONS.md) |
| MCP/native-Skill delivery | [MCP owner](../../bins/eliot-search-mcp/FUNCTIONS.md), [package/skill source](../../integrations/eliot-search/README.md) |

<a id="delivery-sequence"></a>
## Delivery sequence

Start new work at [next product work](#next-product-work). The stages below locate the existing baseline and
its affected owners; they are not a second task queue. Read one only when changing that path. Exact run scopes,
source revisions and known limits belong to the [evidence index](../audit/ANALYSIS_REGISTRY.md#evidence-status).

<a id="1-foundation--invocation-settings-and-root"></a>
### 1. Foundation — invocation, settings and root

CLI/daemon dispatch reaches typed settings and the shared plain-root/control owners for inspect, initialize,
check-existing-owner and explicit incomplete-init discard. Help and malformed command shape finish before root
effects. Preserve the original deadline, user files and the root guard through terminal output.
See [actual dispatch](CODE_MAP.md#existing-dispatch-to-replace), [settings](../../crates/search-config/FUNCTIONS.md)
and [root ownership](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md). Retired binary routes stay removed.

<a id="2-walking-skeleton--one-file-to-one-cli-result"></a>
### 2. One file to one CLI result

The connected path is acquisition → retained Source/current row → saved Prepared UTF-8/current outcome → fresh
Qdrant collection and matching CONTROL publication → verified retained excerpt. Empty/preparation-gap sources
remain in the published inventory. Publication returns state; Search verifies only nominated retained evidence.
Preparation and query do not reopen live paths. Reuse Prepared hydration for adjacent pages of one source.
Owners are [source](../../crates/search-source/README.md), [preparation](../../crates/search-prep/README.md),
[publication](../../crates/search-index-qdrant/search-publication/FUNCTIONS.md) and [query](../../crates/search-query/README.md).

<a id="3a-fresh-generation-convergence"></a>
### 3A. Fresh-generation convergence

`index PATH` refreshes that explicit scope; bare `index` reloads the deduplicated saved selections. Only confirmed
in-scope absence removes current membership. Index uses guarded recovery; ordinary reads do not repair. Watch
runs non-overlapping saved-selection Index children and releases the root while idle. Current publication replaces
the complete generation and preserves old referenced evidence through the selected cleanup rules.

Use [source acquisition](../../crates/search-source/README.md),
[publication/recovery](../../crates/search-index-qdrant/search-publication/FUNCTIONS.md) and
[root ownership](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md). Keep desired/current comparisons,
restart guards and the existing exclusion while replacing their actual costs; current implementations do not
qualify the architecture's larger-corpus or concurrent-reader targets.

<a id="3b-measured-incremental-publication"></a>
### 3B. Qdrant source-local incrementality — only when 3A budgets fail

Add Qdrant-specific occurrence/validity history only if measured workloads need it and it wins against simpler
engine facilities. Complete-source deltas must preserve old views and scoring convergence; oversized work needs
an explicit outcome. No unguarded upserts or physical deletion under live views. Ordinary unchanged-source reuse
does not require this machinery. Preserve the [declared corpus budgets](TEST_CUTOVER.md#predeclared-stage-3a-corpus-qualification-profile);
a donor-backed replacement remains an unselected measured option under [next product work](#next-product-work).

### 4. Exact and live session

Raw and saved DecodedUtf8 Exact scan a declared retained inventory without Qdrant or a live-file fallback.
Coverage and presentation limits are separate. Only a fully verified zero-match scan can establish a complete
negative. DecodedUtf8 verifies both Source and Prepared plus their identity map; Extracted has no connected producer.
The [Exact owner](../../crates/search-query/search-exact/FUNCTIONS.md) defines scan behavior;
[windows](../../crates/search-query/search-continuation/FUNCTIONS.md) define fixed expiry, original-view paging,
expansion and output-committed cursor progress. A session locator is not the new standalone read reference.

### 5. Maintenance and selected product depth

Stopped-root collection and plain archive export/import use the existing root exclusion, verified object closure
and preservation of unknown/user data. Import retry is bound to its actual incomplete import; ordinary open does
not repair it. The [maintenance owner](../../crates/search-runtime/search-retention/FUNCTIONS.md) owns those rules.
Selected V1 measurements and optional-depth decisions stay in the registry; they are not pending prerequisites
for a known retained read or evidence of all-platform/large-corpus readiness.

### 6. User-required agent delivery — DONE in recorded native scopes

Native client → MCP → existing SDK → owned daemon → query owners is connected for the recorded AD1 client scopes.
The [MCP owner](../../bins/eliot-search-mcp/FUNCTIONS.md) names actual schemas, output and cancellation; the
[package source](../../integrations/eliot-search/README.md) owns delivery. Historical versions, installed artifacts
and model workflows are [scoped evidence](../audit/ANALYSIS_REGISTRY.md#agent-delivery), not current-head checks.
The new direct-read handler, compact output and corresponding Skill instructions ship together through this path.

<a id="lifetime-and-lock-order"></a>
<a id="publication-and-retrieval"></a>
## Lifetime and lock order

PlainRootGuard covers current operations and the published query snapshot through complete output flush.
Publication borrows short durable transactions from one ControlWriter/Database across Index/staging/upload.
No transaction spans object/backend I/O. Explicit close precedes final CAS and native read-only acceptance;
publication commits bounded metadata and completely validates
its matching snapshot before reporting visibility. No final transaction copies the corpus. Ordinary search
pins that committed snapshot and verifies only returned evidence/objects; it does not run acceptance again.

The current root-owned child serializes these operations. Later concurrent sessions may clone their view under
a short lock; Continue/Expand retain that original view/order. Do not introduce a view manager or lock before
an actual concurrent consumer needs one. No writer/view/window mutex or mutable shared borrow spans I/O.
Retired-generation cleanup must preserve every live view/window and unresolved target obligation; last guard
drop performs no deletion. Window cursor changes follow complete terminal output.

## Slice completion

Real entrypoint, real consumer, concrete owner and removed displaced route; no silent fallback or fabricated
readiness. Run the narrow check/Clippy loop after code and the [source merge gate](WORKING_GUIDE.md#merge-gate) before landing.
Update one owning rule, affected links and registry next step. A documentation change does not complete an implementation stage.
