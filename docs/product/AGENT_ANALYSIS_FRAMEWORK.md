# Agent-oriented analysis behavior

[Architecture](../architecture/README.md) defines the goal: useful understanding of large code, text and research
collections at low total cost. This page describes required workflows, not implementation status. Current handlers
and missing operations are named by the [query owner](../../crates/search-query/README.md); executed behavior belongs
in the [registry](../audit/ANALYSIS_REGISTRY.md#resume).

When connected, operations must share the same application implementation and evidence across CLI and MCP.
Transport does not create a second query, selection or result implementation. No model loop, recipe host,
graph database or package topology is prescribed.

## Core result

The agent can explain what a project or collection is for, how the relevant parts work together, and where to
read or change something for its task. The system supplies a reusable route to that understanding: authored
purpose/responsibility cues, source structure, meaningful relations and direct evidence reads. Search is useful
when the next location is unknown; it is not the required starting point or the whole product.

For example, a behavior-change task should reach the owning contract/implementation, relevant caller and test,
with enough evidence to explain the effect of the change. A research task should reach the relevant question,
claim, method/result and limitations. These are task-dependent reading routes, not compulsory checklists or
an automatic analysis of every source. The agent decides when its evidence is sufficient.

Keep paths/titles and why-to-read cues readable. A result identifies its actual unit: passage, document, section,
symbol or relation. Respect a requested unit/count without making document counting a prerequisite to navigation.
Read returns verified text; Exact claims require actual execution. Batch related reads when that removes work.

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
| Unfamiliar project or collection | Inspect its available entry guidance and structure | Sourced purpose/roles, task-to-entry cues and locations for the next read |
| Exact retained reference and range | Read directly | Requested text and its citation; no ranking or window |
| Path or filename | Lookup in the selected saved catalogue, then read/inspect | Matching paths and refs; ambiguous names stay separate |
| Source, but not the relevant part | Inspect its available outline | Available headings/names, parent/ranges and read refs; signatures only when supplied; bodies on demand |
| Located fragment, but insufficient context | Inspect its enclosing structure | Named container and ready-to-use read ranges; preserve the original fragment and any boundary ambiguity |
| Exact spelling or a literal claim | Exact within a narrow scope; indexed acceleration must preserve that predicate | Matching ranges and the actual coverage; no semantic rewrite |
| Topic, unfamiliar terminology or an idea in the agent's own words | Scoped discovery by name, words and meaning over guides and source content | Relevant passages/locations with the signals that matched and context explaining why to inspect them |
| Known entity/link | Follow one selected relation kind/direction | Origin, target/candidates and producer/coverage; selected bodies on demand |
| A place whose reason is unclear | Follow its history and read the linked rationale | The commits that changed it with their messages; authored rationale kept apart from inference |

These are operation choices, not an extra router or prescribed tool-call chain. Inspect can resolve a selected
path, load its outline and read a selected authored cue within one operation/view. A caller with an exact location
skips inventory/search. Unsupported structure or relations stay explicit; ordinary text reading remains available.

### Orient an unfamiliar repository

Start from the selected scope and an existing guide when known. Otherwise expose available entry candidates
from saved paths/metadata and available structure. README, architecture/ADR, project guidance, introductions and
manifest descriptions are ordinary sources; no project-specific memory schema or hand-authored map is required.

Orientation must help choose a read, not merely list files. Show an available purpose passage, relevant authored
responsibilities, and link/section cues explaining when and why a route applies, each with its source location.
Inspecting a chosen part reveals its children, enclosing context and available relations. Keep initial orientation
scoped; loading every guide or summarizing the entire corpus first defeats the operation.

Authored purpose is evidence of stated intent, not proof that code implements it. If it is missing, expose actual
entrypoints, signatures, configuration and relations that let the agent infer a provisional role. The inference
belongs to the agent and cites its inputs; thin evidence leaves purpose unknown. Preserve conflicting guidance
and explicit current/historical markers. Filename, ranking and modification time alone do not establish authority.

For this repository a useful route can start from a guide's explanation of a query owner, follow its code link,
then read the implementation and relevant caller to explain a failure or proposed change. A list of matching files
cannot pass that task. Markdown links support this authored route; they do not establish code call relationships.

Report what is published, known newer source observations, unsupported/unfinished work and available handlers from
existing state. Do not add a full source scan merely for a status summary. A corpus delta names the two actual
observations/views compared; neither saved inventory nor absence of known lag proves live filesystem freshness.

Reuse source-derived outlines/link occurrences by content and producer/profile. Resolve destinations in the chosen
view, since an unchanged source link can have a changed target. Purpose/route notes stay ordinary readable sources;
optional generated notes name the revisions they used. A changed recorded input invalidates their freshness claim,
while unchanged inputs do not prove whole-project correctness. No new conversation-memory store is required.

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
definitions. A fragment exposes its containing section/definition when available, with its meaningful name and
copyable Read arguments. It does not require the agent to infer a function name from a snippet or calculate UTF-8
offsets. A range crossing sibling elements is not silently assigned to the first one. The
[query owner](../../crates/search-query/README.md#from-a-fragment-to-its-reading-context) defines this lookup.

Inspect siblings or a parent outline when comparing alternatives; read only the selected bodies. A correct file
with the wrong wrapper/function is still a wrong location. A mention, comment or string is not automatically a
definition; syntax is not compiler-resolved call truth.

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
consumer. One-hop results identify the use site and containing source/element, with a verified local excerpt when
needed to understand that use. Full caller/target bodies are separate read choices. Further traversal is explicit; do not
expand a transitive graph or run whole-corpus PageRank per request. A heuristic name match stays labelled even
when it is useful. Analyses such as impact/comparison collect these facts; the agent supplies the interpretation.

### Find without the source's words

When the agent has only an idea, a paraphrase or a question in another language, one scoped query combines name,
word and meaning signals and returns passages with the signals that matched. A weak or lexical-only result says
so; the agent can rephrase, narrow the scope or inspect the structural map. A file or symbol asked for by name
is returned as that entry, not as a list of texts that mention it. Ranked results stay navigation: confirm a
claim with Read or Exact.

### Ask why

Rationale has three sources: authored guidance (ADR, guide, comment), the version history of the place, and the
agent's own inference. From a location, follow to the commits that last changed it and read their messages; from
a commit, follow to its changed locations. Keep the three apart in the answer: a commit message states intent at
that time, not present behavior.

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

A transport page is part of the same requested result, not a new smaller task. Keep task completion, page delivery
and exhaustive coverage distinct. Return useful evidence or reading cues together when that avoids another call;
do not force all discoveries into metadata-only cards. Do not repeat a complete outline/source header on every
expansion. Keep tool descriptions small and non-overlapping. Count the result the host actually inserts into model
context, including text/structured duplication, not just the private frame.

One QueryWindow may retain final ordering and a pinned view for same-session paging/context. Restart/disconnect
may expire that window. A one-shot response must not advertise an unusable continuation token. A citation has
separate meaning: direct reading remains possible while its retained evidence is available, without preserving
the old search session or promising indefinite history.

## Retrieval and evidence boundary

The [selected implementation](../implementation/README.md#selected-implementation) currently uses Qdrant BM25; its selected target is an embedded index with name, word and meaning signals.
The product contracts do not require a particular engine. Selection, stable evidence and bounded operations stay
common; do not add parallel permanent backends or a provider framework merely to evaluate a replacement.
Base ranking-statistics population and request-only candidate narrowing remain distinct. Unsupported scoring
scope must be explicit; do not claim a filter also isolates IDF or scan the corpus per query to manufacture it.

Resolve a discovery nomination through the chosen view to its saved source/representation/unit range. A metadata
lookup supplies a location, not verified text or an exact match span. Any operation returning a quotation uses
actual-byte/binding verification; the direct Read path reuses that reader. A useful verified excerpt may accompany
a discovery. Reuse verified data within its valid lifetime. Provenance alone does not establish relevance; a
catalogue reference alone does not establish that the retained body remains available.

<a id="optional-depth"></a>
## Producers and depth

Purpose-aware orientation, discovery by name, words and meaning, code/document structure, document extraction,
direct reading, relation navigation and history are product outcomes delivered in the
[planned order](../implementation/README.md#next-product-work). Coverage is concrete: Markdown links do not
complete code dependency navigation, and a PDF page without a text layer is not searchable text. Select a
maintained syntax donor for a supported language's outlines/definitions and SCIP data for its precise references;
unsupported languages retain ordinary text navigation. Reuse donors instead of implementing a compiler, document
parser, embedding runtime or model orchestration system. Every producer comes with:

- a real workflow and caller;
- exact source/profile identity and mapped coordinates;
- bounded working memory and explicit unsupported cases;
- the common preparation/evidence/operation path;
- removal of displaced scaffolding or duplicate ownership.

Semantic retrieval is part of discovery; its model and settings are chosen by measured workflows at a recorded
preparation and query cost. A reranker, OCR and further formats are later depth for a real workflow. Generated
labels and summaries remain derived assistance. Search owns neither free-form research planning nor task authority.

## Evidence for delivery

Use the small [file-navigation comparison](../implementation/TEST_CUTOVER.md#agent-navigation-comparison) across
code and document tasks, including direct Markdown reads and questions without literal term overlap. It checks
correct evidence, ambiguity, unsupported relations, old revisions and all reads needed to finish the task.
The same checklist owns context/call/I/O measurements; do not copy a second task matrix here or claim that an
engine or tiny snippet is cheaper from an isolated timing.
