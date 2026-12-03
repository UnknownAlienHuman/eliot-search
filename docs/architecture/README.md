# ELIOT Search — architecture

ELIOT Search helps an agent build and reuse a working understanding of a project or information collection:
what it is for, how its parts fit together, where a task belongs, and which evidence to read next. Code, texts,
research and documents use the same navigation path. The agent should not have to rediscover that structure or
reread whole sources for each question. Success is a correctly completed task at low total cost, including
preparation, updates, navigation, reading, model context and maintenance.

This page owns product requirements. [Agent workflows](../product/AGENT_ANALYSIS_FRAMEWORK.md) define observable
behavior; [implementation](../implementation/README.md) owns selected mechanisms and delivery order; the
[registry](../audit/ANALYSIS_REGISTRY.md#resume) records what is actually delivered. A requirement below is not a
claim that its handler exists. Historical Architecture 8.4 and task packets do not override these owners.

## Product

The product is a local, general-purpose source navigation system, comparable in purpose to Sourcegraph across
code and document collections. Large repositories, portfolios and mixed research collections are core workloads.
Useful navigation must work before every format, symbol relation or semantic feature is available.

The useful result is a working model, not a pile of retrieved passages. An agent must be able to explain a relevant
behavior or claim, identify its responsible parts and constraints, and locate the evidence needed to check or
change it. A file tree alone supplies names, not this understanding.

Three kinds of information cooperate:

| Information | Where it comes from | How it helps the next step |
|---|---|---|
| Purpose, responsibilities, rationale and reading routes | Existing README, architecture/ADR, guide text, document introductions and symbol documentation | Explain what a part is for and when/why to read a linked section, implementation or test |
| Structure and observed relations | Source-mapped headings, symbols, imports, links and supported language indexes | Locate a part, its parent and relevant neighbors without rereading whole sources |
| Explanation or synthesis | The consuming agent, optionally a reusable source-linked note | Connect selected facts into an answer; keep inferences and unknowns distinct from source statements |

An orientation view combines available purpose excerpts and reading cues with a scoped structural view and exact
references. Ordinary authored documents already serve as guides; no custom memory file or generated wiki is
required. When guidance is absent, return observed structure and likely entry sources so the agent can investigate;
do not invent intent from filenames. Conflicting or explicitly historical guidance stays distinguishable.

An agent can **orient → inspect a relevant part → read → follow a relation**, search when it lacks an entry point,
or verify an exact claim. These are choices, not a mandatory pipeline. CLI and MCP share one application core.
The core supplies evidence and navigation without running a model or managing the agent's task.

| Operation | Required behavior |
|---|---|
| Inspect | Orient within a project/source using available purpose and reading cues, structure, locations, freshness observations and gaps; let the caller drill into the relevant part. |
| Search | Discover useful locations in the selected scope when a route is unknown. State whether results are passages, documents or symbols; narrow before top-k. |
| Read | Direct bounded reading of a known source revision and range or structural element, including a small batch of references; no prior search match or window is required. |
| Follow | Traverse source-backed document links, imports, definitions or references when a concrete producer supplies them. Preserve ambiguity and unavailable relations. |
| Exact | Evaluate a stated predicate over a named inventory and representation, reporting actual coverage, matches, incomplete work and gaps. |

These are responsibilities, not prescribed tool names, DTOs or packages. Comparison and explanation consume
these operations and their evidence; Search does not own the agent's reasoning or task plan.
Count the unit the caller requests: a document request counts documents, while an occurrence or symbol request
keeps its own meaning. A result-count example does not define the product or its implementation order.

Known evidence takes the direct-read path. A known path is resolved in the selected catalogue, not searched as
body text. Only ranked discovery needs the retrieval engine; retained reads and available structural navigation
must work without model inference or a running search server. The published catalogue still supplies the chosen
corpus view; a standalone retained reference supplies its own exact read scope.

## Context economy

Save context by making the next reading choice informative: purpose and responsibility cues, relevant headings
or signatures, source-linked relations, then the selected bodies. A located fragment leads to its enclosing named
part and ready-to-use read ranges when structure is available. Retrieval chunks need not match those boundaries.
Broader outlines, siblings and relation directions are selected as needed; do not inject a complete map or reread
parent bodies on every hit. A useful excerpt may save a round trip; metadata-only output is not an end in itself.

Keep ordinary deterministic lookup and range conversion inside the operation. An agent chooses among meaningful
sources and interpretations; it should not calculate byte offsets or relay metadata between internal APIs.

Reuse extracted structure by input content and producer/profile. Resolve link targets against the selected view:
an unchanged link can change meaning after its target is moved or removed. Ordinary guides remain source documents;
optional generated notes identify their inputs and become stale when those inputs change. Matching recorded inputs
does not prove that a note covers every dependency or still explains the whole project. No conversation-memory
service, universal graph or whole-corpus summarization loop is needed.

Location lookup can use indexed metadata without reading every body. Actual quotations use retained-reader
verification. Share source metadata, combine overlapping reads and omit internal diagnostics from ordinary output.
Reading an emitted reference needs no old conversation or search window. Never parse or rank the entire collection
again for a small navigation request; missing structure still permits ordinary supported text reads/search.

The task determines the required evidence and result unit. Compact formatting, a transport page or an optional
summary must not silently change that task. Frame sizes, allocations, cancellation and deadlines are engineering
constraints: preserve unfinished work and gaps, page large deliveries and report unsupported capacity explicitly.
Do not use an invented model-byte/token quota to decide which requested results exist.

## Source and representation model

A source's identity, revision, current locator and content identity are separate facts. A path is a locator;
identical bytes at two locations can share storage/preparation without becoming one source or independent support
for a claim. Reuse transformation work by exact input content and output-affecting settings, independently of
its bindings to sources and locations.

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
claim only if it cannot omit matches in that declared scope; lexical top-k cannot provide such a guarantee.
Unsupported inputs, extraction losses, missing revisions, observed staleness and unfinished work stay visible.
Observed published state is not proof that live filesystem content is current.

## Workload and cost

Bound working memory, queued work, response bytes and deadlines independently of total corpus size. Page or stream
catalogues and large inputs instead of requiring a complete corpus in memory. Per-source limits or unsupported
data produce explicit coverage/refusal outcomes; never silently truncate a corpus or lower its promised scale.

Refresh reuses unchanged retained/prepared/indexed work. Expensive transformation and index writes should follow
changed content, with bounded amortized merge/compaction work. Discovery may still require an inventory scan;
watcher/Git hints need reconciliation after missed changes. A full rebuild is an explicit initial/recovery/schema
operation or a measured choice for a declared workload, not an assumed cost of every small edit or no-op.
Do not replace coherent publication with unguarded in-place updates to satisfy this goal.

Interactive search and small reads avoid population scans unrelated to the requested operation. Reuse verified
immutable data within its valid lifetime; small output alone does not make repeated full-body reads cheap.
Exact scans and necessary integrity/recovery work retain honest accounting. Ordinary updates/background work
must leave bounded, cancellable interactive access to a coherent view, with interactive work taking priority
under resource pressure. Explicit stopped-root maintenance reports its unavailability; concurrent GC is not
required. Concurrent readers should share immutable state instead of imposing a corpus-wide exclusive lock
for an agent's idle session.

Evaluate ordinary user tasks on representative code and document collections. Measure answer correctness and
coverage together with calls, returned context, bytes read, latency, changed-source update/no-op work, memory and
total persistent/transient disk. Include cold/warm and concurrent-read/update cases where claimed. Keep a small
reproducible workload and its actual observations; no evaluation control plane or universal unmeasured promises.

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

**Lifetime follows ownership.** Current/pending references, live readers and unresolved external writers preserve
required data. Cleanup belongs to the owner of that real storage effect, not the last result card disappearing.
Local-object collection remains explicit stopped-root maintenance under the current implementation. Windows
retain only the view/results they need; no universal lease, legal-hold, history or bearer-security platform.

**Committed state survives.** Restart preserves accepted sources and coherent publication; lost derived indexes
can rebuild. Recovery resolves real unfinished effects. Pure transforms and ordinary reads need no durable receipts.
Internal pre-release APIs/formats may change, but originals and sole retained copies must survive replacement.
Unsupported roots fail before writes; do not silently migrate or destroy them.

**Local single-user product.** [Local scope](LOCAL_SCOPE.md) keeps one OS account, one machine and plain storage.
Source input is no-execute. Remote users, authentication/grants and application encryption are outside the product.
The selected local engine and transport are implementation choices within that boundary.

**Complexity must serve a consumer.** Prefer direct calls and concrete state. Reuse maintained indexing, storage,
parsing, matching and transport after inspecting the relevant donor API/code. Build the source/evidence/navigation
integration; do not reimplement an indexing engine, compiler or lifecycle operating system. A package, trait, worker
or copy must own a real responsibility. Replace its displaced route and callers rather than accumulating layers.
No file/line quotas, provider catalogue or speculative multi-backend framework.

**Hashes and status have a purpose.** Hash content for identity/integrity, not requests, plans or reviews for ceremony.
A handler is available only when its actual producer and dependencies exist. Code presence, status tables,
qualification receipts and passing structural checks do not establish behavior, relevance, recovery or scale.

## Product boundary

Search owns source acquisition, retained revisions, preparation, indexed discovery, structural navigation,
bounded reading, exact verification and compact evidence. Agent scheduling, task governance, general memory,
online research planning/crawling, hosted services, legal-record management and universal migration are outside it.
Optional semantic/model assistance, code intelligence, formats and adapters extend the same source path only for
a concrete need with measured cost. Generated summaries are derived assistance, never replacement evidence.

The current Qdrant/owned-child implementation is described in the
[selected implementation](../implementation/README.md#selected-implementation). Changing that choice must preserve
these contracts and reduce total product cost; it does not require a second permanent backend or abstraction layer.
