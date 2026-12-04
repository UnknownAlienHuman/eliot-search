# Implementation programs

Keep the [Vision](../architecture/README.md#vision) in context. This page selects connected changes; the
[registry](../audit/ANALYSIS_REGISTRY.md#resume) alone records progress. Each linked rule owns its algorithm.

## Read one task

Use the assigned W identifier; consult the registry's `NEXT:` only when no task was assigned. Read that program,
its `Read:` sections and the actual `Code:` path. `Needs:` names prerequisites, not documents to preload.
The labels below are plain navigation text, not a task schema, generated packet or new validation gate.

```sh
# Locate programs. W3 and W12 are groups; choose their named subprogram.
rg -n '^### W[0-9]' docs/implementation/README.md

# With awk (for example in Bash), read one program; replace W1 with W3c, W7, W12a, etc.
awk -v id=W1 '
  /^### W[0-9]/ { if (show) exit; show = ($2 == id) }
  show && /^## / { exit }
  show && !/^<a id=/ { print }
' docs/implementation/README.md
```

Open only a linked section, then find its named functions/callers with `rg -n` in the listed paths. Follow a further
link when it resolves a boundary the change actually touches. Future work's `Code:` links identify current
integration points; they do not assert that the planned handler exists. The [code map](CODE_MAP.md) is a fallback
for an unfamiliar path, and the [working guide](WORKING_GUIDE.md#merge-gate) owns the single check/publish loop.

## Connected path

The current retained Search/Exact/window and root/operator routes are located in the
[code map](CODE_MAP.md#existing-dispatch-to-replace). Their delivered scopes and remaining limits belong to the
[registry](../audit/ANALYSIS_REGISTRY.md#work-register); planned programs below do not inherit runtime qualification.

## Selected implementation

The engine is local Qdrant with native Code/BM25; redb owns control metadata and immutable objects own
source/prepared evidence. CLI/MCP reach existing query owners through an owned stdio child. These stay. One small
root-owned background worker reuses that runtime for reconcile and embedding work; it is not a new transport or
supervisor platform. The plan below extends the selected owners.

The [donor register](../audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#qdrant-capabilities-used-by-the-plan)
records inspected APIs and scoped runs. Read its relevant row only when an upstream assumption affects the change.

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
completion criterion; compiler checks alone do not establish it. Use the [working guide](WORKING_GUIDE.md#merge-gate)
for the code-first loop; the [behavior checklist](TEST_CUTOVER.md) follows the working product.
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

<a id="delivery-sequence"></a>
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

Needs: Existing retained Search/Exact; independent of W2.

Read: [direct-read contract](../../crates/search-query/README.md#next-slice-direct-retained-read).

Code: [frames](../../crates/search-provider-protocol/src/dto.rs), [SDK](../../crates/search-provider-client/src/lib.rs),
[daemon dispatch](../../bins/eliot-searchd/src/framed_search.rs), [excerpt producer](../../bins/eliot-searchd/src/verified_query.rs),
[decoded emitter](../../bins/eliot-searchd/src/decoded_exact.rs), [CLI adapter](../../bins/eliot-search/src/search_command.rs),
[MCP](../../bins/eliot-search-mcp/src/server.rs) and [public query wiring](CODE_MAP.md#public-query-wiring).

Change:

Add Read to the existing one-shot request/outcome, SDK and worker; emit the reusable reference from Search and
DecodedUtf8 Exact; ship `eliot_read` and `read --range` together with the emitter. Read needs neither Qdrant nor a
published view. Keep current Search/Exact/window meaning.

Done: a reference from an earlier process is read after that process exited; batches, per-target failures
and transport paging behave as the recipe's table says; schemas, examples and the Skill are updated.

<a id="w2"></a>
### W2 — Search is always there

Needs: Existing ranked-query bootstrap; independent of W1.

Read: [local connection](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#local-connection),
[root layout](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#layout-and-classification);
[Windows runtime](../runtime/QDRANT_NATIVE_WINDOWS.md) when changing process/storage handling.

Code: [bootstrap](../../bins/eliot-searchd/src/app/bootstrap.rs), [bridge connection](../../crates/search-index-qdrant/search-qdrant-bridge/src/lib.rs),
[root classifier](../../crates/search-runtime/search-runtime-owner/src/plain_root.rs),
[package builder](../../integrations/eliot-search/scripts/build-packages.ps1).

Change:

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

Done: an installed package on a machine with no running Qdrant answers its first Search, two clients started
together end up on one server, a data root with a 150-character path works, a foreign server listening on the
saved port is not used, long expanded storage paths fail diagnostically or work through the explicitly selected
owned location, the CLI that started the server exits as soon as its Search finishes, and `stop-backend`
stops it.

<a id="w3"></a>
### W3 — Shared readers, cheap updates and no ceilings

Choose the named program below. W3a, W3b and W3c land independently in that order; W3d connects to W4's query
work. Keep the complete-generation publisher until W3c. Limits below describe current code, not product policy.

<a id="w3a"></a>
### W3a — Concurrent readers and one writer

Needs: Existing root/CONTROL path; coordinate W2's `qdrant/` layout when it is present.

Read: [root locks](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#stable-lock-and-initialization),
[CONTROL modes and callers](../../crates/search-control-redb/FUNCTIONS.md#w3a-shared-readers-and-serialized-writers-selected-target-not-yet-implemented).

Code: [root classifier/lock](../../crates/search-runtime/search-runtime-owner/src/plain_root.rs),
[CONTROL open](../../crates/search-control-redb/src/plain_control.rs), [pin/CAS](../../crates/search-control-redb/src/publication.rs),
[Retain/Prepare/Index](../../bins/eliot-searchd/src/native_root_command.rs), [MCP admission](../../bins/eliot-search-mcp/src/server.rs).

Change: Share root admission for reads and CONTROL work; serialize all writers with `writer.lock` and explicit
redb SingleWriter handles. Move classification, `pin_published`, standalone Retain/Prepare and the reopened CAS
together. Add `writer.lock`/`views/` to the classifier; W2 owns `qdrant/`. Replace MCP's single read-admission permit.
Initialization/recovery/maintenance keep exclusive root/ExclusiveWriter. Release all shared handles before
exclusive acquire/recheck/repair; ordinary Read does not repair. Keep current query snapshots until W3c.

Done: Two searches proceed during Index, including through separate MCP processes; only another writer or
maintenance conflicts. Every shared-root CONTROL open uses the selected mode.

<a id="w3b"></a>
### W3b — Paged catalogue and retained data

Needs: W3a shared CONTROL; preserve readable old objects and original user data.

Read: [acquisition](../../crates/search-source/README.md), [object format](../../crates/search-source/search-revision-store/FUNCTIONS.md),
[Prepared readers](../../crates/search-prep/README.md#connected-baseline), [maintenance closure](../../crates/search-runtime/search-retention/FUNCTIONS.md).

Code: [scan/admission](../../bins/eliot-searchd/src/native_root_command.rs) (`record_index_file`, `index_sources`),
[acquisition](../../crates/search-source/search-safe-reader/src/lib.rs), [object store](../../crates/search-source/search-revision-store/src/lib.rs),
[capture](../../crates/search-control-redb/src/publication.rs), [prepare](../../bins/eliot-searchd/src/prepared_source.rs).

Change: Replace whole-source/corpus allocations with ordered pages and streamed acquisition/preparation. Move
object manifests, unit/structure descriptors, staging, range reads and archive/GC traversal together so every
segment remains reachable and verifiable. Content-derived reuse never merges source provenance.

| Ceiling today | Where | Replace with |
|---|---|---|
| 4096 sources; 16 MiB inventory capture | `MAX_SOURCES`, `MAX_CAPTURE_BYTES` in [publication.rs](../../crates/search-control-redb/src/publication.rs); current-source bounds; scan-side `record_index_file`, `BTreeMap` and `Vec` in [native_root_command.rs](../../bins/eliot-searchd/src/native_root_command.rs) | Ordered, paged catalogue and scan staging; merge by key without collecting the corpus |
| 1,000,000 points; 512 MiB staged; 8 retired generations | `MAX_POINTS`, `MAX_STAGED_BYTES`, `MAX_RETIRED` in the same publication.rs | Paged staging and upload; per-source publication makes full uploads rare |
| 8 MiB source object; 64 MiB prepared object | `MAX_SOURCE_OBJECT_BYTES` in [source-registry](../../crates/search-source/search-source-registry/src/lib.rs), `MAX_SOURCE_FILE_BYTES` in [safe-reader](../../crates/search-source/search-safe-reader/src/lib.rs), `MAX_PREPARED_OBJECT_BYTES` in [collect.rs](../../crates/search-source/search-revision-store/src/collect.rs), `MAX_SOURCE_RESULT_BYTES` in [app.rs](../../bins/eliot-search/src/app.rs) | Object format version 2: the body in fixed-size segments, each with its BLAKE3 hash, addressed by the hash of the segment list. Acquisition, hashing and preparation stream; reading a range verifies only the segments it touches. Version 1 objects stay readable |

Object v2 segment descriptors are themselves paged. Range reads verify touched segments; marking/export/import
traverse the full dependency closure. Source-local replacement needs no whole-source occurrence-matching array.
A full-file parser's actual memory use remains explicit; segmented storage alone does not make it streaming.

Done: A 100,000-file tree and a 1 GiB file can be indexed, searched and read with bounded working memory; these
are qualification inputs, not ceilings. Old retained references and archive/GC closure still work. Deleting
constants or wrapping a whole Vec in output pages is insufficient.

<a id="w3c"></a>
### W3c — Source-local publication and fixed-view reads

Needs: W3a and W3b; keep the complete-generation route for initial/schema/recovery/sequence rollover.

Read: [publisher](../../crates/search-index-qdrant/search-publication/FUNCTIONS.md#stage-3b-incremental-publication),
[short fixed-view reads](../../crates/search-control-redb/FUNCTIONS.md#published-view-read-lifetime),
[point identity](../../crates/search-index-qdrant/search-point-identity/FUNCTIONS.md).

Code: [publish caller](../../bins/eliot-searchd/src/published_corpus.rs),
[CONTROL staging/pin/CAS](../../crates/search-control-redb/src/publication.rs),
[bridge](../../crates/search-index-qdrant/search-qdrant-bridge/src/lib.rs),
[query](../../bins/eliot-searchd/src/verified_query.rs). The publisher recipe is policy; its removed Rust package is not restored.

Change: Replace each complete changed source projection using sealed exact close/insert IDs, local versions and
remote validity intervals. Confirm effects before the short pointer CAS. Validate a healthy delta against its
accepted guarded predecessor and complete changed closure; full scans belong to full builds/import/recovery.
Use one source row/card projection and one tagged Body/Name binding table. Keep source, generation, publication
and point identity distinct; status-only/no-op/unaffected sources send no points. Canonical names retain their
catalogue/Prepared owners. On acquisition failure, preserve affected prior state and publish successful independent
changes; only complete observation removes unseen members.

Convert the complete query-visible closure together: captured `(physical generation, g)` and bounded header,
root/view guards, short CONTROL lookup transactions. Do not drop the W3a snapshot early or remove intervals/floors.
Old windows retain actual dependencies. An ambiguous remote write keeps its fixed-operation recovery obligation;
readback or skipping a sequence cannot undo it. Follow the [owned-server fence](../../crates/search-index-qdrant/search-publication/FUNCTIONS.md#managed-server-dispatch-fence).

Done: A one-file edit replaces only its changed projection, old readers still resolve their evidence, and
interruption/recovery cannot expose a mixed publication. Idle windows keep no redb transaction after the complete cutover.

<a id="w3d"></a>
### W3d — Paged input and continuing discovery

Needs: W3c fixed views; integrate W4's scope/name lanes in the same query cut where their interfaces meet.

Read: [continuation](../../crates/search-query/search-continuation/FUNCTIONS.md),
[wire cutover](../../crates/search-provider-protocol/FUNCTIONS.md#selected-wire-cutover),
[Exact input](../../crates/search-query/search-exact/FUNCTIONS.md#input-semantics-are-part-of-the-request).

Code: [wire bounds](../../crates/search-provider-protocol/src/lib.rs), [client](../../crates/search-provider-client/src/lib.rs),
[framed input](../../bins/eliot-searchd/src/framed_search.rs), [window](../../bins/eliot-searchd/src/framed_search/window.rs),
[Qdrant query](../../crates/search-index-qdrant/search-qdrant-bridge/src/backend/query.rs),
[Exact literal](../../bins/eliot-searchd/src/exact_literal.rs).
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change: Page request/query/selection input, exact matching state and further discovery through real CLI/MCP
consumers. Reuse the continuation owner's private frontier/seen/spool, query encodings and bounded independent
RPC batches. Preserve lane/pair provenance, fairness, emitted order and honest coverage; transport paging alone
cannot discover beyond the first backend prefix.

| Ceiling today | Where | Replace with |
|---|---|---|
| 64 results per request | `MAX_ITEMS` in [provider-protocol](../../crates/search-provider-protocol/src/lib.rs), `MAX_HITS` in the bridge and the first-prefix window | Caller page size and the [continuation owner](../../crates/search-query/search-continuation/FUNCTIONS.md); page transport and further candidate discovery are separate |
| 2 units per source | `MAX_HITS_PER_SOURCE` in the bridge's [query.rs](../../crates/search-index-qdrant/search-qdrant-bridge/src/backend/query.rs) | Per-page diversity preference, default 2; deferred passage hits remain available on later pages. Document mode counts one entry per source |
| 120 s request and window lifetime | `MAX_REMAINING_MS`, `MAX_WINDOW_TTL_MS` in provider-protocol | A caller-chosen deadline with no fixed maximum; long work pages and continues |
| 64 KiB expansion and unit text | `MAX_EXPANSION_BYTES`, `MAX_UNIT_TEXT_BYTES` in provider-protocol | Read of any requested range, paged by the transport frame |
| 4096-byte query and Exact literal | `MAX_QUERY_BYTES` in provider-protocol/bridge; derived `MAX_CLIENT_FRAME_BYTES` | Paged request input plus paged pattern/prefix matcher state and bounded scope selectors; a frame is a chunk, not a maximum query or selection |
| 8 MiB frame | `MAX_FRAME_BYTES` in [bounds.rs](../../crates/search-contracts/src/bounds.rs) | Stays as the transport page size: a full frame pages the response and never drops requested work |

Exact stages both the literal and its KMP prefix table in paged temporary state. A model input is split with exact
retained ranges; a large request is streamed/staged before execution. Working pages, admission queues and parser/model
batches bound simultaneous work, not admitted data. CLI argument/environment/diagnostic guards remain engineering
boundaries with file/stream input for large user payloads. Unsupported syntax and real I/O/resource failure stay explicit.

Done: Long query/scope/result streams continue without silent truncation or fixed lifetime/result ceilings;
complete output commits progress, unknown selection never widens, and approximate exhaustion remains distinct from Exact coverage.

<a id="w4"></a>
### W4 — Names, paths and scope

Needs: W3c published catalogue; integrate W3d continuation in the same query cut where their interfaces meet.

Read: [catalogue](../../crates/search-source/README.md#catalogue-collections-and-source-outcomes),
[exact scope](../../crates/search-query/search-access/FUNCTIONS.md#bounded-scope-compilation) and
[name/body evidence](../../crates/search-query/search-candidate-validator/FUNCTIONS.md#shared-point-evidence-and-name-origins-w4w5).

Code: [source publication](../../crates/search-control-redb/src/publication.rs),
[Qdrant query](../../crates/search-index-qdrant/search-qdrant-bridge/src/backend/query.rs),
[query consumer](../../bins/eliot-searchd/src/verified_query.rs), [wire](../../crates/search-provider-protocol/src/dto.rs).
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change:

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

Done: asking for a file returns that source, unsupported/empty sources are found by name, a dominant large
file does not hide other first-page documents, and long metadata/overlapping scopes continue without caps or
cross-membership leakage. Selected body/name evidence remains usable after publication.

<a id="w5"></a>
### W5 — Semantic discovery

Needs: W4/W3d discovery and W1 retained reads. Introduce the shared worker here; W8 later adds automatic reconcile.

Read: [passage preparation](../../crates/search-prep/README.md#w5-semantic-passage-preparation),
[named vector slots](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#w5-named-vector-slots),
[winning passage](../../crates/search-query/search-candidate-validator/FUNCTIONS.md).

Code: [preparation caller](../../bins/eliot-searchd/src/prepared_source.rs), [stored ranges](../../crates/search-prep/search-unitizer/src/prepared.rs),
[bridge](../../crates/search-index-qdrant/search-qdrant-bridge/src/backend/query.rs),
[verified query](../../bins/eliot-searchd/src/verified_query.rs), [daemon](../../bins/eliot-searchd/src/app.rs).
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change:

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

Done: a query without the source's words (S4) and a Russian query over English sources (S8) reach their
evidence in the first five results, and lexical tasks still pass. Evaluate cross-boundary questions and actual
ANN recall/cost after the connected product exists; byte coverage alone is not semantic equivalence.

<a id="w6"></a>
### W6 — Structure and guided navigation

Needs: W1 retained reads, W4 published paths and the shared Prepared readers.

Read: [Markdown producer](../../crates/search-prep/README.md#first-structural-producer),
[Inspect/Follow](../../crates/search-query/README.md#guide-outline-and-link-navigation).

Code: [preparation caller](../../bins/eliot-searchd/src/prepared_source.rs), [current codec](../../crates/search-prep/search-unitizer/src/prepared.rs),
[published inventory](../../crates/search-control-redb/src/publication.rs), [query dispatch](../../bins/eliot-searchd/src/framed_search.rs).
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change:

Current Prepared v1 has only text and unit ranges: structure needs a versioned codec, explicit producer-profile
selection/regeneration, preserved old reads and the inspected parser dependency. Inspect composes path, outline
and cue lookup in one operation and connects a known fragment to its named container with ready-to-use Read
arguments. Purpose passages and descriptive link text come through ordinary verified reads, not an intent
extractor. A missing guide falls back to available structure and discovery. Headings produce bounded name units with their exact structural locations in W4's projection.
This route supports document links into code, not compiler-resolved callers.

Done: purpose and why-to-read cues lead to the right section and source for the explanation task (S6), and old
references still read after a new publication. Add collection orientation from available catalogue facets,
entry guides and relations; its missing producers are visible. W12a adds notes and the initial map here, without
waiting for every language or history producer.

<a id="w7"></a>
### W7 — Research documents: PDF first

Needs: W3b paged retained/Prepared data and W1 reads; common versioned coordinates. PDF and W9 code depth are independent.

Read: [PDF memory/coordinates](../../crates/search-prep/README.md#w7-pdf-extraction-memory-and-coordinates),
[representation and Exact](../../crates/search-query/search-exact/FUNCTIONS.md#retained-decodedutf8-identity-mode).

Code: [prepare](../../bins/eliot-searchd/src/prepared_source.rs), [Prepared codec](../../crates/search-prep/search-unitizer/src/prepared.rs),
[query](../../bins/eliot-searchd/src/verified_query.rs), [Exact](../../bins/eliot-searchd/src/decoded_exact.rs),
[wire](../../crates/search-provider-protocol/src/dto.rs), [package](../../integrations/eliot-search/scripts/build-packages.ps1).
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change:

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

Done: a question about a PDF collection is answered with page-cited evidence and unreadable pages are listed.

<a id="w8"></a>
### W8 — Continuous freshness

Needs: W3c source-local publication and the shared worker introduced with W5.

Read: [worker lifetime](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#w5w8-worker-lifetime-and-stopped-root-maintenance),
[source observations](../../crates/search-source/README.md#identity-and-current-state).

Code: [foreground watch](../../bins/eliot-search/src/app.rs), [Index/reconcile](../../bins/eliot-searchd/src/native_root_command.rs),
[daemon startup](../../bins/eliot-searchd/src/app.rs), [root locks](../../crates/search-runtime/search-runtime-owner/src/plain_root.rs).

Change:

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

Done: edits become searchable without a command, multiple clients cause one reconcile loop, embedding
resumes after exit, maintenance stops an idle worker, and observed staleness is visible.

<a id="w9"></a>
### W9 — Code outline

Needs: Versioned Prepared structure and W1/W6 readers; independent of W7.

Read: [Rust outline producer](../../crates/search-prep/search-code-enricher/FUNCTIONS.md),
[structure codec](../../crates/search-prep/README.md#first-structural-producer).

Code: [prepare](../../bins/eliot-searchd/src/prepared_source.rs), [current Prepared codec](../../crates/search-prep/search-unitizer/src/prepared.rs),
[query dispatch](../../bins/eliot-searchd/src/framed_search.rs). The outline policy directory has no live Rust crate.
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change:

Connect the Rust outline producer and add the narrow capture that gives a method its owning `impl` type. Then Python, TypeScript/JavaScript, Go, C/C++ and
Java: each is a grammar and its tags query under its own structural profile, through the same Prepared artifact,
Inspect and Read. The donor's u32 byte/point coordinates cannot represent an arbitrarily large syntax tree;
preflight that boundary and report an outline-only gap while retaining full text Search/Read. Never wrap offsets
or label a partial parse complete. Definition names produce bounded W4 name units with their exact structural locations. Unsupported languages keep text navigation.

Done: the duplicate-name task (S10) reaches the right definition with its owner.

<a id="w10"></a>
### W10 — Precise code relations

Needs: Exact retained source bindings and W1/W6 Read/Follow; available SCIP input from the user's toolchain.

Read: [SCIP import](../../crates/search-prep/search-code-enricher/FUNCTIONS.md#scip-relation-import),
[Follow](../../crates/search-query/README.md#guide-outline-and-link-navigation).

Code: [source admission](../../bins/eliot-searchd/src/native_root_command.rs), [prepare](../../bins/eliot-searchd/src/prepared_source.rs),
[Prepared codec](../../crates/search-prep/search-unitizer/src/prepared.rs), [query dispatch](../../bins/eliot-searchd/src/framed_search.rs).
There is no connected SCIP import or relation handler yet.
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change:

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

Done: S10's callers come from SCIP data with coverage stated.

<a id="w11"></a>
### W11 — History

Needs: Retained source/version bindings and W1/W6 Read/Follow; a local repository object database.

Read: [source identity](../../crates/search-source/README.md#identity-and-current-state),
[Follow scope](../../crates/search-query/README.md#guide-outline-and-link-navigation);
[gix evidence](../audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#code-and-history-donors) when selecting its API.

Code: [source admission](../../bins/eliot-searchd/src/native_root_command.rs), [prepare](../../bins/eliot-searchd/src/prepared_source.rs),
[published inventory](../../crates/search-control-redb/src/publication.rs), [query dispatch](../../bins/eliot-searchd/src/framed_search.rs).
History acquisition and Follow are planned integrations, not existing commands.
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change:

Read a repository's object database with gix, without the `git` executable, hooks or configured commands. Each
commit is a source of class history: message, author date and changed paths, added incrementally. Follow leads
from a location to the commits that last changed it and from a commit to its changed locations. gix's line-level
blame is early: where it fails, return the commits that touched the file.

Commit messages contain only the rationale actually recorded there. Locally imported issue/PR discussions and
research metadata may enter as ordinary sources with origin URL, observed time, author and version. An external
collector can produce them; Search/Follow never fetch an unknown link at query time. Preserve authors' claims,
actual changes and agent inference separately.

Done: "why was this changed" (S11) reaches the commit message that explains it.

<a id="w12"></a>
### W12 — Reusable notes and orientation

[W12a](#w12a) follows W6 and delivers the first useful notes/map. [W12b](#w12b) adds facts from later producers;
W12a does not wait for every language, document format or history route.

<a id="w12a"></a>
### W12a — Version-bound notes and the initial map

Needs: W1 exact retained references and W6 Inspect/Follow.

Read: [note bindings](../../crates/search-query/README.md#version-bound-notes),
[map/navigation](../../crates/search-query/README.md#guide-outline-and-link-navigation),
[reverse-link resolution](../../crates/search-query/README.md#reverse-link-resolution).

Code: [Prepared codec](../../crates/search-prep/search-unitizer/src/prepared.rs),
[prepare caller](../../bins/eliot-searchd/src/prepared_source.rs), [published facts](../../crates/search-control-redb/src/publication.rs),
[query dispatch](../../bins/eliot-searchd/src/framed_search.rs). Extend the W1/W6 handlers when delivered;
current root `Inspect` is a different operation, not an existing content-navigation handler.
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change: Keep notes as ordinary Markdown sources in a selected directory. The optional `eliot-citations` fenced
block carries versioned JSON Lines with the path, emitted Read reference and half-open range. Stream it through
the existing decoder; derive rebuildable citation rows at preparation. The note remains the original binding,
not a sidecar/CONTROL-only record or new note RPC. Mark changed/deleted/unavailable/unchecked references without
rebinding to today's head. Same-source citations across revisions are self-history, not independent support;
a note alone does not promise perpetual retention.

Inspect projects catalogue, Prepared structure and reverse relations: per-collection entry guides, authored
directory/module responsibility cues, and the most-linked/referenced files, definitions and documents.
Maintain affected incoming/outgoing counts and target resolution on Index, including unchanged neighbours when
targets move, disappear, reappear or change structure/fragments. Keys include
collection/view, origin membership and normalized target path, with unresolved destinations retained. Publish
rows/counts at `(physical generation, g)`; old Inspect/Follow cannot read today's mutable aggregates. No second
map document, summary cache or per-request whole-corpus map build. Authored responsibility cues remain quoted source facts.

Done: Orientation works without a guide, and a returning session sees a note's cited sources marked stale after
an edit while exact retained citations still identify their original revisions.

<a id="w12b"></a>
### W12b — Enrich the same map with delivered producers

Needs: W12a and the particular delivered W7/W9/W10/W11 producer being connected; not every producer at once.

Read: The selected producer's rule plus [map/navigation](../../crates/search-query/README.md#guide-outline-and-link-navigation).

Code: [prepare](../../bins/eliot-searchd/src/prepared_source.rs), [published facts](../../crates/search-control-redb/src/publication.rs),
[query dispatch](../../bins/eliot-searchd/src/framed_search.rs) and the actual delivered producer. Extend the W12a
handlers through these paths; no separate map engine.
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change: Feed available document citations, definitions, precise relations and history into the same facts and
incremental indexes. Keep provenance, coordinate meaning, producer coverage and conflicting guidance visible.
Reuse ordinary notes and retained reads for explanations.

Done: Inspect/Follow exposes the added producer's real facts and gaps without another catalogue or parallel note/map lifecycle.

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

The [code map](CODE_MAP.md#work-by-path) locates existing responsibilities and their rule/source files.
A program's `Code:` lists the immediate integration points; a policy directory does not imply a live crate.
Reuse the responsible function/module. Shared meanings above do not require corresponding owners, types or services.

## Existing baseline — reference only

Use these routes only when changing existing behavior. [Program dependencies](#dependencies-and-first-useful-result)
define new work; [recorded evidence](../audit/ANALYSIS_REGISTRY.md#evidence-status) defines qualification.

| Existing path | Current rule/source |
|---|---|
| <a id="1-foundation--invocation-settings-and-root"></a>Foundation: invocation/settings/root | [Actual dispatch](CODE_MAP.md#existing-dispatch-to-replace), [settings](../../crates/search-config/FUNCTIONS.md), [root](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md) |
| <a id="2-walking-skeleton--one-file-to-one-cli-result"></a>One retained file to Search | [Acquisition](../../crates/search-source/README.md), [Prepare](../../crates/search-prep/README.md), [verified query](../../crates/search-query/README.md) |
| <a id="3a-fresh-generation-convergence"></a>Complete-generation Index/watch | [Publisher](../../crates/search-index-qdrant/search-publication/FUNCTIONS.md); retained for initial/schema/recovery/rollover after W3c |
| <a id="3b-measured-incremental-publication"></a>Source-local publication | Selected [W3c](#w3c), not an earlier benchmark-dependent queue |
| <a id="4-exact-and-live-session"></a>Raw/DecodedUtf8 and windows | [Exact](../../crates/search-query/search-exact/FUNCTIONS.md), [window lifetime/output](../../crates/search-query/search-continuation/FUNCTIONS.md) |
| <a id="5-maintenance-and-selected-product-depth"></a>Stopped-root collection/archive | [Maintenance](../../crates/search-runtime/search-retention/FUNCTIONS.md) |
| <a id="6-user-required-agent-delivery--done-in-recorded-native-scopes"></a>Native client/MCP delivery | [MCP](../../bins/eliot-search-mcp/FUNCTIONS.md), [package](../../integrations/eliot-search/README.md), [scoped AD1 evidence](../audit/ANALYSIS_REGISTRY.md#agent-delivery) |

<a id="lifetime-and-lock-order"></a>
<a id="publication-and-retrieval"></a>
## Lifetime and lock order

Root/view guards protect the selected evidence through output; a writer separately owns mutations. After the
complete W3c conversion, CONTROL read transactions cover bounded lookup pages and close before external work.
The [root rule](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md) and
[fixed-view rule](../../crates/search-control-redb/FUNCTIONS.md#published-view-read-lifetime) own lock order and
cleanup dependencies. Last guard drop performs no deletion; complete terminal output commits window progress.

## Slice completion

A program's `Done:` describes product behavior; code/check status is recorded honestly until that behavior is
qualified. Use the [working guide](WORKING_GUIDE.md#merge-gate) once for code-first checks and publication.
Update the changed rule and affected navigation/status, not every document that mentions the subsystem.
