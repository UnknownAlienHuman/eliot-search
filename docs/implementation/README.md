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

The engine is local Qdrant with native Code/BM25; redb owns control metadata and immutable objects own
source/prepared evidence. CLI/MCP reach existing query owners through an owned stdio child. These stay. The plan
below extends them; it replaces no engine, store or process model.

Every Qdrant capability the plan relies on was exercised on 2026-12-03 and 2026-12-04 against a throwaway Qdrant
1.20.0 server (the version this repository pins), over REST and through the repository's gRPC client
qdrant-client 1.20.0, and redb's multi-process mode against the vendored redb 4.5.0 on Windows.
The [donor register](../audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#qdrant-capabilities-used-by-the-plan) has
the requests and results.

| Area | Today | Extension | Item |
|---|---|---|---|
| Server | Operator starts Qdrant by hand; Search fails when it is not running | ELIOT starts the packaged Qdrant when its endpoint does not answer | [W2](#w2) |
| Concurrency | One exclusive root lock and redb `ExclusiveWriter`: every operation waits for every other | Readers share the root; one writer; redb `SingleWriter` lets reader processes open the database during a write | [W3](#w3) |
| Publication | A fresh collection and a full upload for every Index run (Stage 3A) | Per-source update in the current collection with validity intervals (Stage 3B); a fresh generation only for the first build, a schema change or recovery | [W3](#w3) |
| Size | 4096 sources, 8 MiB per file, 64 results, fixed timeouts | No ceilings: paged catalogue, segmented objects, paged results | [W3](#w3) |
| Discovery | BM25 over unit text only | A name/path text field, scope filters, document grouping, then passage vectors fused with BM25 | [W4](#w4), [W5](#w5) |
| Representations | UTF-8 identity text | Markdown structure, extracted documents, code outlines, relations, history | [W6](#w6)–[W11](#w11) |

## Next product work

Take the items in this order; the [registry](../audit/ANALYSIS_REGISTRY.md#resume) names the current one. Each
lands as connected changes with its real consumers (protocol, client, CLI, MCP, Skill and the package) and is done
when its stated behavior works through the real binaries, with tests for that behavior. An item is a user result,
not a crate, a DTO family or a placeholder handler. Read only the current item's section and the recipe it links.

| # | User result | Done when |
|---|---|---|
| [W1](#w1) | Read known evidence directly | A reference emitted by Search or Exact is read after the emitting process exited |
| [W2](#w2) | Search is always there | A fresh installation searches without anyone starting Qdrant |
| [W3](#w3) | Many agents at once, cheap updates, no size ceilings | Parallel searches during an Index run; a one-file edit replaces one source's points; no refusal by size or count |
| [W4](#w4) | Find by name and path, search inside a scope | A file asked for by name comes back first; scope filters before ranking; document results on request |
| [W5](#w5) | Find by meaning, in any language | A query without the source's words, or in another language, reaches the evidence |
| [W6](#w6) | Orient through guides and structure, follow links | Guide → section/link → evidence for a real question |
| [W7](#w7) | Research documents: PDF first | A question about a PDF collection is answered with page-cited evidence |
| [W8](#w8) | The index follows the files by itself | An edit becomes searchable without a command |
| [W9](#w9) | Code outline | The right definition among same-named ones, with its owner |
| [W10](#w10) | Definitions, references and callers | Precise relations from SCIP data, with coverage stated |
| [W11](#w11) | Why: version history | From a line to the commit message that explains it |
| [W12](#w12) | Understanding that survives the session | Notes marked stale when their sources change; orientation without guides |

W1 and W2 are independent of each other and small. W3 comes before the discovery and structure items because
they add payload fields and point kinds, which W3's per-source update then maintains without full rebuilds.
Update the packaged Skill only when its real tool/schema exists. Later depth, unordered: OCR, a reranker, more
formats and languages, unsaved-editor overlays.

<a id="w1"></a>
### W1 — Direct Read

Follow the [direct-read recipe](../../crates/search-query/README.md#next-slice-direct-retained-read): add Read to
the existing one-shot request/outcome, SDK and worker, emit the reusable reference from Search and DecodedUtf8
Exact, and ship `eliot_read` and `read --range` together with the emitter. Read needs neither Qdrant nor a
published view. Keep current Search/Exact/window meaning.

Done when a reference from an earlier process is read after that process exited; batches, per-target failures
and transport paging behave as the recipe's table says; schemas, examples and the Skill are updated.

<a id="w2"></a>
### W2 — Search is always there

- **Package.** The agent package carries `qdrant.exe` (Apache-2.0; release assets include
  `qdrant-x86_64-pc-windows-msvc.zip`) next to the ELIOT binaries, at a version the bridge accepts (1.20 or later).
- **Start on demand.** When a ranked operation finds that the configured endpoint does not answer `readyz`, it
  takes an exclusive `qdrant/start.lock` in the data root, checks again, and otherwise starts the packaged binary
  with a configuration it writes to `qdrant/config.yaml`: loopback listeners on ports chosen at first start,
  storage in the directory below, telemetry off. The ports, the storage directory and the server identity are
  saved in `qdrant/endpoint`. It waits for `readyz`, releases the lock and proceeds. Every ELIOT process for that
  root reads the same endpoint file, so they share one server. `qdrant/` is a new entry in the root layout.
- **Storage outside the data root.** On Windows, Qdrant's Gridstore index creation failed with OS error 3 under a
  76-character storage root and worked under a 49-character one
  ([root owner](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#operator-qdrant-storage)). The
  failing call is not diagnosed; the likely cause (an inference) is the length of the server's own paths inside
  storage. Storage therefore lives in a short
  per-user directory, `%LOCALAPPDATA%\eliot\q\<id>`, where `<id>` is the first 8 hex digits of the server
  identity; a data root keeps only the lock, the configuration and the endpoint file. A start failure is
  reported with Qdrant's own message; there is no fallback location.
- **Identity.** At first start ELIOT draws a random 128-bit server identity (an identifier, not a credential),
  saves it in `qdrant/endpoint` and creates an empty marker collection `eliot-server-<identity>` in the new
  server. A server that answers at the saved endpoint is used only if that collection exists. Otherwise the port
  now belongs to another program or another root's server: ELIOT starts its own server on newly chosen ports and
  rewrites the endpoint file.
- **Process.** Start it detached (new process group, no console) with null standard input, output and error, and
  let it inherit no ELIOT handle. A descendant that keeps the daemon's pipes holds the CLI until its deadline (the
  [descendant-pipe test](../../bins/eliot-search/src/app/pipe_deadline_tests.rs)); the MCP server's stdio pipes
  would hold its host the same way. So the process that starts Qdrant first clears the inherit flag of its own
  standard handles. A host that ends
  the client's whole process tree ends the server too; the next call starts it again.
- **Existing servers.** An explicit `--qdrant-url` that answers is used as it is, as today.
- **Stop.** The server keeps running for later calls. A `stop-backend` CLI command stops it; stopped-root
  maintenance stops it first.
- **No old machinery.** No supervisor leases, receipts, key generation or mode selector: a lock, a config file, a
  process start, a readiness check and the identity check.

Owners: [daemon bootstrap](../../bins/eliot-searchd/src/app/bootstrap.rs), the
[bridge's local connection](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#local-connection),
the [package source](../../integrations/eliot-search/README.md) and [Qdrant on Windows](../runtime/QDRANT_NATIVE_WINDOWS.md).

Done when an installed package on a machine with no running Qdrant answers its first Search, two clients started
together end up on one server, a data root with a 150-character path works, a foreign server listening on the
saved port is not used, the CLI that started the server exits as soon as its Search finishes, and `stop-backend`
stops it.

<a id="w3"></a>
### W3 — Many agents at once, cheap updates, no size ceilings

**1. Concurrent readers.**

- Root locks. Read operations (Search, Exact, windows, Read) take the root lock shared (`File::try_lock_shared`,
  stable since Rust 1.89). Index/publication takes it shared too and additionally takes an exclusive
  `writer.lock`. Stopped-root maintenance (collect-objects, archive import, initialization, incomplete-init
  discard) takes the root lock exclusive. The owner is [root](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md);
  `acquire_lock` in `plain_root.rs` is today's single exclusive lock.
- Root layout. Add `writer.lock`, `views/` and W2's `qdrant/` to the allowed root entries: today any other entry
  makes a root Unsupported (`classify_committed_root_layout` in `plain_root.rs`).
- redb. Every CONTROL handle opened while the root is shared uses
  `Builder::set_concurrency_mode(ConcurrencyMode::SingleWriter)`: the writer through `create`/`open`, readers
  through `open_read_only` or `open_read_only_with_backend`. Today `plain_control.rs` validates through the latter
  with redb's `FileBackend`, and the other readers call `ReadOnlyDatabase::open`, which always takes the default
  mode, so they move to a `Builder`. With the default `ExclusiveWriter`, which ELIOT uses today, a reader process cannot open the
  database while the writer has it open. In `SingleWriter` mode reader processes open it during writes, see each
  commit, and a read transaction keeps its snapshot across a commit. Initialization and stopped-root maintenance,
  which hold the root exclusively, keep `ExclusiveWriter`: the vendored `ReadOnlyDatabase::has_persistent_savepoints`
  (ELIOT's patch), used by the empty-control probe and the object-mark build, returns `Unsupported` in the
  multi-process modes. All of this was observed on Windows with the vendored redb 4.5.0, including reads through
  `open_read_only_with_backend`.
- MCP. One MCP process accepts parallel calls: replace the single admission permit that returns `MCP_ROOT_BUSY`
  (`one_shot` and window open in `bins/eliot-search-mcp/src/server.rs`) with concurrent query children or a
  concurrent session worker. `MCP_ROOT_BUSY` remains only for a second writer and for maintenance.

**2. Per-source publication (Stage 3B).** Follow the
[publication recipe](../../crates/search-index-qdrant/search-publication/FUNCTIONS.md#stage-3b-incremental-publication).

- Every point carries integer payload `valid_from` (the publication sequence that added it) and, once replaced,
  `valid_to` (the sequence that replaced it), both with integer payload indexes. The view filter for sequence `g`
  is `valid_from <= g` and (`valid_to` is empty or `valid_to > g`).
- One Index run decides changed, added and removed sources from content identity before reading or preparing any
  body. For each such source it closes the open points the new revision does not keep (set `valid_to = g+1` by
  filter on `source_id` with `valid_to` empty; the [planner](../../crates/search-index-qdrant/search-projection-planner/FUNCTIONS.md)
  may keep unambiguous unchanged units) and inserts the new points with `valid_from = g+1`, then commits
  publication `g+1` in CONTROL. Unchanged sources cost nothing. Point IDs are unique per source revision and unit
  and never reused. A crash before the CONTROL commit leaves view `g` intact; recovery completes or reverses the
  same fixed delta.
- Live views. A reader holds a shared lock on `views/<g>.lock` while it uses view `g`; windows hold it for their
  lifetime. The writer creates that file before it commits publication `g`. Reader and cleanup meet through a
  cleanup floor in CONTROL, so a reader that chose `g` just before a publication cannot lose its points:
  - the reader reads the current sequence `g`, opens `views/<g>.lock` without creating it, takes the shared lock,
    then reads the floor in a new read transaction; if the file is gone or `g` is below the floor it releases
    the lock and starts again with the current view;
  - after committing publication `c`, the writer first commits floor `c`, then tries an exclusive lock on every
    older view file, deletes the points whose `valid_to` is at or below the oldest view it could not lock (or
    `c` when it locked them all), and removes the view files it locked.

  A reader whose floor read came before the floor commit took its lock before the writer's lock attempts, so the
  writer sees it. Closed points count in BM25 statistics only until this cleanup.
- The fresh-generation path (Stage 3A) remains for the first build of a root, a schema/profile change and recovery.

**3. Remove the ceilings.**

| Ceiling today | Where | Replace with |
|---|---|---|
| 4096 sources; 16 MiB inventory capture | `MAX_SOURCES`, `MAX_CAPTURE_BYTES` in [publication.rs](../../crates/search-control-redb/src/publication.rs); `MAX_CURRENT_SOURCES`, `MAX_CURRENT_SOURCE_BYTES` in [current_source.rs](../../crates/search-control-redb/src/current_source.rs) | Ordered, paged catalogue iteration; no refusal by count or aggregate size |
| 1,000,000 points; 512 MiB staged; 8 retired generations | `MAX_POINTS`, `MAX_STAGED_BYTES`, `MAX_RETIRED` in the same publication.rs | Paged staging and upload; per-source publication makes full uploads rare |
| 8 MiB source object; 64 MiB prepared object | `MAX_SOURCE_OBJECT_BYTES` in [source-registry](../../crates/search-source/search-source-registry/src/lib.rs), `MAX_SOURCE_FILE_BYTES` in [safe-reader](../../crates/search-source/search-safe-reader/src/lib.rs), `MAX_PREPARED_OBJECT_BYTES` in [collect.rs](../../crates/search-source/search-revision-store/src/collect.rs), `MAX_SOURCE_RESULT_BYTES` in [app.rs](../../bins/eliot-search/src/app.rs) | Object format version 2: the body in fixed-size segments, each with its BLAKE3 hash, addressed by the hash of the segment list. Acquisition, hashing and preparation stream; reading a range verifies only the segments it touches. Version 1 objects stay readable |
| 64 results per request | `MAX_ITEMS` in [provider-protocol](../../crates/search-provider-protocol/src/lib.rs), `MAX_HITS` in the bridge | The caller's limit, delivered in pages with a continuation |
| 2 units per source | `MAX_HITS_PER_SOURCE` in the bridge's [query.rs](../../crates/search-index-qdrant/search-qdrant-bridge/src/backend/query.rs) | A request parameter with default 2; W4's document results return one entry per file |
| 120 s request and window lifetime | `MAX_REMAINING_MS`, `MAX_WINDOW_TTL_MS` in provider-protocol | A caller-chosen deadline with no fixed maximum; long work pages and continues |
| 64 KiB expansion and unit text | `MAX_EXPANSION_BYTES`, `MAX_UNIT_TEXT_BYTES` in provider-protocol | Read of any requested range, paged by the transport frame |
| 4096-byte query and Exact literal | `MAX_QUERY_BYTES` in provider-protocol and the bridge; `MAX_CLIENT_FRAME_BYTES` is derived from it and `MAX_SCOPE_PATH_BYTES` | Bounded only by the request frame |
| 8 MiB frame | `MAX_FRAME_BYTES` in [bounds.rs](../../crates/search-contracts/src/bounds.rs) | Stays as the transport page size: a full frame pages the response and never drops requested work |

Guards on the program's own input stay: CLI argument count and bytes, configuration and environment sizes, path
lengths, root layout entries and child diagnostic capture.

Done when two searches run in parallel during an Index run, a second MCP process searches while the first indexes,
a one-file edit prepares and replaces that one source, and a 100,000-file tree and a 1 GiB file are indexed,
searched and read. The two sizes are test inputs, not limits.

<a id="w4"></a>
### W4 — Names, paths and scope

- **Name field.** Each point gets a second text-indexed payload field (code tokenizer, BM25 scoring) holding the
  source's relative path, its file name and identifier parts of both (`framed_search.rs` also yields `framed`,
  `search`, `rs`). The [lexical owner](../../crates/search-lexical/FUNCTIONS.md) composes it. A query runs BM25 on
  the body field and on the name field as two prefetches fused by RRF; the `weights` of RRF favour the name field
  for path-like queries. W6 adds headings and W9 adds definition names to the same field.
- **Document results.** A file-by-name request, or a caller asking for documents, uses `query_groups` with
  `group_by = source_id`: one entry per file, its best unit as the excerpt.
- **Scope.** The Search request gains collections, path prefixes, classes and kinds. Points carry `collection`,
  `path_prefixes` (every ancestor directory relative to the collection root), `class` and `kind` as keyword
  payload with indexes; the request becomes a Qdrant filter applied before ranking. Unknown or empty scope never
  widens. Exact keeps its existing path/class scope and gains collections.
- **Class.** Classify a source by its path relative to the collection root, not by absolute-path ancestors (today
  a project inside a `vendor` directory is all vendored). The existing class weights stay the default and the
  request can override them or filter by class.

Done when "open `framed_search.rs`" returns that file first, a scoped query returns nothing outside its scope, and
a document request returns one entry per file.

<a id="w5"></a>
### W5 — Semantic discovery

- **Model.** `intfloat/multilingual-e5-small`: MIT, 384 dimensions, 94 languages, 512-token input. Its model and
  tokenizer files are shipped in the package and loaded from disk; nothing is downloaded at index or query time.
  Passages are embedded with the prefix `passage: `, queries with `query: `, as the model requires.
- **Runtime.** fastembed 7.8.0 with a user-defined model loaded from those files (it pins `ort` 2.0.0-rc.15),
  CPU execution. Disable `ort`'s build-time binary download and ship the ONNX Runtime library with the package.
- **Passages.** A retrieval unit is cut into passages of at most 512 model tokens at line boundaries. A point
  stores all its passage vectors in one named multivector `passages` with the `max_sim` comparator and int8 scalar
  quantization, so a unit matches by its best passage.
- **Incremental.** Points are published first without vectors and are searchable lexically at once. A background
  step embeds units and writes each point's vectors with `update_vectors`, which changes only that vector: through
  the bridge's gRPC client, Qdrant 1.20.0 accepted multivectors of one, two and three passages and kept the
  payload, including a `valid_to` written before the update. A point that cleanup deleted meanwhile is skipped.
  Never re-upsert whole points for this: an upsert rewrites the payload and would reopen a point a publication
  closed. (Over REST, a two-passage multivector is parsed as a sparse vector and refused; the bridge uses gRPC.)
  Vectors are also saved in an object keyed by Prepared digest and model identity, so a fresh generation or a
  re-published source reuses them. The response states how many selected points still lack vectors
  (`has_vector` filter).
- **Query.** Three prefetches (BM25 body, BM25 name, passage vectors) fused by RRF, with the scope filter on each.
  Each hit names the signals that matched it.

Done when a query without the source's words (S4) and a Russian query over English sources (S8) reach their
evidence in the first five results, and the lexical acceptance tasks still pass.

<a id="w6"></a>
### W6 — Structure and guided navigation

Follow the [Markdown producer](../../crates/search-prep/README.md#first-structural-producer) and the
[guide, outline and link recipe](../../crates/search-query/README.md#guide-outline-and-link-navigation).
Current Prepared v1 has only text and unit ranges: structure needs a versioned codec, explicit producer-profile
selection/regeneration, preserved old reads and the inspected parser dependency. Inspect composes path, outline
and cue lookup in one operation and connects a known fragment to its named container with ready-to-use Read
arguments. Purpose passages and descriptive link text come through ordinary verified reads, not an intent
extractor. A missing guide falls back to available structure and discovery. Headings join the name field of W4.
This route supports document links into code, not compiler-resolved callers.

Done when purpose and why-to-read cues lead to the right section and source for the explanation task (S6), and old
references still read after a new publication.

<a id="w7"></a>
### W7 — Research documents: PDF first

- **Extracted representation.** Retained original bytes → extracted UTF-8 text, a coordinate map (page → text
  range) and per-page gaps → an ordinary Prepared artifact of representation Extracted. The same reader, units,
  vectors and Qdrant points serve it; citations carry the page; Exact gains an Extracted mode. No query-time
  extraction.
- **Donor.** pdfium-render 0.9.6 (MIT OR Apache-2.0) over PDFium, with the PDFium library from
  pdfium-binaries (MIT packaging; PDFium is BSD-style licensed) shipped in the package and loaded at runtime.
  Text comes per page in PDFium's order with character positions where needed for coordinates.
- **Pages without a text layer** are reported per page as unsupported. OCR is later depth.
- **Metadata.** Title, authors, abstract and bibliography where the document supplies them go to the name field
  and to collection orientation. A bibliography entry is followed to a document in the collection only when an
  identifier matches (DOI, arXiv id, exact title); otherwise it stays unresolved.
- **Then** HTML (html2text), DOCX (docx-rs), notebooks (cells as coordinates) and LaTeX/BibTeX through the same route.

Done when a question about a PDF collection is answered with page-cited evidence and unreadable pages are listed.

<a id="w8"></a>
### W8 — Continuous freshness

Each connected MCP server runs the existing reconcile loop of `watch` as an owned child. W3's writer lock leaves
all but one idle; an idle one retries at its interval, so one writer follows the sources while any client is
connected, without blocking readers. On request, a result compares the retained revision with the live file
(size and modification time, content digest on demand) and says if it differs.

Done when an edit becomes searchable without a command and a stale result is marked.

<a id="w9"></a>
### W9 — Code outline

Start with the [Rust outline recipe](../../crates/search-prep/search-code-enricher/FUNCTIONS.md) and add the
narrow capture that gives a method its owning `impl` type. Then Python, TypeScript/JavaScript, Go, C/C++ and
Java: each is a grammar and its tags query under its own structural profile, through the same Prepared artifact,
Inspect and Read. Definition names join the name field of W4. Unsupported languages keep text navigation.

Done when the duplicate-name task (S10) reaches the right definition with its owner.

<a id="w10"></a>
### W10 — Precise code relations

Ingest SCIP index files that the user's own toolchain produces
([inspected producers](../audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#code-and-history-donors)). ELIOT never
runs a compiler, build script or language server on a source: that would break no-execute input handling. Bind
an index to retained revisions by path and content digest, and report documents that do not match. Follow
returns definitions, references and implementations one hop at a time, each with its use site, producer and
coverage. An empty result is not proof of no usage.

Done when S10's callers come from SCIP data with coverage stated.

<a id="w11"></a>
### W11 — History

Read a repository's object database with gix, without the `git` executable, hooks or configured commands. Each
commit is a source of class history: message, author date and changed paths, added incrementally. Follow leads
from a location to the commits that last changed it and from a commit to its changed locations. gix's line-level
blame is early: where it fails, return the commits that touched the file.

Done when "why was this changed" (S11) reaches the commit message that explains it.

<a id="w12"></a>
### W12 — Notes and the structural map

- **Notes.** A designated directory is a collection of ordinary Markdown sources. The links of W6 give each
  note's cited sources; a note is marked stale when a cited source's current revision differs from the cited
  one. Inspect and Search show the mark.
- **Structural map.** Per collection, from facts W6, W9 and W10 already store: entry guides, directory and
  module responsibilities quoted from authored text, and the files, definitions and documents with the most
  incoming links and references. Update it at Index time for changed sources only; Inspect returns it scoped.

Done when orientation works on a collection without guides and a returning session sees its note marked stale
after an edit.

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
the window's original view/results, not the latest index. W3 adds the publication sequence to PublishedView as
the validity boundary its queries filter by; the collection stays the same across per-source publications.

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
[root ownership](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md). After W3 this path serves the
first build of a root, schema/profile changes and recovery.

<a id="3b-measured-incremental-publication"></a>
### 3B. Per-source incremental publication — selected in W3

Per-source updates inside the current collection with validity intervals, as [W3](#w3) describes and the
[publication recipe](../../crates/search-index-qdrant/search-publication/FUNCTIONS.md#stage-3b-incremental-publication)
specifies. Old views keep their evidence through the validity filter; unguarded upserts and deletion under live
views stay forbidden.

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

Today the root-owned child serializes these operations. W3 changes the locks: readers hold the root lock shared
and their view lock for the length of one request or window, the writer additionally holds `writer.lock`, and only
stopped-root maintenance is exclusive. Continue/Expand retain their original view/order. No writer/view/window
mutex or mutable shared borrow spans I/O. Cleanup of closed points, retired collections and objects preserves
every live view and unresolved target obligation; last guard drop performs no deletion. Window cursor changes
follow complete terminal output.

## Slice completion

Real entrypoint, real consumer, concrete owner and removed displaced route; no silent fallback or fabricated
readiness. Run the narrow check/Clippy loop after code and the [source merge gate](WORKING_GUIDE.md#merge-gate) before landing.
Update one owning rule, affected links and registry next step. A documentation change does not complete an implementation stage.
