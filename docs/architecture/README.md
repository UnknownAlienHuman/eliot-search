# ELIOT Search — architecture

ELIOT Search gives agents and people a low-cost way to understand and work with large collections of code,
texts, research and documents. It supplies useful structure, targeted discovery, direct reading and exact
evidence without loading the whole corpus into model context. Success is the total cost of a correctly completed
user task: retrieval and reading, agent calls and context, preparation and updates, storage and maintenance.

This page owns product requirements. [Agent workflows](../product/AGENT_ANALYSIS_FRAMEWORK.md) define observable
behavior; [implementation](../implementation/README.md) owns selected mechanisms and delivery order; the
[registry](../audit/ANALYSIS_REGISTRY.md#resume) records what is actually delivered. A requirement below is not a
claim that its handler exists. Historical Architecture 8.4 and task packets do not override these owners.

## Product

The product is a local, general-purpose source navigation system, comparable in purpose to Sourcegraph across
code and document collections. Large repositories, portfolios and mixed research collections are core workloads.
Useful navigation must work before every format, symbol relation or semantic feature is available.

The basic interaction is **inspect a scope → search within it → read selected evidence → follow known links →
verify a precise claim**. An agent can enter at any step with a known source or location. CLI and agent interfaces
such as MCP must use one application core and share selection, retrieval, reading and evidence semantics.
The product works without a model, agent controller or ELIOT integration.

| Operation | Required behavior |
|---|---|
| Inspect | Bounded source inventory and available document/code structure, locations, freshness observations and gaps; no complete corpus read or generated architectural verdict. |
| Search | Find the requested number of distinct documents in the selected scope; return ranked locations and read references. Matching passages belong to their document, not extra document slots. Narrow before top-k. |
| Read | Direct bounded reading of a known source revision and range or structural element, including a small batch of references; no prior search match or window is required. |
| Follow | Traverse source-backed document links, imports, definitions or references when a concrete producer supplies them. Preserve ambiguity and unavailable relations. |
| Exact | Evaluate a stated predicate over a named inventory and representation, reporting actual coverage, matches, incomplete work and gaps. |

These are responsibilities, not prescribed tool names, DTOs or packages. Comparison and explanation consume
these operations and their evidence; Search does not own the agent's reasoning or task plan.
Count the unit the operation promises: documents for collection discovery, occurrences for Exact, symbols for
a supported symbol lookup. Grouping document results must not erase distinct occurrences or symbols in those tasks.

Known evidence takes the direct-read path. A known path is resolved in the selected catalogue, not searched as
body text. Only ranked discovery needs the retrieval engine; retained reads and available structural navigation
must work without model inference or a running search server. The published catalogue still supplies the chosen
corpus view; a standalone retained reference supplies its own exact read scope.

## Context economy

Keep navigation metadata outside model context until it is useful. Start with paths/titles and available headings
or signatures, then expose selected bodies and nearby dependencies. A broad map is optional, bounded and scoped;
never parse or rank the whole collection again just to answer a small navigation request. Prepare reusable
structure by changed source; preserve ordinary text access when a structural producer is absent.

The requested operation determines the work: finding ten documents means selecting ten distinct documents,
reading a range means returning that range, and an exhaustive check means examining its declared scope. A smaller
snippet, compact formatting or a transport page must not change the selected documents, their order or the task's
completion state. If ranked discovery returns fewer candidates, report that shortfall without inventing documents
or proving absence.
If execution is interrupted, report unfinished work; a response-size cutoff is not a successful smaller search.

Save context through useful representations: document/location cards for discovery, headings/signatures for
orientation, and requested text for reading. Search can resolve indexed locations from a pinned catalogue without
reading and hashing every source body. Such locations are navigation observations; Read verifies retained bytes
before returning quoted evidence. Do not label an indexed location as an exact textual match or verified quotation.
Share source metadata, merge overlapping reads and omit internal diagnostics from ordinary output. Read references
need no conversation memory or new result registry.

Frame sizes, allocations, cancellation and deadlines are engineering constraints. Page or stream large deliveries
without silently lowering the logical result count; unsupported capacity is an explicit failure, not a narrower
successful task. Do not add a default model-byte/token quota to decide which requested results exist. Optional
context summaries may select what to show, but cannot stand in for a requested complete list or exact read.

## Source and representation model

A source's identity, revision, current locator and content identity are separate facts. A path is a locator;
identical bytes at two locations can share storage/preparation without becoming one source or independent support
for a claim. Reuse transformation work by exact input content and output-affecting settings, independently of
its bindings to sources and locations.

Retain originals and the prepared representations needed for evidence. For an identity transformation, reference
the original body with descriptors instead of requiring another full text copy. Extracted or normalized text has
its own representation, transform identity, coordinates and known losses; its offsets are not raw-source offsets.

Preserve useful hierarchy: collection → source → section/function/table → range. Prepared structure and observed
links carry source coordinates and producer identity. Retrieval units and reading context need not be identical:
find a small useful passage, then read its requested parent or adjacent ranges. Unsupported structure remains
explicit; it never blocks ordinary supported text search. Individual parsers/extractors extend this same path.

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
