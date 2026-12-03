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

**Today.** Local Qdrant with native Code/BM25 behind an operator-started loopback server; redb control metadata;
immutable content-addressed objects for Source and Prepared evidence; CLI/MCP reach the query owners through an
owned stdio child. Publication replaces the whole generation, one exclusive root lock serializes every operation
and fixed corpus caps apply. These are current mechanisms and the defects that [W3](#w3) removes. They are not
product rules, and nothing new is built on them.

**Target: one self-contained embedded index.** Selected on 2026-12-03 from the
[inspected donor](../audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#embedded-index-donor); nothing is installed yet.

| Decision | Meaning |
|---|---|
| Engine | Tantivy as an in-process library with one index directory inside the data root. No server process, port, credential or operator step. |
| Published view | One index commit plus the immutable objects it references. A reader keeps the commit it opened for as long as it needs it. |
| Evidence in the index | Every indexed unit stores its evidence reference: source identity, Prepared reference, range, saved path, collection and class. A reader resolves and verifies results from the commit and the objects alone. |
| CONTROL | redb remains the writer's state: current sources, preparation outcomes and pending work. Readers do not open it. |
| Processes | Any number of reader processes and one writer per root, guarded by the engine's writer lock. The root lock becomes shared for readers and the writer and exclusive only for stopped-root maintenance (collection, import, initialization). |
| Updates | Per changed source: delete its units by source key and add the new ones, then one commit. Unchanged sources are not read, prepared, embedded or indexed again. |
| Vectors | One per retrieval unit, keyed by content and model identity, searched together with the lexical index ([W5](#w5)). |
| Removal | The Qdrant bridge, generation/collection staging, `--qdrant-url`, operator documentation and their tests leave with the cutover. No engine selector, second backend or fallback. |

The cutover preserves retained Source and Prepared objects and every [architecture contract](../architecture/README.md#invariants).
The index is rebuildable derived state: a schema change rebuilds it from Prepared objects and never migrates
evidence. Do not build a provider framework or keep the old engine "just in case".

## Next product work

Take the items in this order; the [registry](../audit/ANALYSIS_REGISTRY.md#resume) names the current one. Each
lands as connected changes with its real consumers (protocol, client, CLI, MCP, Skill) and its rows of the
[task comparison](TEST_CUTOVER.md#agent-navigation-comparison). An item is a user result, not a crate, a DTO
family or a placeholder handler. Read only the current item's section and the recipe it links.

| # | User result | Done when |
|---|---|---|
| [W1](#w1) | Agents run what is on main; a measured baseline exists | The installed MCP shows main's behavior; the seed tasks are recorded for file tools and for ELIOT |
| [W2](#w2) | Read known evidence directly | A reference emitted by Search or Exact is read after the emitting process has exited |
| [W3](#w3) | Search that is always there, for any number of agents and any corpus size | No server to start; parallel reads during indexing; a one-file edit costs one file; no size or count ceiling |
| [W4](#w4) | Find by name and path, search inside a scope, exact checks that scale | A file is found by its name; scope filters before ranking; Exact avoids a full scan and stays complete |
| [W5](#w5) | Find by meaning, in any language | Tasks phrased without the source's words reach the evidence; lexical tasks do not regress |
| [W6](#w6) | Orient through guides and structure, follow links | Guide → section/link → evidence → explanation on the comparison task |
| [W7](#w7) | Research documents: PDF first | A research question is answered from PDFs with page-cited evidence |
| [W8](#w8) | The index follows the files by itself | An edit becomes searchable without a command; freshness is visible |
| [W9](#w9) | Code outline for supported languages | The right definition among same-named ones, with its owner |
| [W10](#w10) | Definitions, references and callers | Precise relations with explicit coverage |
| [W11](#w11) | Why: version history | From a line to the commit and message that explain it |
| [W12](#w12) | Understanding that survives the session | Notes with staleness and a structural map for collections without guides |

Index work (W3–W5) precedes structure and formats (W6–W12) because catalogue, scope, view identity and
concurrency are index-shaped: Inspect and Follow built on today's generation view would be rewritten at the
cutover. W2 does not touch the engine and ships first. Update the packaged Skill only when its real tool/schema
exists. Later depth, unordered and only for a real workflow: OCR, a reranker, further formats and languages,
unsaved-editor overlays.

<a id="w1"></a>
### W1 — Ship main and record the baseline

Build the three binaries from main, package them through the [package source](../../integrations/eliot-search/README.md)
and reinstall for each client. Confirm on the installed MCP that Search returns short verified excerpts and Exact
returns line locations, which main has done since 2026-11-17. Then run the [seed tasks](TEST_CUTOVER.md#seed-tasks)
both ways — competent file tools and ELIOT — on the repository corpus and on one document collection.

Done when the registry holds, per task and per path, whether the expected evidence was reached, the number of
calls and the returned bytes, with source revision and commands. The
[2026-12-03 observation](../audit/ANALYSIS_REGISTRY.md#navigation-baseline-2026-12-03) of the stale installed
build is the starting point, not the baseline. No source change is needed unless packaging fails.

<a id="w2"></a>
### W2 — Direct Read

Follow the [direct-read recipe](../../crates/search-query/README.md#next-slice-direct-retained-read): add Read to
the existing one-shot request/outcome, SDK and worker, emit the reusable reference from Search and DecodedUtf8
Exact, and ship `eliot_read` and `read --range` with the emitter. Read needs neither the index nor a published
view. Keep current Search/Exact/window meaning.

Done when a reference from an earlier process is read after that process exited; batches, per-target failures
and transport paging behave as the recipe's table says; schemas, examples and the Skill are updated.

<a id="w3"></a>
### W3 — Embedded index: self-contained, concurrent, incremental, unbounded

Implements the [target](#selected-implementation). Land these steps in order:

1. **Search on the embedded index.** Build the index for one real root from its existing Prepared objects and
   serve the current Search contract from it: verified excerpt, citation, read reference. Develop it as the
   replacement on the working branch and compare it with the W1 baseline. No runtime engine selector.
2. **Cutover.** Index, publication, Search, windows and the Exact inventory use the index commit. Remove the
   Qdrant path listed under [removal](#selected-implementation); QUICKSTART gets the executed commands.
3. **Incremental update.** One Index run deletes and adds units only for changed sources and ends in one commit.
   Decide "unchanged" from content identity before any body is read or prepared.
4. **Concurrent readers.** A reader opens the latest commit without the writer lock. Parallel calls inside one
   MCP process and several MCP processes succeed while an Index run is in progress. `MCP_ROOT_BUSY` remains only
   for a second writer and for explicit maintenance.
5. **Remove the ceilings** listed below.

The index needs, by meaning: a unit key and a source key for deletes; the body with identifier-aware analysis;
saved path and file name as searchable fields; collection, class and kind as filter fields; the stored evidence
reference. Later items add fields (headings, symbols, stemmed prose) by rebuilding from Prepared objects.

| Ceiling today | Where | Replace with |
|---|---|---|
| 4096 sources; 16 MiB inventory capture | `MAX_SOURCES`, `MAX_CAPTURE_BYTES` in [publication.rs](../../crates/search-control-redb/src/publication.rs); `MAX_CURRENT_SOURCES`, `MAX_CURRENT_SOURCE_BYTES` in [current_source.rs](../../crates/search-control-redb/src/current_source.rs) | Ordered, paged catalogue iteration; no refusal by count or aggregate size |
| 1,000,000 points; 512 MiB staged; 8 retired generations | `MAX_POINTS`, `MAX_STAGED_BYTES`, `MAX_RETIRED` in the same publication.rs | Leave with generation staging; index segments carry no application cap |
| 8 MiB source object; 64 MiB prepared object | `MAX_SOURCE_OBJECT_BYTES` in [source-registry](../../crates/search-source/search-source-registry/src/lib.rs), `MAX_SOURCE_FILE_BYTES` in [safe-reader](../../crates/search-source/search-safe-reader/src/lib.rs), `MAX_PREPARED_OBJECT_BYTES` in [collect.rs](../../crates/search-source/search-revision-store/src/collect.rs), `MAX_SOURCE_RESULT_BYTES` in [app.rs](../../bins/eliot-search/src/app.rs) | Streamed acquisition and hashing. Large objects are stored and verified in segments, so reading a range touches only its segments; offsets in citations stay absolute |
| 64 results per request | `MAX_ITEMS` in [provider-protocol](../../crates/search-provider-protocol/src/lib.rs), `MAX_HITS` in the bridge | The caller's limit, delivered in pages with a continuation; page size is a transport setting |
| 120 s request and window lifetime | `MAX_REMAINING_MS`, `MAX_WINDOW_TTL_MS` in provider-protocol | A caller-chosen deadline without a fixed maximum; long work pages and continues. After W2 a window is only a paging convenience |
| 64 KiB expansion and unit text | `MAX_EXPANSION_BYTES`, `MAX_UNIT_TEXT_BYTES` in provider-protocol | Read of any requested range, paged by the transport frame |
| 8 MiB frame | `MAX_FRAME_BYTES` in [bounds.rs](../../crates/search-contracts/src/bounds.rs) | Stays as the transport page size: a frame boundary pages the response and never drops requested work |

Guards on the product's own input stay: argument, configuration, environment and path lengths, root layout
entries and query text length. They do not bound user data.

Done when no server or endpoint argument exists; two parallel searches during an Index run both succeed; a
one-file edit prepares and indexes one source; a corpus of at least 100,000 files and a single file of at least
1 GiB are indexed, searched and read with working memory independent of their size; and initial build, no-op,
one-file edit, cold query and disk use are recorded in the registry. Those two sizes are test cases, not limits.

<a id="w4"></a>
### W4 — Names, paths, scope and exact checks at scale

- **Scope.** The Search request gains collections, path prefix, class and kind, applied as index filters before
  ranking, and a result-unit choice (passage or document). Unknown or empty scope never widens.
- **Names.** Path components and file names are matched with identifier-aware analysis, prefixes and fuzzy
  terms. A name or path query returns catalogue entries from the index without body I/O. Headings (W6) and
  symbols (W9) join the same fields later.
- **Prose.** Add stemmed analysis for natural-language text, English and Russian first.
- **Class.** Classify a source by its path relative to the collection root, not by absolute-path ancestors.
  Class becomes a filter and an explicit request preference; remove the fixed class weights.
- **Exact.** Add an n-gram field as a prefilter that cannot omit matches for literals of at least three bytes;
  verify candidates on retained bytes and keep the coverage statement. Shorter literals and Raw-only sources scan.

Done when the "file by name" seed returns the file itself first; a scoped query returns nothing outside its
scope; and Exact with the prefilter returns exactly the matches of the linear scan on the comparison corpus.

<a id="w5"></a>
### W5 — Semantic discovery

- **Producer.** A local ONNX embedding model, loaded from model files that an explicit install step places on
  disk. No download at query or index time. Candidates and their inspected facts are in the
  [semantic donors](../audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#semantic-donors); pin exact versions with the code.
- **Model.** Multilingual and permissively licensed. Choose among at most three candidates by the seed tasks
  without lexical overlap and across languages, and by embedding throughput and bytes per unit.
- **Vectors.** One per retrieval unit, keyed by unit content digest and model profile, stored under the data
  root and referenced by the index commit. Embedding is incremental and resumable; lexical search works while
  it catches up, and the response states semantic coverage.
- **Search.** Start with an exact scan over quantized memory-mapped vectors. Adopt an approximate index only
  when measured latency on a real corpus requires it.
- **Fusion.** Reciprocal rank fusion of the lexical and vector candidate lists inside the query core. Scope
  applies to both; each hit lists the signals that matched.

Done when the "idea in other words" and "Russian query over English sources" seeds reach their evidence within
the first five results, the lexical seeds do not regress, and throughput, bytes per unit and query latency are
recorded.

<a id="w6"></a>
### W6 — Structure and guided navigation

Follow the [Markdown producer](../../crates/search-prep/README.md#first-structural-producer) and the
[guide, outline and link recipe](../../crates/search-query/README.md#guide-outline-and-link-navigation).
Current Prepared v1 has only text and unit ranges: structure needs a versioned codec, explicit producer-profile
selection/regeneration, preserved old reads and the inspected parser dependency. Inspect composes path, outline
and cue lookup in one operation and connects a known fragment to its named container with ready-to-use Read
arguments. Purpose passages and descriptive link text come through ordinary verified reads, not an intent
extractor. A missing guide falls back to available structure and discovery.

The view identity for catalogue operations is the index commit from W3. Headings feed the name fields of W4.
This route supports document links into code, not compiler-resolved callers.

Done when, on the explanation seed, purpose and why-to-read cues lead to the right section and source and to an
explanation supported by linked passages and direct reads, and old references still read after a new commit.

<a id="w7"></a>
### W7 — Research documents: PDF first

- **Extracted representation.** Retained original bytes → extracted UTF-8 text, a coordinate map (page → text
  range) and per-page gaps → an ordinary Prepared artifact of representation Extracted. The same reader and the
  same index serve it; citations carry the page; Exact gains an Extracted mode. No query-time extraction.
- **Donor.** Run both [inspected candidates](../audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#document-extraction-donors)
  over the document collection of W1 and choose by text recall on two-column papers, reading order, tables,
  failure rate and speed.
- **Pages without a text layer** are reported per page as unsupported. OCR is later depth.
- **Metadata.** Title, authors, abstract and bibliography where the producer supplies them, as name fields for
  discovery and as orientation for a collection. A bibliography entry is followed to a document in the
  collection only when an identifier matches (DOI, arXiv id, exact title); otherwise it stays unresolved.
- **Then** HTML, notebooks (cells as coordinates), DOCX and LaTeX/BibTeX through the same route.

Done when the research seed is answered from a PDF collection with page-cited evidence and unreadable pages are
listed, not skipped.

<a id="w8"></a>
### W8 — Continuous freshness

Each connected MCP server runs the existing reconcile loop of `watch` as an owned child. The engine's writer
lock leaves all but one of them idle, and an idle one retries at its interval, so one writer follows the sources
for as long as any client is connected. After W3 it does not block readers. On request, a result compares the
retained revision with the live file (size and modification time, content digest on demand) and says if it differs.

Done when an edit becomes searchable without a command, the time from save to searchable is recorded, and a
stale result is marked.

<a id="w9"></a>
### W9 — Code outline

Start with the [Rust outline recipe](../../crates/search-prep/search-code-enricher/FUNCTIONS.md) and add the
narrow capture that gives a method its owning `impl` type. Then Python, TypeScript/JavaScript, Go, C/C++ and
Java: each is a grammar and its tags query under its own structural profile, through the same Prepared artifact,
Inspect and Read. Definition names join the name fields of W4. Unsupported languages keep text navigation.

Done when the "right file, wrong wrapper" and duplicate-name seeds reach the right definition with its owner.

<a id="w10"></a>
### W10 — Precise code relations

Ingest SCIP index files that the user's own toolchain produces
([inspected producers](../audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#code-and-history-donors)). ELIOT never
runs a compiler, build script or language server on a source: that would break no-execute input handling. Bind
an index to retained revisions by path and content digest, and report documents that do not match. Follow
returns definitions, references and implementations one hop at a time, each with its use site, producer and
coverage. An empty result is not proof of no usage.

Done when the "definition and callers with duplicate names" seed is answered with explicit coverage.

<a id="w11"></a>
### W11 — History

Read a repository's object database through a library, without the `git` executable, hooks or configured
commands. Each commit is a source of class history: message, author date and changed paths, added incrementally.
Follow leads from a location to the commits that last changed it and from a commit to its changed locations.
Line-level blame in the inspected donor is early; qualify it on real repositories and fall back to "commits that
touched this file" where it is unavailable or too slow.

Done when a "why was this changed or removed" seed reaches the commit message that explains it.

<a id="w12"></a>
### W12 — Notes and the structural map

- **Notes.** A designated directory is a collection of ordinary Markdown sources. The links of W6 give each
  note's cited sources; a note is marked stale when a cited source's current revision differs from the cited
  one. Inspect and Search show the mark.
- **Structural map.** Per collection, from facts W6, W9 and W10 already store: entry guides, directory and
  module responsibilities quoted from authored text, and the files, definitions and documents with the most
  incoming links and references. Update it at Index time for changed sources only; Inspect returns it scoped.

Done when orientation works on a collection without guides and a returning session reuses a note and sees it
marked stale after an edit.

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
W3 redefines PublishedView as an index commit, PhysicalTextIndexProfile as the index schema and analysis, and
the point binding of EvidenceRef as the indexed unit key.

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

The bridge and publisher recipes describe today's engine. W3 replaces them with one index owner recipe written
with the code; do not extend them.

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
### 3B. Qdrant source-local incrementality — retired

Superseded by [W3](#w3): incremental publication, old-view reads and concurrent readers come from the embedded
index's commits and segments. Do not build Qdrant occurrence/validity history, unguarded upserts or physical
deletion under live views. The [declared corpus profile](TEST_CUTOVER.md#predeclared-stage-3a-corpus-qualification-profile)
remains a recorded historical workload, not a size limit.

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
Selected V1 measurements stay in the registry; they are not pending prerequisites for a known retained read or
evidence of all-platform/large-corpus readiness.

### 6. User-required agent delivery — DONE in recorded native scopes

Native client → MCP → existing SDK → owned daemon → query owners is connected for the recorded AD1 client scopes.
The [MCP owner](../../bins/eliot-search-mcp/FUNCTIONS.md) names actual schemas, output and cancellation; the
[package source](../../integrations/eliot-search/README.md) owns delivery. Historical versions, installed artifacts
and model workflows are [scoped evidence](../audit/ANALYSIS_REGISTRY.md#agent-delivery), not current-head checks.
New handlers, compact output and the corresponding Skill instructions ship together through this path.

<a id="lifetime-and-lock-order"></a>
<a id="publication-and-retrieval"></a>
## Lifetime and lock order

PlainRootGuard covers current operations and the published query snapshot through complete output flush.
Publication borrows short durable transactions from one ControlWriter/Database across Index/staging/upload.
No transaction spans object/backend I/O. Explicit close precedes final CAS and native read-only acceptance;
publication commits bounded metadata and completely validates
its matching snapshot before reporting visibility. No final transaction copies the corpus. Ordinary search
pins that committed snapshot and verifies only returned evidence/objects; it does not run acceptance again.

The current root-owned child serializes these operations. W3 replaces that: a reader holds the root lock shared
and its index commit for the length of one request or window, the writer holds the engine's writer lock, and
only stopped-root maintenance is exclusive. Continue/Expand retain their original view/order. No writer/view/
window mutex or mutable shared borrow spans I/O. Cleanup of superseded index files and retired objects must
preserve every live reader and unresolved target obligation; last guard drop performs no deletion. Window cursor
changes follow complete terminal output.

## Slice completion

Real entrypoint, real consumer, concrete owner and removed displaced route; no silent fallback or fabricated
readiness. Run the narrow check/Clippy loop after code and the [source merge gate](WORKING_GUIDE.md#merge-gate) before landing.
Update one owning rule, affected links and registry next step. A documentation change does not complete an implementation stage.
