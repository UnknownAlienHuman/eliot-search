# Agent-oriented analysis behavior

[Architecture](../architecture/README.md) defines the goal: useful understanding of large code, text and research
collections at low total cost. This page describes required workflows, not implementation status. Current handlers
and missing operations are named by the [query owner](../../crates/search-query/README.md); executed behavior belongs
in the [registry](../audit/ANALYSIS_REGISTRY.md#resume).

When connected, operations must share the same application implementation and evidence across CLI and MCP.
Transport does not create a second query, selection or result implementation. No model loop, recipe host,
graph database or package topology is prescribed.

## Core result

A bounded result provides the exact source, revision, representation and location; a useful verified excerpt;
the observed nomination/grouping basis; and material gaps or freshness observations. Keep paths/titles readable
and avoid repeating complete source metadata on every hit. Batch related reads within one response budget when
that removes round trips. Exact checks can be suggested, but are never reported as completed without execution.

The common scope selects a collection or source set and may narrow by available path, type, revision or metadata.
Apply it before top-k and preserve it across operations within that view. A standalone citation read explicitly
selects its retained revision as described in the [architecture](../architecture/README.md#invariants).
Unknown and empty selections never widen. Type and location are source facts, not universal relevance weights:
documentation can be primary evidence
for a research task. Query intent and actual corpus observations must justify ranking and diversity choices.

Ranked retrieval is navigation. It does not prove identity, correctness, consensus, completeness or absence. Exact
operations own those claims over the inventory, predicate and representation they actually evaluate.

## Required user workflows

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
Return verified content and coordinates, with useful parent/adjacent context under the caller's output budget.
Merge overlapping requested ranges where this preserves meaning and avoids repeating text.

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

Before emission, resolve a nomination through the chosen view to its retained source/representation/range. The
reader verifies actual bytes and binding, rather than trusting echoed payload digests or caller booleans. Reuse
verified immutable data only within its valid identity/lifetime. Correct provenance does not establish relevance.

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

Use a small reproducible set of ordinary tasks across code and document collections:

- orient in an unfamiliar collection and read a known source without an anchor search;
- inspect an entity with duplicate names and distinguish definitions from mentions;
- find an implementation with relevant tests/documentation and compare supported axes;
- locate a document claim, read its enclosing section/table and follow a real reference;
- keep copies, conflicting evidence and unsupported relations distinct;
- distinguish a newer source observation from the pinned revision;
- report exact raw/decoded results and truthful incomplete cases;
- page, batch-read and expand without re-reading unrelated results;
- refresh unchanged data, edit one source, and read coherently during update/restart.

Measure correctness/coverage together with tool calls, returned context, time to useful evidence, bytes read,
update/no-op work and total memory/disk. Compare complete workflows with the existing path; do not claim an engine
or tiny snippet is cheaper from an isolated timing. These observations require no evaluation operating system.
