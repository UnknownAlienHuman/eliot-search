# Agent-oriented analysis behavior

[Architecture](../architecture/README.md) defines the goal: useful understanding of large code, text and research
collections at low total cost. This page describes required workflows, not implementation status. Current handlers
and missing operations are named by the [query owner](../../crates/search-query/README.md); executed behavior belongs
in the [registry](../audit/ANALYSIS_REGISTRY.md#resume).

When connected, operations must share the same application implementation and evidence across CLI and MCP.
Transport does not create a second query, selection or result implementation. No model loop, recipe host,
graph database or package topology is prescribed.

## Core result

A discovery result provides distinct source documents, their saved locations, candidate ranges and read references,
with the observed grouping basis and material coverage facts. A requested document count counts documents, not
chunks, excerpt bytes or rendered cards that happen to fit. Read returns verified text for selected ranges.
Keep available paths/titles readable and avoid repeated source metadata. Batch related reads when that removes
round trips. Exact checks are never reported as completed without execution.

Expose a copyable read reference that preserves the binding without asking the model to reconstruct internal
ObjectRef/point/control fields. Show the source header once per representation; hits refer to it with ranges.
Keep machine validation in the core/SDK and offer diagnostics only when needed. Indexed candidate locations and
verified text have different meanings; compact output preserves that distinction, requested items and real gaps.

The common scope selects a collection or source set and may narrow by available path, type, revision or metadata.
Apply it before top-k and preserve it across operations within that view. A standalone citation read explicitly
selects its retained revision as described in the [architecture](../architecture/README.md#invariants).
Unknown and empty selections never widen. Type and location are source facts, not universal relevance weights:
documentation can be primary evidence
for a research task. Query intent and actual corpus observations must justify ranking and diversity choices.

Ranked retrieval is navigation. It does not prove identity, correctness, consensus, completeness or absence. Exact
operations own those claims over the inventory, predicate and representation they actually evaluate.

## Required user workflows

### Choose the next operation

| What the agent knows | First useful operation | Context to return |
|---|---|---|
| Exact retained reference and range | Read directly | Requested text and its citation; no ranking or window |
| Path or filename | Lookup in the selected saved catalogue, then read/inspect | Matching paths and refs; ambiguous names stay separate |
| Source, but not the relevant part | Inspect its available outline | Headings/signatures, parent/ranges and read refs; bodies on demand |
| Exact spelling or a literal claim | Exact within a narrow scope; indexed acceleration must preserve that predicate | Matching ranges and the actual coverage; no semantic rewrite |
| Topic or unfamiliar terminology | Scoped ranked document discovery, then selected reads | Requested distinct documents with candidate locations and read refs; optional semantic work only when justified |
| Known entity/link | Follow one selected relation kind/direction | Origin, target/candidates and producer/coverage; selected bodies on demand |

These are operation choices, not an extra router or prescribed tool-call chain. A caller with an exact location
skips inventory/search. Path/name matching uses saved metadata, not a whole-body search. Unsupported structure or
relations are explicit; literal candidates remain available under their own meaning.

### Orient an unfamiliar repository

Start from a bounded inventory and available hierarchy: projects/documents, paths/titles, sections or code outlines,
with exact locations for the next read. Show useful entry files, definitions, configuration, tests and documents
when actual prepared facts support them. Do not infer an architectural verdict from filenames or lexical rank.
The first useful response does not require a generated map or summary of the entire corpus.

Report what is published, known newer source observations, unsupported/unfinished work and available handlers from
existing state. Do not add a full source scan merely for a status summary. A corpus delta names the two actual
observations/views compared; neither saved inventory nor absence of known lag proves live filesystem freshness.

### Read known evidence

Accept a known source revision and range or supported structural element directly, including a bounded batch.
Reading must not require finding an Exact needle, reopening a search or obtaining an emitted window locator first.
Return the requested verified content and coordinates; parent/adjacent context is an explicit reading choice.
Merge overlapping requested ranges where this preserves meaning and avoids repeating text.

A batch shares the original deadline and cancellation. Reuse a verified representation for its ranges, process
representations without retaining every body, and return per-reference unavailable/unsupported outcomes. Real
transport paging preserves the original ranges and identifies the exact remainder; a partial batch is not success
for every requested item. Line counts do not bound physical response size, so transport still checks encoded bytes.
There is no extra aggregate-read quota that silently leaves accepted targets unread.

Read the requested retained representation. For extracted text, preserve the mapping to available page/section/
region coordinates and disclose losses; never fabricate raw-byte identity. Missing or collected revisions are
unavailable, with no latest/live fallback. A direct read proves only its cited spans, not a fresh corpus-wide view.

### Inspect an entity

Start with an explicit location or actual observed definitions/occurrences. Preserve ambiguity between same-named
definitions. Show the containing structural element and related evidence when available. A mention, comment or
string is not automatically a definition; syntax is not compiler-resolved call truth.

### Follow evidence links

Follow actual document references, imports, definitions, uses or other produced relations from a selected source
revision. Return both the relation's origin and target location, or an unresolved/unsupported result. Resolve
against the chosen view; do not silently follow a newer revision or infer relationships from similar names.
Simple relation records suffice; no universal knowledge graph or semantic ontology is required.

| Produced relation | What it establishes | What it does not establish |
|---|---|---|
| Parsed document link/citation | A use site and, when separate, its definition name a destination; local resolution may identify its source/fragment | That destination text is a verbatim use-site span or that the target supports the surrounding claim |
| Syntax/import/name observation | The parser observed that construct at a retained location | Resolved runtime calls, dependency identity or complete usage |
| Language-indexer relation | A producer resolved symbol identities under its indexed revision/configuration | All dynamic usages, unindexed dependencies or universal completeness |

Store outgoing records with their prepared source and add reverse lookup only for an actual incoming-link
consumer. Bound one-hop results and return target refs before bodies. Further traversal is explicit; do not
expand a transitive graph or run whole-corpus PageRank per request. A heuristic name match stays labelled even
when it is useful. Analyses such as impact/comparison collect these facts; the agent supplies the interpretation.

### Compare selected implementations

Compare explicit source-backed subjects over requested axes such as interface, validation, side effects, callers,
tests and documentation. Show exact evidence and unknown axes. Equal names or scores do not prove equivalence,
and repeated forks/copies are not independent confirmation without real lineage evidence.

Keep observations tied to revision and applicable configuration/condition. Conflicting evidence and mutually
exclusive variants remain separate. The agent can build an explanation from returned facts; Search does not
invent an unconditional behavior claim or manage the comparison task.

### Navigate documents

Use the same retained/prepared/evidence path for supported sections, pages, tables and references. Preserve their
hierarchy so a passage can lead to its parent and neighbouring material without another broad search. Retain the
transform identity, coordinates and extraction gaps. Citation does not establish support or contradiction.
Unsupported formats are explicit; no hidden network, query-time extraction or model fallback.

### Verify an exact predicate

Evaluate a stated raw-byte, decoded-text, extracted, symbol or structural predicate over one pinned inventory.
Report complete-with-match, complete-no-match, incomplete or invalid with item/byte accounting. Only connected
producers support their respective predicates. A lexical top-k response never substitutes for this operation.
An indexed prefilter must preserve all possible matches in the declared representation before it can support
exhaustive verification. Tokenized term/phrase matching is not arbitrary literal-byte or source-text regex matching.

## Progressive use

An agent can enter through an inventory, a query, a known source or a citation. Return a small useful first step,
then allow direct reads, following links, pagination and exact checks. Excerpts should select useful matching
passages and respect available line/section/function boundaries; an arbitrary prefix is not a relevance guarantee.
Small output does not imply cheap upstream work: count actual source reads, integrity work and backend operations.

A transport page is part of the same requested result, not a new smaller search. Keep task completion, page
delivery and exhaustive coverage distinct. For the ordinary ten-document request, return all ten compact cards
in one call when ten candidates are available; nearby text is requested separately. Do not repeat a complete
outline/source header on every expansion. Keep tool descriptions small and non-overlapping. Count the result
the host actually inserts into model context, including text/structured duplication, not just the private frame.

One QueryWindow may retain final ordering and a pinned view for same-session paging/context. Restart/disconnect
may expire that window. A one-shot response must not advertise an unusable continuation token. A citation has
separate meaning: direct reading remains possible while its retained evidence is available, without preserving
the old search session or promising indefinite history.

## Retrieval and evidence boundary

The [selected implementation](../implementation/README.md#selected-implementation) currently uses Qdrant BM25.
The product contracts do not require a particular engine. Selection, stable evidence and bounded operations stay
common; do not add parallel permanent backends or a provider framework merely to evaluate a replacement.
Base ranking-statistics population and request-only candidate narrowing remain distinct. Unsupported scoring
scope must be explicit; do not claim a filter also isolates IDF or scan the corpus per query to manufacture it.

Resolve a discovery nomination through the chosen view to its saved source/representation/unit range. This
metadata lookup supplies a location to read, not verified text or an exact match span. Read verifies actual bytes
and binding before emitting a quotation. Reuse verified data within its valid lifetime. Provenance alone does not
establish relevance; a catalogue reference alone does not establish that the retained body remains available.

## Optional depth

Bounded orientation, scoped search and direct reading are core outcomes. Individual language parsers, SCIP/LSP
indexers, format extractors, editor overlays and models are concrete optional producers: lack of one must remain
visible without blocking supported navigation. Reuse maintained donors instead of implementing a compiler,
document parser or model orchestration system. Add a producer only with:

- a real workflow and caller;
- exact source/profile identity and mapped coordinates;
- bounded work and explicit unsupported cases;
- the common preparation/evidence/operation path;
- removal of displaced scaffolding or duplicate ownership.

Semantic search or reranking must improve a measured workflow at acceptable preparation/query cost. Generated
labels and summaries remain derived assistance. Search owns neither free-form research planning nor task authority.

## Evidence for delivery

Use the small [file-navigation comparison](../implementation/TEST_CUTOVER.md#agent-navigation-comparison) across
code and document tasks, including direct Markdown reads and questions without literal term overlap. It checks
correct evidence, ambiguity, unsupported relations, old revisions and all reads needed to finish the task.
The same checklist owns context/call/I/O measurements; do not copy a second task matrix here or claim that an
engine or tiny snippet is cheaper from an isolated timing.
