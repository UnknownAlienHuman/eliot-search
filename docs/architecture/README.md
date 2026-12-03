# ELIOT Search — architecture

ELIOT Search is a local search and navigation system for agents: what a web search engine is for the open web,
it is for the user's own repositories, documents and research collections. An agent uses it to learn what a
project or collection is, where a thing lives, how the parts work together and why they are the way they are,
without rereading the sources, and to find the relevant place even when it does not know the words the source
uses. Success is a correctly completed task at low total cost, including preparation, updates, navigation,
reading, model context and maintenance.

This page owns product requirements. [Agent workflows](../product/AGENT_ANALYSIS_FRAMEWORK.md) define observable
behavior; [implementation](../implementation/README.md) owns selected mechanisms and delivery order; the
[registry](../audit/ANALYSIS_REGISTRY.md#resume) records what is actually delivered. A requirement below is not a
claim that its handler exists. Historical Architecture 8.4 and task packets do not override these owners.

## Product

The product is a local, general-purpose source navigation system, comparable in purpose to Sourcegraph across
code and document collections. Many repositories, whole portfolios, paper libraries and mixed research
collections in one installation are the core workload. Useful navigation must work before every format, symbol
relation or semantic producer is available; each producer adds depth to the same path.

The useful result is a working model, not a pile of retrieved passages. An agent must be able to explain a relevant
behavior or claim, identify its responsible parts and constraints, and locate the evidence needed to check or
change it. A file tree alone supplies names, not this understanding.

| The agent asks | The product supplies |
|---|---|
| What is this project or collection? | Authored purpose and responsibilities, titles and abstracts, and a structural map of entry points and central parts |
| Where is it? | A catalogue of paths and names, outlines of sections and definitions, discovery by name, words or meaning |
| How does it work? | The right section or definition to read, with its container, neighbours and source-backed relations |
| Why is it this way? | Rationale in guides, ADRs and comments, and the version history of the place in question |
| What should I read that I did not know to ask for? | Semantic discovery, related sources and the reading routes that authored guides already contain |

Four kinds of information cooperate:

| Information | Where it comes from | How it helps the next step |
|---|---|---|
| Purpose, responsibilities, rationale and reading routes | Existing README, architecture/ADR, guide text, document introductions, abstracts and symbol documentation | Explain what a part is for and when/why to read a linked section, implementation or test |
| Structure and observed relations | Source-mapped headings, symbols, imports, links, citations and supported language indexes | Locate a part, its parent and relevant neighbors without rereading whole sources |
| History | The commits of a source repository: message, date and changed locations | Explain why and when a place changed; lead from a line to the decision behind it |
| Explanation or synthesis | The consuming agent, saved as a reusable source-linked note | Connect selected facts into an answer; keep inferences and unknowns distinct from source statements |

An orientation view combines available purpose excerpts and reading cues with a scoped structural view and exact
references. Ordinary authored documents already serve as guides; no custom memory file or generated wiki is
required. When guidance is absent, return the [structural map](#reusable-understanding) and likely entry sources
so the agent can investigate; do not invent intent from filenames. Conflicting or explicitly historical guidance
stays distinguishable.

An agent can **orient → inspect a relevant part → read → follow a relation**, search when it lacks an entry point,
or verify an exact claim. These are choices, not a mandatory pipeline. CLI and MCP share one application core.
The core supplies evidence and navigation. It runs local retrieval models but no generative model, and it does
not manage the agent's task.

| Operation | Required behavior |
|---|---|
| Inspect | Orient within a project/source using available purpose and reading cues, structure, locations, freshness observations and gaps; let the caller drill into the relevant part. |
| Search | Discover useful locations in the selected scope by name, words or meaning when a route is unknown. State whether results are passages, documents or symbols; narrow before ranking. |
| Read | Direct bounded reading of a known source revision and range or structural element, including a batch of references; no prior search match or window is required. |
| Follow | Traverse source-backed document links, citations, imports, definitions, references and version history when a concrete producer supplies them. Preserve ambiguity and unavailable relations. |
| Exact | Evaluate a stated predicate over a named inventory and representation, reporting actual coverage, matches, incomplete work and gaps. |

These are responsibilities, not prescribed tool names, DTOs or packages. Comparison and explanation consume
these operations and their evidence; Search does not own the agent's reasoning or task plan.
Count the unit the caller requests: a document request counts documents, while an occurrence or symbol request
keeps its own meaning. A result-count example does not define the product or its implementation order.

Known evidence takes the direct-read path. A known path is resolved in the selected catalogue, not searched as
body text. Only discovery needs the index and retrieval models; retained reads and available structural
navigation work from retained data alone. The published catalogue still supplies the chosen corpus view; a
standalone retained reference supplies its own exact read scope.

## Discovery

Discovery answers a question whose location is unknown. It must work when the agent has an identifier, a
fragment of a path, a topic, or only an idea in its own words or in a language other than the source's.

| Signal | What it finds | Requirement |
|---|---|---|
| Names | Files, directories, titles, headings and symbols | Names are searchable in their own right, with identifier-aware matching (path components, camelCase, snake_case), prefixes and tolerance for small spelling differences. Asking for a file name returns that file, not only texts that mention it |
| Words | Passages that use the query's terms | Lexical ranking with code-aware tokenization and stemming for the natural languages present |
| Meaning | Passages that express the idea in other words or another language | Local multilingual semantic vectors over the same retrieval units |
| Place | Results inside the chosen collection, path, type or time | Scope narrows candidates before ranking; an unknown or empty scope never widens |

One query combines the available signals into a single ranking, and a result says which signals matched it.
Semantic retrieval is a required part of discovery, not an add-on: where its producer has not yet covered the
selected sources, the response says that the ranking was lexical only. A document without a text layer or a
file in an unsupported format is still found by its name and metadata.

Retrieval models run on the user's machine and are identified like any other producer: model, revision and
output-affecting options. Vectors are reused by content and model identity; changing the model re-embeds
incrementally and never blocks lexical discovery. Queries and content never leave the machine.

Ranking is navigation, as the [result contract](#result-contract) states. Query intent and observations on the
[task comparison](../implementation/TEST_CUTOVER.md#agent-navigation-comparison) justify ranking choices; source
type and location are facts a caller can filter or prefer, not universal relevance weights.

## Context economy

Save context by making the next reading choice informative: purpose and responsibility cues, relevant headings
or signatures, source-linked relations, then the selected bodies. A located fragment leads to its enclosing named
part and ready-to-use read ranges when structure is available. Retrieval chunks need not match those boundaries.
Broader outlines, siblings and relation directions are selected as needed; do not inject a complete map or reread
parent bodies on every hit. A useful excerpt may save a round trip; metadata-only output is not an end in itself.

A hit should cost about what a line of grep output costs: a readable path, a line range, a short useful excerpt
and one reusable reference. Identities and digests are stated once per source or left to diagnostics.

Keep ordinary deterministic lookup and range conversion inside the operation. An agent chooses among meaningful
sources and interpretations; it should not calculate byte offsets or relay metadata between internal APIs.

Reuse extracted structure by input content and producer/profile. Resolve link targets against the selected view:
an unchanged link can change meaning after its target is moved or removed. Ordinary guides remain source
documents. No conversation-memory service, universal graph or whole-corpus summarization loop is needed.

Location lookup can use indexed metadata without reading every body. Actual quotations use retained-reader
verification. Share source metadata, combine overlapping reads and omit internal diagnostics from ordinary output.
Reading an emitted reference needs no old conversation or search window. Never parse or rank the entire collection
again for a small navigation request; missing structure still permits ordinary supported text reads/search.

The task determines the required evidence and result unit. Compact formatting, a transport page or an optional
summary must not silently change that task. Frame sizes, allocations, cancellation and deadlines are engineering
mechanisms: preserve unfinished work and gaps and page large deliveries.
Do not use an invented model-byte/token quota to decide which requested results exist.

## Reusable understanding

What an agent works out should outlive its session, and orientation should not depend on a project having good
documentation.

- **Notes.** A note written by an agent or the user is an ordinary source in a collection designated for notes:
  readable, searchable and linked to the evidence it cites. The system records which source revisions a note
  cites and marks the note stale when they change. Matching recorded inputs does not prove that a note covers
  every dependency or still explains the whole project. A note is derived assistance, never evidence for its
  own claims.
- **Structural map.** For each collection the system keeps a compact map built from facts it already holds:
  entry guides, directory and module responsibilities quoted from authored text where it exists, and the files,
  definitions and documents that others reference most. It is maintained incrementally with the corpus, scoped
  on request and never recomputed over a whole collection for one query.

The product stores facts and notes; the consuming agent writes the explanation.

## Source and representation model

A source's identity, revision, current locator and content identity are separate facts. A path is a locator;
identical bytes at two locations can share storage/preparation without becoming one source or independent support
for a claim. Reuse transformation work by exact input content and output-affecting settings, independently of
its bindings to sources and locations.

A collection is a named set of sources: a repository, a folder of papers, a notes directory. One installation
holds many collections, and every operation can address one, several or all of them.

Everything the user selects is a source and enters the catalogue, whatever its format. Depth then depends on the
producers connected for it:

| Source class | What preparation supplies |
|---|---|
| Code and plain text in any language | The text as it is; an outline of definitions from a syntax producer; precise relations from a language index |
| Markdown and other lightweight markup | Text, sections, links and their targets |
| PDF, HTML, office documents, notebooks, LaTeX | Extracted text with page, section or cell coordinates; title, authors, abstract and bibliography when the producer supplies them; losses and unreadable pages explicit |
| Version history | One source per commit: message, author date and changed locations |
| Scanned pages and images | Text from an OCR producer when one is connected; otherwise explicitly unsupported |
| Other binary data | A catalogue entry with name, size and type; the body is unsupported, the file is still found by name |

Retain originals and the prepared representations needed for evidence. For an identity transformation, reference
the original body with descriptors instead of requiring another full text copy. Extracted or normalized text has
its own representation, transform identity, coordinates and known losses; its offsets are not raw-source offsets.

Preserve useful hierarchy: collection → component/document → section/function/table → range. A component's authored
responsibility, its observed contents and its dependencies are related facts, not interchangeable evidence.
Prepared structure and observed links carry source coordinates and producer identity. Retrieval units and reading
context need not be identical: find a small useful passage, then read its parent, contract or selected caller.
Unsupported structure remains explicit; individual parsers/extractors extend this same path.

## Result contract

A citation identifies the retained source revision, representation and location that supplied its bytes. It can
be read while its bytes and required source/representation binding are retained, without rerunning its original
search. A content digest alone does not prove which source supplied those bytes. Missing or collected evidence is
unavailable; never substitute the latest revision or live path. A citation is not a promise of indefinite retention.
Paging across one result set can still require a short-lived same-session window, which may expire independently.

Ranking proposes useful reading, not exhaustive coverage, uniqueness, equivalence, consensus or absence. Exact
checks name their actual inventory, predicate and representation. An indexed prefilter may support an exhaustive
claim only if it cannot omit matches in that declared scope; lexical or semantic top-k cannot provide such a
guarantee. Unsupported inputs, extraction losses, missing revisions, observed staleness and unfinished work stay
visible. Observed published state is not proof that live filesystem content is current.

<a id="workload-and-cost"></a>
## Scale, concurrency and availability

**No fixed ceilings.** There is no built-in maximum for the number of collections, sources, revisions or
retrieval units, for the size of a file or of the corpus, for the number of results a caller can page through,
or for the number of concurrent readers. Capacity ends where the disk and the caller's time end. A large file is
acquired, hashed, prepared, indexed and read in segments; a large catalogue or result is paged and continued;
working memory and queued work stay independent of corpus size. Numbers in the code are buffer sizes, page sizes
and defaults that settings or the caller can change. Refusing, skipping or silently cutting user data because of
a size or a count is a defect, not a policy.

A caller's deadline or cancellation can stop work. The outcome then says what was completed and how to continue;
it is never reported as complete. Running out of disk is reported as such and leaves the published view intact.

**Many readers, one writer.** Any number of agents, sessions and tool calls read at the same time, including
parallel calls from one agent. A read never waits for another read or for indexing, and an update never makes
the published view unavailable: readers keep the coherent view they started with while one writer per root
prepares the next. Maintenance that must exclude readers is explicit, rare and reports itself.

**Always available.** Installing the product is enough to use it. It needs no separately started server, account
or network connection; anything it depends on, it starts and stops itself. A query works from a cold start.

**Fresh without ceremony.** The index follows its sources: an edited, added or removed file becomes visible to
search without a manual command, in time proportional to the change, not to the corpus. Refresh reuses unchanged
retained, prepared, embedded and indexed work, with bounded amortized merge/compaction. Discovery of changes may
still require an inventory scan; watcher/Git hints need reconciliation after missed changes. A full rebuild is an
explicit initial/recovery/schema operation, not the cost of a small edit or a no-op. Every answer can state its
freshness: when its view was published, known newer observations and, on request, whether the live file still
matches the retained revision. Do not replace coherent publication with unguarded in-place updates.

Interactive search and small reads avoid population scans unrelated to the requested operation. Reuse verified
immutable data within its valid lifetime; small output alone does not make repeated full-body reads cheap. An
exact check over a large inventory selects candidates through an index that cannot omit matches and verifies
them on retained bytes; a linear scan is the fallback, not the design. Necessary scans and integrity/recovery
work retain honest accounting. Interactive work takes priority over background work under resource pressure.

Evaluate ordinary user tasks on representative code and document collections. Measure answer correctness and
coverage together with calls, returned context, bytes read, latency, changed-source update/no-op work, memory and
total persistent/transient disk. Include cold/warm and concurrent-read/update cases. Keep a small reproducible
workload and its actual observations; no evaluation control plane or universal unmeasured promises.

Compare against competent file navigation: path/glob lookup, rg and targeted Markdown/code reads on the same
revision. Reading an entire corpus is not the baseline. Count tool schemas, repeated citations, failed calls and
all follow-up reads in the agent transcript. A workflow that costs more context/time without better correctness
or useful coverage needs simplification; a small final snippet alone is not success. The
[workflow comparison](../implementation/TEST_CUTOVER.md#agent-navigation-comparison) defines the first cases.

## Invariants

**One source of evidence.** Immutable source/prepared data and its coordinates establish citations. Retrieval
indexes are rebuildable derived state; control storage holds compact application metadata. Discovery checks index
routing against the pinned catalogue; a read checks the actual retained bytes and binding. A navigation reference
does not assert that its body was just read, remains available or proves a claim. Backend hints or echoed digests
do not substitute for integrity checks when returning text as evidence.

**One coherent view and scope.** Discovery and corpus operations use one published view and a non-widening source
selection. Reads/follows within that view stay in its scope. A standalone citation read binds its exact retained
revision as the explicit read scope, even after the original search window expires; it never resolves a source ID
to a newer revision. A batch of explicit citations retains each one's revision and does not imply one corpus view.
Retrieval and evidence refer to the same revision; incomplete writes never become a mixed visible index. Empty,
unknown and unsupported selections do not broaden. Candidate narrowing and ranking-statistics populations are distinct.

**No fixed ceilings.** Memory stays bounded through streaming, segmentation and paging, never by limiting what
the user may index or retrieve. See [scale](#workload-and-cost).

**Lifetime follows ownership.** Current/pending references, live readers and unresolved external writers preserve
required data. Cleanup belongs to the owner of that real storage effect, not the last result card disappearing.
Local-object collection is explicit maintenance that excludes readers and the writer for its duration. Windows
retain only the view/results they need; no universal lease, legal-hold, history or bearer-security platform.

**Committed state survives.** Restart preserves accepted sources and coherent publication; lost derived indexes
can rebuild. Recovery resolves real unfinished effects. Pure transforms and ordinary reads need no durable receipts.
Internal pre-release APIs/formats may change, but originals and sole retained copies must survive replacement.
Unsupported roots fail before writes; do not silently migrate or destroy them.

**Local single-user product.** [Local scope](LOCAL_SCOPE.md) keeps one OS account, one machine and plain storage.
Source input is no-execute: the product never runs a repository's code, hooks or build to index it. Content and
queries stay on the machine; there is no remote search, embedding or model service. Remote users,
authentication/grants and application encryption are outside the product. The selected local engine and
transport are implementation choices within that boundary.

**Complexity must serve a consumer.** Prefer direct calls and concrete state. Reuse maintained indexing, storage,
parsing, extraction, embedding, matching and transport after inspecting the relevant donor API/code. Build the
source/evidence/navigation integration; do not reimplement an indexing engine, compiler, document parser or
lifecycle operating system. A package, trait, worker or copy must own a real responsibility. Replace its
displaced route and callers rather than accumulating layers. No file/line quotas, provider catalogue or
speculative multi-backend framework.

**Hashes and status have a purpose.** Hash content for identity/integrity, not requests, plans or reviews for ceremony.
A handler is available only when its actual producer and dependencies exist. Code presence, status tables,
qualification receipts and passing structural checks do not establish behavior, relevance, recovery or scale.

## Product boundary

Search owns source acquisition, retained revisions, preparation (text, structure, extraction and vectors), the
catalogue, indexed discovery, structural navigation, relations and history, bounded reading, exact verification,
compact evidence, the staleness of notes and the freshness of its own index. Agent scheduling, task governance,
generative models and answers, online research planning/crawling, hosted services, legal-record management and
universal migration are outside it.

Semantic retrieval, document extraction, code structure, precise relations and history are product producers
delivered in the [planned order](../implementation/README.md#next-product-work). Each uses the common source path
and is measured on real tasks. Further formats, languages, OCR and rerankers extend that path when a workflow
needs them. Generated summaries are derived assistance, never replacement evidence.

The current implementation and the selected target are described in the
[selected implementation](../implementation/README.md#selected-implementation). A later change of mechanism must
preserve these contracts and reduce total product cost; it does not require a second permanent backend or
abstraction layer.
