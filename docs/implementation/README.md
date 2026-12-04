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
source/prepared evidence. CLI/MCP reach existing query owners through an owned stdio child. These stay. One small
root-owned background worker reuses that runtime for reconcile and embedding work; it is not a new transport or
supervisor platform. The plan below extends the selected owners.

Earlier probes exercised individual Qdrant capabilities on 2026-12-03 and 2026-12-04 against a throwaway Qdrant
1.20.0 server (the version this repository pins), over REST and through the repository's gRPC client
qdrant-client 1.20.0, and redb's multi-process mode against the vendored redb 4.5.0 on Windows.
The [donor register](../audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#qdrant-capabilities-used-by-the-plan) has
the requests and results and labels later documentation/source-only checks separately. These checks establish API availability, not the combined publication, continuation,
ranking-quality or large-corpus behavior. The mechanisms below still require implementation through the real consumers.

| Area | Today | Extension | Item |
|---|---|---|---|
| Server | Operator starts Qdrant by hand; Search fails when it is not running | ELIOT starts its verified owned packaged server; an explicit external endpoint is connect-or-error | [W2](#w2) |
| Concurrency | One exclusive root lock and redb `ExclusiveWriter`: every operation waits for every other | Readers share the root; one writer; redb `SingleWriter` lets reader processes open the database during a write | [W3](#w3) |
| Publication | A fresh collection and a full upload for every Index run (Stage 3A) | Per-source update with validity intervals and delta validation; fresh generations for initial build, incompatible schema, recovery or internal sequence rollover | [W3](#w3) |
| Size | 4096 sources, 8 MiB per file, 64 results, fixed timeouts | No ceilings: paged catalogue, segmented objects, paged results | [W3](#w3) |
| Discovery | BM25 over unit text only | Scoped catalogue paths, bounded name units, distinct-source nominations, then name/body vectors fused with BM25 | [W4](#w4), [W5](#w5) |
| Representations | UTF-8 identity text | Markdown structure, extracted documents, code outlines, relations, history | [W6](#w6)–[W11](#w11) |

## Next product work

The [registry](../audit/ANALYSIS_REGISTRY.md#resume) names the next connected change. Follow the dependencies below;
the W numbers are stable work identifiers, not a requirement to finish every format before useful navigation.
Each lands with its real consumers (protocol, client, CLI, MCP, Skill and the package). Its stated behavior is the
completion criterion; compiler checks alone do not establish it. Write connected code first and run narrow
check/Clippy; the [behavior checklist](TEST_CUTOVER.md) is for the working product, not a preliminary test project.
An item is a user result,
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

### Dependencies and first useful result

| Change | Depends on | Connected result |
|---|---|---|
| W1, W2 | Existing baseline; independent of each other | Reusable Read and an automatically available backend |
| W3a → W3b → W3c | W3 boundaries below; each lands independently | Shared readers → streamed catalogue/objects → source-local publication |
| W4 and W3d | Catalogue/publication and query continuation | Names, collections and document discovery with further pages |
| W5, W6 | W4 and the shared retained/Prepared readers | Meaningful passage → named context → verified Read → related source |
| W12a | W6 links and W1 exact retained references | Version-bound notes and an initial map from already available facts |
| W7, W9 | Common Prepared/coordinate contract | PDF and code depth, independently; neither waits for all languages |
| W8 | W3; worker ownership is introduced with W5 | Automatic reconcile through CLI/MCP using one root owner |
| W10, W11, W12b | Retained bindings and available producers | Precise relations, history, then richer map/notes coverage |

The first complete agent task is catalogue → name/topic discovery → relevant excerpt → Inspect container → Read
→ Follow. Join W4/W5/W6 through that task; do not stop at DTOs or wait for every later producer. W12a does not wait
for SCIP or history. Update the packaged Skill only with its real tool/schema. Later depth, unordered: OCR,
reranking, query expansion, measured typo tolerance, language-aware lexical morphology, more formats/languages and
unsaved-editor overlays. These extend the same result path; E5 does not by itself establish typo correction, and
the selected Code index has stemming disabled. Add a concrete donor/profile and connected relevance evidence
before claiming those lexical capabilities, without changing identifier semantics globally.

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
- **Start on demand.** Without an explicit endpoint override, when a ranked operation finds that the saved owned
  endpoint does not answer `readyz`, it
  takes an exclusive `qdrant/start.lock` in the data root, checks again, and otherwise starts the packaged binary
  with a configuration it writes to `qdrant/config.yaml`: loopback listeners on ports chosen at first start,
  storage in the directory below, telemetry off, `cluster.enabled=false`. Every created physical collection
  explicitly pins and reads back `optimizer_config.prevent_unoptimized=false`, so startup recovery completes
  WAL replay before requests are served. The ports, the storage directory and the server identity are
  saved in `qdrant/endpoint`. It waits for `readyz`, releases the lock and proceeds. Every ELIOT process for that
  root reads the same endpoint file, so they share one server. W2 itself adds `qdrant/` to the root layout
  classifier before writing it; this cannot wait for W3.
- **Storage outside the data root.** On Windows, Qdrant's Gridstore index creation failed with OS error 3 under a
  76-character storage root and worked under a 49-character one
  ([root owner](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#operator-qdrant-storage)). The
  failing call is not diagnosed; the likely cause (an inference) is the length of the server's own paths inside
  storage. Storage therefore lives in a short
  per-user directory, `%LOCALAPPDATA%\eliot\q\<id>`, using a short random directory component. Create the directory
  without replacement and store its full server/root identity; a name collision selects another unused name,
  never another root's data. A data root keeps the lock, configuration and endpoint/process record. A start failure
  reports Qdrant's captured diagnostic; there is no silent fallback location.
  The two observed path lengths are not a proven maximum. Qualify the expanded per-user storage path, including
  long/custom profiles. An explicit short managed-storage directory may be selected before creation; it follows
  the same ownership/no-clobber checks and never silently relocates an existing store.
- **Identity.** At first start ELIOT draws a random 128-bit server identity (an identifier, not a credential),
  saves it in `qdrant/endpoint` and creates an empty marker collection `eliot-server-<identity>` in the new
  server. A server that answers at the saved endpoint is used only if that collection exists. Otherwise the port
  now belongs to another program or another root's server. Before choosing a new endpoint, establish that the
  previously owned process has exited and no process still owns this storage; a failed readiness probe alone is
  insufficient. An uncertain live owner is reported and retained, never overlapped or killed by port/PID alone.
  Record and verify the OS process identity (including its creation identity) and exact storage binding.
- **Process.** Start it detached (new process group, no console) with null standard input and owned local startup
  diagnostic files, and
  let it inherit no ELIOT handle. A descendant that keeps the daemon's pipes holds the CLI until its deadline (the
  [descendant-pipe test](../../bins/eliot-search/src/app/pipe_deadline_tests.rs)); the MCP server's stdio pipes
  would hold its host the same way. So the process that starts Qdrant first clears the inherit flag of its own
  standard handles. Diagnostic capture/rotation has a bounded storage budget independent of source data. A host that ends
  the client's whole process tree ends the server too; the next call starts it again.
- **Existing servers.** An explicit `--qdrant-url` is operator-owned: connect or report its failure; do not start,
  adopt or stop another server for that override.
- **Stop and recovery.** The server keeps running for later calls. `stop-backend` and stopped-root maintenance
  hold exclusive root ownership, drain request tasks/channels, stop the idle worker, then stop the current
  verified owned server and observe actual process death. Record that outcome in exact pending/retirement
  obligations before reopening admission. On next startup, full WAL recovery and exact readback can settle
  lost-response uncertainty; the [publisher](../../crates/search-index-qdrant/search-publication/FUNCTIONS.md#managed-server-dispatch-fence)
  owns the predicates and remaining source/view guards. Stop does not restart. An unavailable endpoint or an
  incarnation captured before a reconnect is not a sufficient fence. External endpoints are excluded.
- **No old machinery.** No supervisor leases, receipts, key generation or mode selector: a lock, a config file, a
  process start, a readiness check and the identity check.

Owners: [daemon bootstrap](../../bins/eliot-searchd/src/app/bootstrap.rs), the
[bridge's local connection](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#local-connection),
the [package source](../../integrations/eliot-search/README.md) and [Qdrant on Windows](../runtime/QDRANT_NATIVE_WINDOWS.md).

Done when an installed package on a machine with no running Qdrant answers its first Search, two clients started
together end up on one server, a data root with a 150-character path works, a foreign server listening on the
saved port is not used, long expanded storage paths fail diagnostically or work through the explicitly selected
owned location, the CLI that started the server exits as soon as its Search finishes, and `stop-backend`
stops it.

<a id="w3"></a>
### W3 — Many agents at once, cheap updates, no size ceilings

Land the connected cuts below independently. Keep today's complete-generation publisher until the W3c cut;
change each owner and its real consumers together. Algorithms live in the linked owner, not a second copy here.

| Cut | Connected change | Rule owner |
|---|---|---|
| W3a — readers | Shared root admission for reads and CONTROL work, exclusive `writer.lock` for every writer; explicit redb SingleWriter on every shared-root handle. Initialization/recovery/maintenance retain exclusive root/ExclusiveWriter. | [Root](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md), [CONTROL mode and actual callers](../../crates/search-control-redb/FUNCTIONS.md#w3a-shared-readers-and-serialized-writers-selected-target-not-yet-implemented) |
| W3b — data | Stream catalogue acquisition, immutable objects, preparation and full archive/GC dependency closure through bounded pages; preserve original data and old readable formats. | [Sources](../../crates/search-source/README.md), [objects](../../crates/search-source/search-revision-store/FUNCTIONS.md), [preparation](../../crates/search-prep/README.md) |
| W3c — publication | Replace the complete changed source projection using sealed exact IDs, versioned local rows and remote validity intervals; confirm effects before the short pointer CAS. Healthy edits validate only the guarded predecessor and changed closure. | [Publisher](../../crates/search-index-qdrant/search-publication/FUNCTIONS.md#stage-3b-incremental-publication), [CONTROL](../../crates/search-control-redb/FUNCTIONS.md) |
| W3d — queries | Page request input, exact scope and result discovery; preserve emitted order and truthful coverage, without a total-result/lifetime ceiling. | [Continuation](../../crates/search-query/search-continuation/FUNCTIONS.md), [wire cutover](../../crates/search-provider-protocol/FUNCTIONS.md#selected-wire-cutover) |

W3a adds `writer.lock` and `views/` to the root classifier; W2 owns `qdrant/`. Move the actual format probe,
`pin_published`, standalone Retain/Prepare and final CAS with the mode change. MCP's single admission permit
in `server.rs` must allow parallel read children; a second writer or maintenance may still be busy. If shared
Index open needs repair, release all shared handles before exclusive acquire/recheck/recovery. Do not upgrade
in place or make ordinary Read repair.

W3c keeps source identity, physical generation, publication sequence and point identity distinct. SourceCard is
an output view of the published source row. One tagged evidence table resolves both body and name points; no
card table, card counter or parallel name-evidence store. A status-only update sends no points. Metadata and
Prepared names keep their canonical owners; reusable computation never merges source provenance.

After all query-visible rows are versioned or immutable, the view holds its `(physical generation, g)`, captured
header and root/view guards, while CONTROL reads use [short transactions](../../crates/search-control-redb/FUNCTIONS.md#published-view-read-lifetime).
W3a alone keeps the current snapshot until that W3c conversion is complete. Long windows retain needed evidence,
not incidental database pages from unrelated writes. Do not remove publication intervals or the cleanup floor.

The complete-generation path remains for initial/schema/recovery/sequence rollover. An ambiguous dispatched
write cannot be undone by readback or by skipping its publication number. Use the publisher's fixed-operation
recovery and [owned-server fence](../../crates/search-index-qdrant/search-publication/FUNCTIONS.md#managed-server-dispatch-fence).
Acquisition failures preserve affected prior state; successful independent changes publish. Only authoritative
complete observation removes unseen members. No-op and unaffected sources produce no Qdrant writes.

**Ceiling removal across W3b/W3d.**

| Ceiling today | Where | Replace with |
|---|---|---|
| 4096 sources; 16 MiB inventory capture | `MAX_SOURCES`, `MAX_CAPTURE_BYTES` in [publication.rs](../../crates/search-control-redb/src/publication.rs); current-source bounds; scan-side `record_index_file`, `BTreeMap` and `Vec` in [native_root_command.rs](../../bins/eliot-searchd/src/native_root_command.rs) | Ordered, paged catalogue and scan staging; merge by key without collecting the corpus |
| 1,000,000 points; 512 MiB staged; 8 retired generations | `MAX_POINTS`, `MAX_STAGED_BYTES`, `MAX_RETIRED` in the same publication.rs | Paged staging and upload; per-source publication makes full uploads rare |
| 8 MiB source object; 64 MiB prepared object | `MAX_SOURCE_OBJECT_BYTES` in [source-registry](../../crates/search-source/search-source-registry/src/lib.rs), `MAX_SOURCE_FILE_BYTES` in [safe-reader](../../crates/search-source/search-safe-reader/src/lib.rs), `MAX_PREPARED_OBJECT_BYTES` in [collect.rs](../../crates/search-source/search-revision-store/src/collect.rs), `MAX_SOURCE_RESULT_BYTES` in [app.rs](../../bins/eliot-search/src/app.rs) | Object format version 2: the body in fixed-size segments, each with its BLAKE3 hash, addressed by the hash of the segment list. Acquisition, hashing and preparation stream; reading a range verifies only the segments it touches. Version 1 objects stay readable |
| 64 results per request | `MAX_ITEMS` in [provider-protocol](../../crates/search-provider-protocol/src/lib.rs), `MAX_HITS` in the bridge and the first-prefix window | Caller page size and the [continuation owner](../../crates/search-query/search-continuation/FUNCTIONS.md); page transport and further candidate discovery are separate |
| 2 units per source | `MAX_HITS_PER_SOURCE` in the bridge's [query.rs](../../crates/search-index-qdrant/search-qdrant-bridge/src/backend/query.rs) | Per-page diversity preference, default 2; deferred passage hits remain available on later pages. Document mode counts one entry per source |
| 120 s request and window lifetime | `MAX_REMAINING_MS`, `MAX_WINDOW_TTL_MS` in provider-protocol | A caller-chosen deadline with no fixed maximum; long work pages and continues |
| 64 KiB expansion and unit text | `MAX_EXPANSION_BYTES`, `MAX_UNIT_TEXT_BYTES` in provider-protocol | Read of any requested range, paged by the transport frame |
| 4096-byte query and Exact literal | `MAX_QUERY_BYTES` in provider-protocol/bridge; derived `MAX_CLIENT_FRAME_BYTES` | Paged request input plus paged pattern/prefix matcher state and bounded scope selectors; a frame is a chunk, not a maximum query or selection |
| 8 MiB frame | `MAX_FRAME_BYTES` in [bounds.rs](../../crates/search-contracts/src/bounds.rs) | Stays as the transport page size: a full frame pages the response and never drops requested work |

W3b also moves [prepared_source.rs](../../bins/eliot-searchd/src/prepared_source.rs), unit descriptors, outline/link
records, delta staging, object manifests and archive/GC closure to paged readers/writers. Source-local replacement
needs no whole-source matching array. Exact stages both the pattern and its KMP prefix table in temporary paged
state; streaming the literal transport must not leave a whole-literal Vec allocation in the matcher. Object v2 uses paged segment descriptors; range verification, marking and
archive traversal visit their full dependency closure. Merely deleting constants is not completion.

Transport/working pages, admission queues and parser/model batches bound simultaneous work, not admitted data.
An overlong model input is split with exact retained ranges; an oversized transport request is streamed/staged
before execution. CLI argument/environment/diagnostic guards remain engineering boundaries with file/stream input
for large user payloads. Unsupported syntax and actual resource/I/O failure remain explicit gaps; a numeric size
threshold is not a supported-source exclusion. A full-file parser's actual allocation cost must be stated rather
than hidden behind the segmented storage claim.

Done when two searches run in parallel during an Index run, a second MCP process searches while the first indexes,
a one-file edit prepares and replaces that one source, and a 100,000-file tree and a 1 GiB file are indexed,
searched and read. The two sizes are test inputs, not limits.

<a id="w4"></a>
### W4 — Names, paths and scope

- **Catalogue.** Register collection/namespace/source identity before body acquisition. Overlap in one namespace
  shares a source, with each membership's own relative path/class. Every source, including unavailable or binary
  input, has a published source row. SourceCard is its output projection, not a separate persisted entity.
- **Names.** Index bounded `name_unit` fields from catalogue or exact Prepared metadata/structure; preserve the
  original field owner and optional genuine body mapping. Do not copy Prepared names into CONTROL or fabricate a
  body quote. Body/name points share one ID allocator, evidence lookup and source-current-point root.
- **Scope.** The [scope compiler](../../crates/search-query/search-access/FUNCTIONS.md#bounded-scope-compilation)
  resolves validated `Empty`, proven `All` or paged exact selectors. It preserves collection/path/class correlation;
  scalar membership-set IDs and proven native prefixes keep common queries compact. Arbitrary logical scopes use
  exact source pages. Empty/unknown never widens. Path/component lookup uses published catalogue indexes.
- **Ranking.** [Lexical profiles](../../crates/search-lexical/FUNCTIONS.md) define text and generation-wide lane
  statistics. [Continuation](../../crates/search-query/search-continuation/FUNCTIONS.md) owns distinct-document
  nominations, fixed fusion, group-underfill checks and further discovery. Backend work size is not a result cap;
  later approximate batches preserve the emitted prefix without claiming one global ranking.

Done when asking for a file returns that source, unsupported/empty sources are found by name, a dominant large
file does not hide other first-page documents, and long metadata/overlapping scopes continue without caps or
cross-membership leakage. Selected body/name evidence remains usable after publication.

<a id="w5"></a>
### W5 — Semantic discovery

Use [passage preparation](../../crates/search-prep/README.md#w5-semantic-passage-preparation), the
[bridge slot contract](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#w5-named-vector-slots)
and the [query evidence path](../../crates/search-query/README.md). Those owners define the algorithm once.

- **Package/runtime.** Ship the pinned `intfloat/multilingual-e5-small` model/tokenizer (MIT, 384 dimensions,
  94 languages, 512-token input), fastembed 7.8.0's user-defined ONNX route and its `ort` 2.0.0-rc.15 runtime.
  CPU execution; disable build-time/runtime downloads and load packaged files. Reuse a loaded model in the root
  corpus worker and persistent MCP query worker; one-shot CLI cold loading remains real work.
- **Inputs/evidence.** Explicit prefixes, pooling, normalization and exact ranges; split the full body/name/query
  input without silent truncation. A unit's named MaxSim multivector stores its bounded passages. Keep full-precision
  passage vectors/ranges for source-backed excerpt selection. A name match remains metadata navigation. Reuse each
  query-window encoding across selectors/buckets and content-derived corpus work across distinct source bindings.
- **Incremental availability.** Publish lexical points first; the W8 worker fills vectors with `update_vectors`,
  never a whole-point upsert that would overwrite validity. A deleted point is skipped. Coalesce exact input/profile
  work, resume through existing preparation state and yield to interactive use.
- **Profiles.** Create and verify a compatible named slot before selecting it through publication; preserve old
  slots/model artifacts for their live views. Never query one model's slot with another model's vectors. The
  bridge owns initial HNSW/quantization settings and readback; supported MaxSim HNSW does not prove constant server
  work or ELIOT quality. Background fill may change coverage and fresh nomination order within the same profile.
- **Query.** Lexical body/name and semantic body/name are four real lanes. Reuse W4/continuation fusion and evidence
  resolution; do not create another ranking service. State lexical-only, partial hybrid or covered hybrid, with
  separate body/name coverage and unfinished input/scope progress. Missing vectors do not disable covered sources.

Done when a query without the source's words (S4) and a Russian query over English sources (S8) reach their
evidence in the first five results, and lexical tasks still pass. Evaluate cross-boundary questions and actual
ANN recall/cost after the connected product exists; byte coverage alone is not semantic equivalence.

<a id="w6"></a>
### W6 — Structure and guided navigation

Follow the [Markdown producer](../../crates/search-prep/README.md#first-structural-producer) and the
[guide, outline and link recipe](../../crates/search-query/README.md#guide-outline-and-link-navigation).
Current Prepared v1 has only text and unit ranges: structure needs a versioned codec, explicit producer-profile
selection/regeneration, preserved old reads and the inspected parser dependency. Inspect composes path, outline
and cue lookup in one operation and connects a known fragment to its named container with ready-to-use Read
arguments. Purpose passages and descriptive link text come through ordinary verified reads, not an intent
extractor. A missing guide falls back to available structure and discovery. Headings produce bounded name units with their exact structural locations in W4's projection.
This route supports document links into code, not compiler-resolved callers.

Done when purpose and why-to-read cues lead to the right section and source for the explanation task (S6), and old
references still read after a new publication. Add collection orientation from available catalogue facets,
entry guides and relations; its missing producers are visible. W12a adds notes and the initial map here, without
waiting for every language or history producer.

<a id="w7"></a>
### W7 — Research documents: PDF first

- **Extracted representation.** Retained original bytes → extracted UTF-8 text, a coordinate map (page → text
  range), explicit synthetic page separators outside evidence ranges and per-page gaps → an ordinary Prepared
  artifact of representation Extracted. The same reader, units,
  vectors and Qdrant points serve it; citations carry the page; Exact gains an Extracted mode. No query-time
  extraction.
- **Donor.** pdfium-render 0.9.6 (MIT OR Apache-2.0) over PDFium, with the PDFium library from
  pdfium-binaries (MIT packaging; PDFium is BSD-style licensed) shipped in the package and loaded at runtime.
  Text comes per page in PDFium's order with character positions where needed for coordinates.
- **Pages without a text layer** are reported per page as unsupported. OCR is later depth.
- **Metadata.** Persist title, author entries, abstract and bibliography in the same immutable Prepared artifact,
  with paged field descriptors/text ranges and optional genuine page/source mapping. Name search and orientation
  reference those fields; CONTROL does not copy them. Missing fields remain explicit. A bibliography entry is followed to a document in the collection only when an
  identifier resolves (normalized DOI/arXiv ID with version distinction). Exact title is a candidate lookup, not
  a unique identity: preserve ambiguous/unresolved matches. A citation does not assert support for a claim.
- **Scientific reading.** Page coordinates alone do not qualify column reading order, tables, equations or
  bibliography extraction. Record supported structure and extraction losses; preserve original page references
  and image-only gaps. Do not return interleaved columns as a verified reconstruction of the author's reasoning.
- **Then** HTML (html2text), DOCX (docx-rs), notebooks (cells as coordinates) and LaTeX/BibTeX through the same route.

Done when a question about a PDF collection is answered with page-cited evidence and unreadable pages are listed.

<a id="w8"></a>
### W8 — Continuous freshness

One background mode of the existing daemon reconciles saved selections and embeds corpus inputs. CLI/MCP start
it on demand; `watch` observes that same worker, replacing its independent bare-Index polling loop. Leaving the
foreground watcher stops its wait, not the shared worker.

The [root owner](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#w5w8-worker-lifetime-and-stopped-root-maintenance)
owns the start/owner locks, idle lifetime and incarnation-bound stop. A worker keeps owner.lock across idle,
but takes shared root and writer ownership only for real batches; maintenance can stop it without inverse lock
order. Detached startup inherits no CLI/MCP pipes. No active-client registry, new socket or scheduler service.

Reuse desired-state/pending-preparation records and periodic reconcile. Filesystem hints only mark dirty work;
retain hints arriving during a scan, coalesce duplicate input/profile work and publish successful independent
changes. Live verification is opt-in for selected sources: size/time are hints, a digest is an observed content
match. Status uses last reconcile, known lag and coverage; never scan/stat/hash the corpus for a small response.

Done when edits become searchable without a command, multiple clients cause one reconcile loop, embedding
resumes after exit, maintenance stops an idle worker, and observed staleness is visible.

<a id="w9"></a>
### W9 — Code outline

Start with the [Rust outline recipe](../../crates/search-prep/search-code-enricher/FUNCTIONS.md) and add the
narrow capture that gives a method its owning `impl` type. Then Python, TypeScript/JavaScript, Go, C/C++ and
Java: each is a grammar and its tags query under its own structural profile, through the same Prepared artifact,
Inspect and Read. The donor's u32 byte/point coordinates cannot represent an arbitrarily large syntax tree;
preflight that boundary and report an outline-only gap while retaining full text Search/Read. Never wrap offsets
or label a partial parse complete. Definition names produce bounded W4 name units with their exact structural locations. Unsupported languages keep text navigation.

Done when the duplicate-name task (S10) reaches the right definition with its owner.

<a id="w10"></a>
### W10 — Precise code relations

Ingest SCIP index files that the user's own toolchain produces
([inspected producers](../audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#code-and-history-donors)). ELIOT never
runs a compiler, build script or language server on a source: that would break no-execute input handling. Bind
an index to retained revisions using an indexer-produced manifest from the same snapshot containing project
root, index digest/configuration and each file's retained-byte digest, or matching embedded `Document.text`.
Path-only provenance is insufficient. SCIP has no source-hash field; hashing today's file cannot validate a stale index. An unbound
document remains unverified, not precise evidence. Convert declared UTF-8/UTF-16/UTF-32 line/character coordinates
through the retained text to byte ranges; unspecified/invalid encoding cannot supply an exact location. Follow
returns definitions, references and implementations one hop at a time, each with its use site, producer and
coverage. An empty result is not proof of no usage.

Done when S10's callers come from SCIP data with coverage stated.

<a id="w11"></a>
### W11 — History

Read a repository's object database with gix, without the `git` executable, hooks or configured commands. Each
commit is a source of class history: message, author date and changed paths, added incrementally. Follow leads
from a location to the commits that last changed it and from a commit to its changed locations. gix's line-level
blame is early: where it fails, return the commits that touched the file.

Commit messages contain only the rationale actually recorded there. Locally imported issue/PR discussions and
research metadata may enter as ordinary sources with origin URL, observed time, author and version. An external
collector can produce them; Search/Follow never fetch an unknown link at query time. Preserve authors' claims,
actual changes and agent inference separately.

Done when "why was this changed" (S11) reaches the commit message that explains it.

<a id="w12"></a>
### W12 — Notes and the structural map

- **W12a notes, after W6.** A designated directory is a collection of ordinary Markdown sources. A note's
  optional fenced `eliot-citations` block carries versioned JSON Lines: a format-version header, then records
  with the human-readable path, exact emitted retained Read reference and cited half-open byte range. Reuse the ReadRef decoder and parse
  records as a stream. Preparation derives citation rows keyed by the note's retained revision; CONTROL is not
  the sole copy of a binding absent from the source file. No new note RPC or sidecar service is required.
  Capture this binding when the note is written/imported; an ordinary mutable Markdown link is navigation, not
  proof of which revision the author used. Compare each cited revision with current state and show changed,
  deleted, unavailable or unchecked. A citation to the same namespace/SourceId, including an older revision, is
  self-history and contributes no independent support. Do not rebind an old note to today's target at reindex time. Retention remains
  the ordinary evidence policy; a note alone does not promise perpetual storage.
- **W12a initial map / W12b enrichment.** Inspect projects existing catalogue, Prepared and reverse-relation facts;
  do not store a second map document, summary or independently invalidated cache. Enrich when W9/W10/W11 exist.
  Per collection: entry guides, directory and
  module responsibilities quoted from authored text, and the files, definitions and documents with the most
  incoming links and references. Maintain reverse links and affected aggregates: A adding a link to unchanged B
  changes B's incoming count; a target move/removal changes resolution for unchanged origins. Update affected
  neighbours at Index time without a query-time whole-corpus map build; Inspect returns it scoped. Reverse
  resolution keys include collection/view, origin membership and normalized target path, including unresolved
  targets; moves/removals/recreation and fragment changes must re-resolve affected unchanged origins. Publish
  those indexes/counts with the same `(physical generation, g)` visibility as the source rows, so an old Inspect
  or Follow view never reads today's mutable aggregates.

Done when orientation works on a collection without guides and a returning session sees its note marked stale
after an edit.

<a id="minimal-cross-owner-values"></a>
## Cross-owner values

| Value | Meaning |
|---|---|
| PlainRootGuard | Current root-owner type retaining the root path and process-lock handle |
| ObjectRef | Format version, kind, content address and exact length; no crypto profile |
| SourceRecord | Source identity, non-reset row/registration guard, retained reference and selection facts |
| Collection membership | Stable collection/source identity with correlated relative path/class; immutable scope-set IDs compact shared collection/class predicates |
| Point evidence | One source-bound tagged Body or Name location; Name references canonical catalogue or Prepared fields and never fabricates body evidence |
| PreparedRef | Exact input ObjectRef, transform identity and artifact/outcome |
| Transform/vector profile | Exact reusable input and output-affecting producer/model settings, separate from source provenance |
| PhysicalTextIndexProfile | Actual Qdrant schema/resource settings and retrieval-text composition |
| QueryScoringProfile | Request-time BM25 settings; not a reason to rebuild |
| PublishedView | Captured physical collection/sequence/profile/header plus root/view guards; short CONTROL lookup transactions after the W3c conversion |
| EvidenceRef | Point/source/prepared binding, representation and range |
| Execution context | Original absolute deadline, cancellation and finite work; root APIs take these directly |
| RequestContext | Discovery execution plus pinned view/selection; Search adds scoring; standalone Read uses execution plus its exact refs without a view |

These are meanings, not an instruction to create a public type or crate for every row. Root/object/preparation/
publication use execution state only. Lower I/O cannot reset budgets. Exact needs no scoring. Continue/Expand use
the window's original view and already committed results, not the latest source publication. Further discovery
uses that view and selected query/model profiles; its later batches do not claim one frozen global ranking.
Physical collection, publication sequence and point birth are distinct. The collection stays the same across
source-local publications; emitted evidence binds its exact source/representation/range independently of rank.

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
first build, incompatible physical text-index schema/profile changes, recovery and sequence rollover.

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

PlainRootGuard covers operations and the captured published view through complete output flush.
Publication borrows short durable transactions from one ControlWriter/Database across Index/staging/upload.
No transaction spans object/backend I/O. Explicit close precedes final CAS and native read-only acceptance;
publication commits bounded metadata and completely validates
its matching snapshot before reporting visibility. No final transaction copies the corpus. Ordinary search
pins that committed logical view and verifies only returned evidence/objects; it does not run acceptance again.
After W3c, its read transactions cover bounded lookups rather than idle window lifetime.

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
