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

Native producers (PDFium, tree-sitter, ONNX) read untrusted files. Each runs under a durable attempt marker, so a
crash becomes a `PRODUCER_CRASHED` gap for that input instead of a retry loop; PDFium and later C/C++ document
parsers run in a short-lived child extraction process. The current product platform is Windows x64 (MSVC); see
[local scope](../architecture/LOCAL_SCOPE.md#current-local-deployment).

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
| [W10](#w10) | Definitions, references and callers | References and callers from ELIOT's own syntax producer and an optional imported code graph, with coverage stated |
| [W11](#w11) | Why: version history | From a line to the commit message that explains it |
| [W12](#w12) | Understanding that survives the session | Notes marked stale when their sources change; orientation without guides |

<a id="delivery-sequence"></a>
<a id="dependencies-and-first-useful-result"></a>
### Parallel delivery and shared contracts

All programs are worked on at the same time and land independently ([parallel programs](WORKING_GUIDE.md#parallel-programs)).
No program waits for another to finish; it meets the others through these contracts, which the owner recipes define now:

| Contract | Owner recipe | Used by |
|---|---|---|
| Read ref, Read target and `eliot_read`/`read` | [direct read](../../crates/search-query/README.md#next-slice-direct-retained-read) | W1 emits/reads; W4, W6, W9–W12 emit Read targets |
| One point projection and payload for kinds `body`, `name`, `relation`, used by both the complete-generation and the source-local publisher | [bridge](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md), [publisher](../../crates/search-index-qdrant/search-publication/FUNCTIONS.md) | W3c publishes source-locally; W4 adds `name`, W10 adds `relation`, W5 adds vector slots |
| Object format 2 (segmented retained objects) | [object store](../../crates/search-source/search-revision-store/FUNCTIONS.md) | W3b; W7 streams large PDFs through it |
| Prepared codec 2 (structure, extracted pages, outline, relation and citation records), stored in object format 1 or 2 | [preparation](../../crates/search-prep/README.md#prepared-codec-2) | W6, W7, W9, W10, W11, W12a each add record types |
| CONTROL format version and per-program tables | [CONTROL](../../crates/search-control-redb/FUNCTIONS.md#control-format-version-and-tables-by-program) | Every program that adds a table |
| Root locks: shared root, `writer.lock`, exclusive maintenance, `qdrant/start.lock`, worker locks | [root owner](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#lock-order-and-failure-codes) | W2, W3a, W8 |
| Continuation frames, request input pages, scope and mode fields | [protocol](../../crates/search-provider-protocol/FUNCTIONS.md), [continuation](../../crates/search-query/search-continuation/FUNCTIONS.md) | W3d creates continuation; W4/W5 add lanes, scope and documents mode |
| Inspect/Follow requests and results | [query](../../crates/search-query/README.md#guide-outline-and-link-navigation) | W6 links, W9 outline, W10 relations, W11 history, W12 notes/map |
| Attempt markers for native producers | [CONTROL](../../crates/search-control-redb/FUNCTIONS.md#producer-attempt-markers), [preparation](../../crates/search-prep/README.md#native-producer-isolation) | W5, W7, W9, W10 |

Real technical prerequisites stay explicit in each `Needs:`: W8 runs on W3a's shared root; W12a reads W6 link
records and W1 refs; W12b enriches from whichever producers exist. Whichever program lands first creates a
shared frame, table or point field exactly as its recipe defines it; the next adds to it.

The first complete agent task is catalogue → name/topic discovery → relevant excerpt → Inspect container → Read
→ Follow. Every program serves that task through the real binaries; none stops at DTOs. Update the packaged Skill only with its real tool/schema. Later depth, unordered: OCR,
reranking, query expansion, measured typo tolerance, language-aware lexical morphology, more formats/languages and
unsaved-editor overlays. These extend the same result path; E5 does not by itself establish typo correction, and
the selected Code index has stemming disabled. Add a concrete donor/profile and connected relevance evidence
before claiming those lexical capabilities, without changing identifier semantics globally.

<a id="w1"></a>
### W1 — Direct Read

Needs: Existing retained Search/Exact; independent of W2.

Read: [direct-read contract](../../crates/search-query/README.md#next-slice-direct-retained-read): its
[Rust shapes](../../crates/search-query/README.md#read-dto), [verification](../../crates/search-query/README.md#read-verification),
[lines](../../crates/search-query/README.md#read-lines), [batch and delivery page](../../crates/search-query/README.md#batch-and-failure-behavior)
and [touchpoints](../../crates/search-query/README.md#existing-execution-path).

Code: protocol [dto.rs](../../crates/search-provider-protocol/src/dto.rs), [frame.rs](../../crates/search-provider-protocol/src/frame.rs),
[error.rs](../../crates/search-provider-protocol/src/error.rs); SDK [child.rs](../../crates/search-provider-client/src/child.rs),
[lib.rs](../../crates/search-provider-client/src/lib.rs); daemon [entry.rs](../../bins/eliot-searchd/src/entry.rs) (declares the
new module), [framed_search.rs](../../bins/eliot-searchd/src/framed_search.rs) (`Request`, `accept`, `worker_result`) and
[exact_literal.rs](../../bins/eliot-searchd/src/exact_literal.rs) (new `retained_object_ref`); [ids.rs](../../crates/search-contracts/src/ids.rs)
(new `Blake3Digest32::from_hex`);
readers [`read_object`](../../crates/search-source/search-revision-store/src/lib.rs) and
[`inspect_prepared_utf8`](../../crates/search-prep/search-unitizer/src/prepared.rs); CLI [app.rs](../../bins/eliot-search/src/app.rs)
(`standalone_invocation`, `Parsed`, help) and [search_command.rs](../../bins/eliot-search/src/search_command.rs) (`render`);
[MCP server.rs](../../bins/eliot-search-mcp/src/server.rs); [Skill](../../integrations/eliot-search/skills/eliot-search/SKILL.md).
New daemon module: `bins/eliot-searchd/src/retained_read.rs`. The Search and Exact producers
([verified_query.rs](../../bins/eliot-searchd/src/verified_query.rs), [decoded_exact.rs](../../bins/eliot-searchd/src/decoded_exact.rs))
do not change: the adapters render `read_ref` from their existing `prepared` field.

Change:

Add `ClientFrame::Read`/`QueryOutcome::Read` to the one-shot wire, SDK and worker exactly as the recipe defines
them; render `read_ref` from each Search/DecodedUtf8 Exact `prepared` value in the CLI and MCP output; ship
`eliot_read` and `eliot-search read` with byte and line targets. Read needs neither Qdrant nor a published view;
until W3a it takes today's exclusive root admission. Keep current Search/Exact/window meaning.

Done: S12 passes by its [procedure](TEST_CUTOVER.md#s12-procedure): a `read_ref` printed by a Search in an earlier,
exited process is read by bytes and by lines with Qdrant stopped, through the CLI and through MCP `eliot_read`; the
[W1 cases](TEST_CUTOVER.md#w1-read-cases) give the recipe's statuses, codes, merged spans and `next` resume; the Skill
lists `eliot_read`.

<a id="w2"></a>
### W2 — Search is always there

Needs: Existing ranked-query bootstrap; independent of W1.

Read: [local connection](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#local-connection),
[root layout](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#layout-and-classification),
[package components](../../integrations/eliot-search/README.md#package-components) (`components.json` and the
`-QdrantBinary` builder parameter, which W2 adds: build-packages.ps1 does not have it yet);
[Windows runtime](../runtime/QDRANT_NATIVE_WINDOWS.md) when changing process/storage handling.

Code: [bootstrap](../../bins/eliot-searchd/src/app/bootstrap.rs) (`PublicationOptions::finish`, which today
requires `--qdrant-url`), [Search dispatch](../../bins/eliot-searchd/src/framed_search.rs) and
[window Open](../../bins/eliot-searchd/src/framed_search/window.rs) (`QUERY_ENDPOINT_REQUIRED`),
[publication connect](../../bins/eliot-searchd/src/published_corpus.rs),
[bridge connection](../../crates/search-index-qdrant/search-qdrant-bridge/src/backend.rs),
[CLI publication options](../../bins/eliot-search/src/app.rs), [MCP entry](../../bins/eliot-search-mcp/src/entry.rs)
(`MCP_QDRANT_URL_REQUIRED`), [root classifier](../../crates/search-runtime/search-runtime-owner/src/plain_root.rs),
[package builder](../../integrations/eliot-search/scripts/build-packages.ps1). New daemon modules:
`bins/eliot-searchd/src/managed_qdrant.rs` and `bins/eliot-searchd/src/win32.rs`, the only `unsafe` in the binaries
([Win32 boundary](../runtime/QDRANT_NATIVE_WINDOWS.md#win32-boundary)). New bridge method:
[`ensure_server_marker`](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#local-connection). New
command: [`stop-backend`](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#stop-backend-w2). New setting:
`[qdrant] storage_parent` ([config](../../crates/search-config/FUNCTIONS.md#planned-fields-added-with-their-consumer)).

Every operation that needs Qdrant starts the managed server the same way: Search, session windows, Index, watch,
publish-prepared, archive-import and MCP. The `--qdrant-url` requirement becomes the explicit external-endpoint
override. The [local connection](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#local-connection)
and [root layout](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#layout-and-classification) recipes
define the endpoint/config files, lock order, process identity and the path for roots indexed on an operator server.

Change:

- **Package.** The agent package carries `qdrant.exe` (Apache-2.0; release assets include
  `qdrant-x86_64-pc-windows-msvc.zip`) next to the ELIOT binaries, at a version the bridge accepts (1.20 or later).
- **Start on demand.** Without an explicit endpoint override, when a ranked operation finds that the saved owned
  endpoint does not answer `readyz`, it
  takes an exclusive `qdrant/start.lock` in the data root (after root.lock, and after writer.lock when the operation
  holds one, in the [lock order](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#lock-order-and-failure-codes)), checks again,
  and otherwise the `eliot-searchd` daemon starts the packaged binary with a configuration it writes to
  `qdrant/config.yaml` ([files](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#managed-qdrant-files),
  [start algorithm](../runtime/QDRANT_NATIVE_WINDOWS.md#managed-start-algorithm)): loopback listeners on ports chosen at each start,
  storage in the directory below, telemetry off, `cluster.enabled=false`. Every collection ELIOT creates, the
  `eliot-server-<id>` marker included, explicitly pins and reads back `optimizer_config.prevent_unoptimized=false`, so startup recovery completes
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
  returns `BACKEND_START_FAILED` and leaves Qdrant's own diagnostic in `qdrant/server.log`; there is no silent
  fallback location.
  The two observed path lengths are not a proven maximum. Qualify the expanded per-user storage path, including
  long/custom profiles. An explicit short parent can be selected before creation with the `[qdrant] storage_parent`
  setting; it follows the same ownership/no-clobber checks and never relocates an existing store
  (`BACKEND_STORAGE_MISMATCH`).
- **Identity.** At first start ELIOT draws a random 128-bit server identity (an identifier, not a credential),
  saves it in `qdrant/endpoint` and creates an empty marker collection `eliot-server-<identity>` in the new
  server. A server that answers at the saved endpoint is used only if it passes the
  [identity proof](../runtime/QDRANT_NATIVE_WINDOWS.md#process-identity-and-ownership-proof). Otherwise the port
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
  stop the worker by the [one stop sequence](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#maintenance-stop-sequence)
  (a no-op before W8), hold exclusive root ownership, drain request tasks/channels, then stop the current
  verified owned server and observe actual process death. Record that outcome in exact pending/retirement
  obligations before reopening admission. On next startup, full WAL recovery and exact readback can settle
  lost-response uncertainty; the [publisher](../../crates/search-index-qdrant/search-publication/FUNCTIONS.md#managed-server-dispatch-fence)
  owns the predicates and remaining source/view guards. Stop does not restart. An unavailable endpoint or an
  incarnation captured before a reconnect is not a sufficient fence. External endpoints are excluded.
- **No old machinery.** No supervisor leases, receipts, key generation or mode selector: a lock, a config file, a
  process start, a readiness check and the identity check.

Done: an installed package on a machine with no running Qdrant indexes and answers its first Search, two clients
end up on one server (one after another before W3a, where a concurrent second client gets `ROOT_BUSY`; at the same
time after W3a), an ELIOT-started server whose daemon died before the pid was recorded or the marker collection
existed is adopted (I1-snapshot + I2) rather than duplicated, a data root with a 150-character path works, a
foreign server listening on the saved port is not used, long expanded storage paths fail diagnostically or work
through `storage_parent`, the CLI that started the server exits as soon as its Search finishes, and `stop-backend`
stops it. The probes P1-P5 ([Windows evidence](../runtime/QDRANT_NATIVE_WINDOWS.md#windows-evidence-required-for-qdrant-120))
are recorded before merge. Every step of the [W2 runbook](TEST_CUTOVER.md#w2-server-start) gives its expected output.

<a id="w3"></a>
### W3 — Shared readers, cheap updates and no ceilings

Choose the named program below. W3a, W3b, W3c and W3d are separate programs worked on in parallel; each lands
on its own. The complete-generation publisher stays for initial build, schema change, recovery and sequence
rollover and shares the point projection with W3c. Limits below are defects in current code, not product policy.

<a id="w3a"></a>
### W3a — Concurrent readers and one writer

Needs: Existing root/CONTROL path; coordinate W2's `qdrant/` layout when it is present.

Read: [root admissions, API and callers](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#w3a-admission),
[lock order](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#lock-order-and-failure-codes),
[CONTROL modes and callers](../../crates/search-control-redb/FUNCTIONS.md#w3a-shared-readers-and-serialized-writers-selected-target-not-yet-implemented),
[MCP after W3a](../../bins/eliot-search-mcp/FUNCTIONS.md#persistent-query-child).

Code: [root classifier/lock](../../crates/search-runtime/search-runtime-owner/src/plain_root.rs),
[CONTROL open](../../crates/search-control-redb/src/plain_control.rs), [pin/CAS](../../crates/search-control-redb/src/publication.rs),
[Retain/Index](../../bins/eliot-searchd/src/native_root_command.rs), [Prepare](../../bins/eliot-searchd/src/prepared_source.rs),
[publish-prepared](../../bins/eliot-searchd/src/published_corpus.rs), [MCP admission](../../bins/eliot-search-mcp/src/server.rs).

Change:
- **Root API.** Add `open_plain_writer`, `open_plain_writer_with_recovery`, `RootAdmission`,
  `PlainRootGuard::writer_control_path()`, `PlainRootError::WriterBusy` (`writer_busy`) and `WriterRequired`, and
  make `open_plain` shared, exactly as the [root recipe](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#w3a-admission)
  tabulates.
- **Callers.** Switch every caller in its table.
- **CONTROL modes.** Convert every CONTROL handle that the
  [CONTROL recipe](../../crates/search-control-redb/FUNCTIONS.md#w3a-shared-readers-and-serialized-writers-selected-target-not-yet-implemented)
  lists to its stated mode, in the same change.
- **Layout.** `writer.lock` is created lazily by the first writer; `views/` follows the [view lock files](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#view-lock-files) rule (W3a pins with it, W3c adds per-delta files; whichever lands first adds `(p, 0)` creation); `qdrant/` is W2's.
- **Exclusive work.** Initialization, recovery and maintenance keep the exclusive root and ExclusiveWriter.
  Release all shared handles before an exclusive acquire, recheck or repair; ordinary Read does not repair.
- **MCP.** Replace MCP's `Semaphore::new(1)` as its recipe's "After W3a" row says.
- **Snapshots.** Keep current query snapshots until W3c.

Done: through the real binaries, as the [W3a runbook](TEST_CUTOVER.md#w3a-readers-and-one-writer) prints:
- two CLI searches and searches from two separate MCP processes return results while an Index runs;
- `retain-file` during that Index prints `{"error":"writer_busy"}` at once;
- `collect-objects` during that Index gets `busy`;
- a root created by the previous build (no `writer.lock`) is searched and then indexed;
- the `rg` check in the root recipe shows every CONTROL mutation path coming from `writer_control_path()`.

<a id="w3b"></a>
### W3b — Paged catalogue and retained data

Needs: the [CONTROL format-version rule](../../crates/search-control-redb/FUNCTIONS.md#control-format-version-and-tables-by-program); preserve readable old objects and original user data. No other program:
W1's `r1:` parser (`parse_read_ref` in dto.rs) delegates the object-format and size checks to the private
`ObjectRefDto::validate(&self, ObjectKindDto::Prepared)` in the same file, so whichever of W1 and W3b lands first, the
other needs no Read-specific change. Land it as three PRs that can proceed together, each with its own
files:

| PR | Shapes | Files |
|---|---|---|
| 1. Paged catalogue and scan staging | [scan staging](../../crates/search-source/README.md#w3b-scan-staging), [CONTROL paging](../../crates/search-control-redb/FUNCTIONS.md#w3b-paged-catalogue-and-capture) (`current_source_page`, `preflight_current_sources`), locator encoding | new `bins/eliot-searchd/src/scan_staging.rs`; `bins/eliot-searchd/src/native_root_command.rs` scan, removal and retain loop; `crates/search-control-redb/src/current_source.rs` |
| 2. Object format 2 | [object recipe](../../crates/search-source/search-revision-store/FUNCTIONS.md#w3b-api) (API, errors, marks, archive), [streamed acquisition](../../crates/search-source/search-safe-reader/FUNCTIONS.md#w3-streamed-acquisition) | `crates/search-source/search-revision-store/src/lib.rs` and `collect.rs`; `crates/search-source/search-safe-reader/src/lib.rs`; `bins/eliot-searchd/src/native_root_command.rs` `retain_file` (streamed acquisition); `crates/search-control-redb/src/object_marks.rs`; `bins/eliot-searchd/src/archive_export.rs` and `archive_import.rs`; the daemon's whole-object reads and PreparationLimits sites ([list](../../crates/search-source/search-revision-store/FUNCTIONS.md#w3b-ceilings-to-remove)); `ObjectRefDto` in `crates/search-provider-protocol/src/dto.rs`; `bins/eliot-search/src/app.rs:1142` |
| 3. Paged publication staging | [CONTROL paging](../../crates/search-control-redb/FUNCTIONS.md#w3b-paged-catalogue-and-capture) (`capture_page`, `retired_page`, `source_page`, checked counters) | `crates/search-control-redb/src/publication.rs` capture, staging and retired functions; `crates/search-control-redb/src/publication/restore.rs`; `PublishedView::source_page` and its four callers; `bins/eliot-searchd/src/published_corpus.rs` `stage_capture` |

W3b changes only the existing complete-generation publisher's ceilings and full reads. It adds no table,
sequence, validity interval or delta; those are W3c. Both edit `crates/search-control-redb/src/publication.rs` (W3b the capture/staging/retired
functions, W3c a new `crates/search-control-redb/src/publication/delta.rs` plus State, `commit_generation` and `PublishedView`); whichever merges
second rebases onto the other.

Read: [acquisition](../../crates/search-source/README.md), [object format](../../crates/search-source/search-revision-store/FUNCTIONS.md),
[Prepared readers](../../crates/search-prep/README.md#connected-baseline), [maintenance closure](../../crates/search-runtime/search-retention/FUNCTIONS.md).

Code: [scan/admission](../../bins/eliot-searchd/src/native_root_command.rs) (`record_index_file`, `index_sources`),
[acquisition](../../crates/search-source/search-safe-reader/src/lib.rs), [object store](../../crates/search-source/search-revision-store/src/lib.rs),
[capture](../../crates/search-control-redb/src/publication.rs), [prepare](../../bins/eliot-searchd/src/prepared_source.rs).

Change: Replace whole-source/corpus allocations with ordered pages and streamed acquisition/preparation. Move
object node trees, unit/structure descriptors, staging, range reads and archive/GC traversal together so every
segment remains reachable and verifiable. Content-derived reuse never merges source provenance.

| Ceiling today | Where | Replace with |
|---|---|---|
| 4096 sources; 16 MiB inventory capture | `MAX_SOURCES`, `MAX_CAPTURE_BYTES` in [publication.rs](../../crates/search-control-redb/src/publication.rs); current-source bounds; scan-side `record_index_file`, `BTreeMap` and `Vec` in [native_root_command.rs](../../bins/eliot-searchd/src/native_root_command.rs) | Scan staging (PR 1) and the publication capture cursor (PR 3); merge by key without collecting the corpus |
| 1,000,000 points; 512 MiB staged; 8 retired generations | `MAX_POINTS`, `MAX_STAGED_BYTES`, `MAX_RETIRED` in the same publication.rs | Exact checked counters with no cap and a paged retired list (PR 3). Per-source publication is W3c |
| 4096 current sources; 16 MiB current-source capture | `MAX_CURRENT_SOURCES`, `MAX_CURRENT_SOURCE_BYTES` in [current_source.rs](../../crates/search-control-redb/src/current_source.rs) | `current_source_page` stops at the page default (PR 1) |
| 32 KiB locator; 64 KiB published source row | `MAX_LOCATOR_BYTES` in current_source.rs (below the Windows path maximum); `encode_source`/`decode_source` in publication/codec.rs | Deleted: both encodings already carry a u32 length prefix (PR 1; the codec check in PR 3) |
| 8 MiB source object; 64 MiB prepared object | `MAX_SOURCE_OBJECT_BYTES` in [source-registry](../../crates/search-source/search-source-registry/src/lib.rs), `MAX_SOURCE_FILE_BYTES` in [safe-reader](../../crates/search-source/search-safe-reader/src/lib.rs), `MAX_PREPARED_OBJECT_BYTES` in [collect.rs](../../crates/search-source/search-revision-store/src/collect.rs); unnamed 8/64 MiB literals with `version != 1` checks in the [protocol DTO](../../crates/search-provider-protocol/src/dto.rs) and the other places the [object recipe](../../crates/search-source/search-revision-store/FUNCTIONS.md) lists | Object format 2: the body in segments addressed by a deterministic BLAKE3 Merkle index whose root is the ObjectRef digest (layout in the object recipe). Acquisition, hashing and preparation stream; reading a range verifies only the node path and segments it touches. Format 1 objects stay readable. Deleting the named constants alone leaves the literals: remove both |
| 8 MiB retain result | `MAX_SOURCE_RESULT_BYTES` in [app.rs](../../bins/eliot-search/src/app.rs), checked at app.rs:1142 against the `object_bytes` field of the one-line retain result | Accept any canonical u64 (PR 2). The result stays one small line; no CLI paging |

The table names the main constants; the complete verified list, including unnamed literals and per-read maxima
in the daemon, is [W3b ceilings to remove](../../crates/search-source/search-revision-store/FUNCTIONS.md#w3b-ceilings-to-remove),
which also lists the page, unit and frame constants that stay and why. The format 2 index is the node tree; each
node is one bounded page, and a reader holds one node per level. Range reads verify touched segments;
marking/export/import traverse the full dependency closure. A full-file parser's actual memory use remains
explicit; segmented storage alone does not make it streaming.

Done: every step of the [W3b runbook](TEST_CUTOVER.md#w3b-runbook) prints its stated output, on the inputs from [W3 qualification inputs](TEST_CUTOVER.md#w3-qualification-inputs):
- The generated 100,000-file tree and 1 GiB file are indexed and searched. The last line of the 1 GiB file is read back by raw and decoded Exact and by session expansion, and also by Read once W1 has landed (runbook step 2).
- An existing format 1 root built by the previous build opens: its old evidence still resolves, archive
  export/import round-trips, and collect-objects deletes nothing reachable.
- The peak working set of `eliot-searchd` is recorded for the small and large input of each pair as an
  observation, not a gate.

Deleting constants, or wrapping a whole Vec in output pages, does not meet this.

<a id="w3c"></a>
### W3c — Source-local publication and fixed-view reads

Needs: the shared point projection and CONTROL format rule; keep the complete-generation route for
initial/schema/recovery/sequence rollover. Under today's exclusive root it publishes the same way; with W3a its
fixed-view reads become cross-process. View files follow the [view lock files](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#view-lock-files) rule in either order. W2 is not needed: before W2, every `physical_generations` row gets `hosted_by` zero and `stop_mark` none ([layouts](../../crates/search-control-redb/FUNCTIONS.md#w3c-table-layouts-and-delta-lifecycle)); the owned-server fence applies once the W2 managed server is in use.

Read: [table layouts and delta lifecycle](../../crates/search-control-redb/FUNCTIONS.md#w3c-table-layouts-and-delta-lifecycle)
(keys, values, pending record, route, steps, restart), [publisher](../../crates/search-index-qdrant/search-publication/FUNCTIONS.md#stage-3b-incremental-publication),
[short fixed-view reads](../../crates/search-control-redb/FUNCTIONS.md#published-view-read-lifetime),
[point identity](../../crates/search-index-qdrant/search-point-identity/FUNCTIONS.md),
[validity payload and `close_points`](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#physical-profile-identity).

Code: [publish caller](../../bins/eliot-searchd/src/published_corpus.rs) (`publish`, line 743) plus a new
`bins/eliot-searchd/src/published_delta.rs`; [CONTROL staging/pin/CAS](../../crates/search-control-redb/src/publication.rs)
plus a new `crates/search-control-redb/src/publication/delta.rs`; [bridge points](../../crates/search-index-qdrant/search-qdrant-bridge/src/backend/points.rs);
[query](../../bins/eliot-searchd/src/verified_query.rs) and every other `PublishedView` reader. The publisher recipe is policy; its removed Rust package is not restored.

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

Done: every step of the [W3c runbook](TEST_CUTOVER.md#w3c-runbook) prints its stated output (cases also in [Stage 3B](TEST_CUTOVER.md#stage-3b--only-when-needed)):
- A one-file edit in the generated 100,000-file tree changes exactly one point ID out and one in, both of that source (runbook step 1).
- With W3a landed, a window opened before the edit still resolves its evidence after the commit. Under the
  exclusive root, a window and an Index cannot overlap, so this case waits for W3a.
- After each lifecycle step, the restart action of that state applies and no view mixes `g` and `h` rows. This
  is checked by a CONTROL test that stops after each step on a real redb file and reopens it, as
  `crates/search-control-redb/tests/source_cas.rs` does, plus one live run that kills `eliot-searchd` during
  dispatch against a real Qdrant (runbook step 2). The old-window case is runbook step 3.
- `PublishedView` holds no read transaction between calls.

<a id="w3d"></a>
### W3d — Paged input and continuing discovery

Needs: the existing pinned view (W3c's fixed views when present). W3d creates the continuation over the existing
body lane; W4 adds its name lanes, scope and documents mode into the same frames. W3d's candidate filter works with
or without W3c's `validity1` ([rule](../../crates/search-query/search-continuation/FUNCTIONS.md#candidate-filter)) and adds the
`candidate_bucket` payload itself (bridge token `bucket1`).

Read: [continuation](../../crates/search-query/search-continuation/FUNCTIONS.md) and its
[spool tables](../../crates/search-query/search-continuation/FUNCTIONS.md#spool-tables),
[wire cutover](../../crates/search-provider-protocol/FUNCTIONS.md#selected-wire-cutover) with its
[Rust shapes](../../crates/search-provider-protocol/FUNCTIONS.md#w3d-w4-rust-shapes),
[Exact input](../../crates/search-query/search-exact/FUNCTIONS.md#input-semantics-are-part-of-the-request).

Code: [wire bounds](../../crates/search-provider-protocol/src/lib.rs), [client](../../crates/search-provider-client/src/lib.rs),
[framed input](../../bins/eliot-searchd/src/framed_search.rs), [window](../../bins/eliot-searchd/src/framed_search/window.rs),
[Qdrant query](../../crates/search-index-qdrant/search-qdrant-bridge/src/backend/query.rs), `candidate_bucket` in the bridge
[codec](../../crates/search-index-qdrant/search-qdrant-bridge/src/codec.rs), [schema](../../crates/search-index-qdrant/search-qdrant-bridge/src/schema.rs)
and [collection setup/readback](../../crates/search-index-qdrant/search-qdrant-bridge/src/backend/collections.rs),
inbound frame buffers in [framed_search.rs](../../bins/eliot-searchd/src/framed_search.rs) and
[session.rs](../../bins/eliot-searchd/src/framed_search/session.rs), the CLI session stdin line guard in
[search_command.rs](../../bins/eliot-search/src/search_command.rs) (line 270: `MAX_CLIENT_FRAME_BYTES` becomes
`MAX_FRAME_BYTES`), the SDK [child.rs](../../crates/search-provider-client/src/child.rs) (lines 260 and 712 drop the
`.min(MAX_REMAINING_MS)` clamps and send the full remaining time; line 690 drops the 64 KiB `WINDOW_EXPANSION_LIMIT`
pre-check, which the daemon's one-frame rule replaces),
[Exact literal](../../bins/eliot-searchd/src/exact_literal.rs), CLI [app.rs](../../bins/eliot-search/src/app.rs) and
[search_command.rs](../../bins/eliot-search/src/search_command.rs) (`--query-file`, `--literal-file`, `--timeout-ms`,
session frames), MCP [server.rs](../../bins/eliot-search-mcp/src/server.rs) and [window.rs](../../bins/eliot-search-mcp/src/window.rs).
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change: Page request/query/selection input, exact matching state and further discovery through real CLI/MCP
consumers with the frames the protocol recipe defines. Build the continuation owner's frontier/seen/spool (new
code; nothing like it exists yet) with its [query windows](../../crates/search-query/search-continuation/FUNCTIONS.md#query-window-rule)
and lexical-body nominations, add the `bucket1` payload field, read every client frame against `MAX_FRAME_BYTES`,
reuse query encodings and use bounded independent RPC batches. Preserve lane/pair provenance, fairness, emitted order and honest coverage; transport paging alone
cannot discover beyond the first backend prefix.

| Ceiling today | Where | Replace with |
|---|---|---|
| 64 results per request | `MAX_ITEMS` in [provider-protocol](../../crates/search-provider-protocol/src/lib.rs), `MAX_HITS` in the bridge and the first-prefix window | Caller page size and the [continuation owner](../../crates/search-query/search-continuation/FUNCTIONS.md); page transport and further candidate discovery are separate |
| 2 units per source | `MAX_HITS_PER_SOURCE` in the bridge's [query.rs](../../crates/search-index-qdrant/search-qdrant-bridge/src/backend/query.rs) | Per-page diversity preference, default 2; deferred passage hits remain available on later pages. Document mode counts one entry per source |
| 120 s request and window lifetime | `MAX_REMAINING_MS`, `MAX_WINDOW_TTL_MS` in provider-protocol | A caller-chosen deadline with no fixed maximum; long work pages and continues |
| 64 KiB expansion and unit text | `MAX_EXPANSION_BYTES`, `MAX_UNIT_TEXT_BYTES` in provider-protocol; the client check at [child.rs](../../crates/search-provider-client/src/child.rs) line 690 | Both deleted ([rule](../../crates/search-provider-protocol/FUNCTIONS.md#w3d-result-pages-and-continuation)): Expand is bounded only by one reply frame (`WINDOW_EXPANSION_LIMIT` when it does not fit) and any larger range is read with Read, which pages; unit ranges are coordinates with no length check |
| 4096-byte query and Exact literal | `MAX_QUERY_BYTES` in provider-protocol/bridge; derived `MAX_CLIENT_FRAME_BYTES` | Paged request input plus paged pattern/prefix matcher state and bounded scope selectors; a frame is a chunk, not a maximum query or selection. The protocol constants are deleted; the bridge's 4096 bytes becomes the per-window size of the [query window rule](../../crates/search-query/search-continuation/FUNCTIONS.md#query-window-rule) |
| 8 MiB frame | `MAX_FRAME_BYTES` in [bounds.rs](../../crates/search-contracts/src/bounds.rs) | Stays as the transport page size: a full frame pages the response and never drops requested work |
| 16 MiB per MCP JSON-RPC message | `MAX_RPC_FRAME` (rmcp `DEFAULT_MAX_LINE_LENGTH`) in the MCP [wire.rs](../../bins/eliot-search-mcp/src/wire.rs) | Stays as the per-message frame of the MCP transport, not a total: results page (window pages, Read `next`) and large inputs travel as `query_ref`/`literal_ref`; a single reply that still cannot fit returns `MCP_RESPONSE_TOO_LARGE` |

Exact stages both the literal and its KMP prefix table in paged temporary state. A model input is split with exact
retained ranges; a large request is streamed/staged before execution. Working pages, admission queues and parser/model
batches bound simultaneous work, not admitted data. CLI argument/environment/diagnostic guards remain engineering
boundaries with file/stream input for large user payloads. Unsupported syntax and real I/O/resource failure stay explicit.

Done: the [W3d procedure](TEST_CUTOVER.md#w3d-procedure) passes: long query/scope/result streams continue without
silent truncation or fixed lifetime/result ceilings; complete output commits progress, unknown selection never
widens, and approximate exhaustion remains distinct from Exact coverage.

<a id="w4"></a>
### W4 — Names, paths and scope

Needs: W3c's versioned CONTROL row formats: the tagged `generation_evidence` value and the ranged
`generation_sources` key/value of the [W3c layouts](../../crates/search-control-redb/FUNCTIONS.md#w3c-table-layouts-and-delta-lifecycle).
Name points need evidence tag 2 and source-range kind 2 inside those formats, so W4 is written in parallel against
them but lands after the W3c change that introduces them; it then works with either publisher. Nothing else is a
prerequisite. W4 creates itself, whichever lands first:

- its CONTROL tables (the [W4 row](../../crates/search-control-redb/FUNCTIONS.md#control-format-version-and-tables-by-program):
  `collections`, `source_memberships`, the `scope_set*` tables and the `generation_member*`/name-metadata tables),
  evidence tag 2 (Name) and source-range kind 2, and the `eliot-search collection` commands;
- the bridge token `scope1` (`kind` value `name`, `name_text`, `scope_set_id`, `source_locator_key` and their indexes;
  `kind`/`source_key` too if W3c's `validity1` is absent);
- before W3d: `SearchRequest.mode`/`scope` beside the existing `query: String` and `limit: u8`,
  `SearchItem::SourceLocation`, `signals` and optional `score` ([Rust shapes](../../crates/search-provider-protocol/FUNCTIONS.md#w3d-w4-rust-shapes)),
  all inside today's one-shot result and first-prefix window: one batch of catalogue matches, then RRF over the
  lexical body and name lists of one `QueryBatchPoints` (documents mode: `QueryPointGroups`). W3d later adds paging,
  continuation and the spool without changing those fields; if W3d is first, W4 adds its lanes 2 and 3 to W3d's spool.

Read: [catalogue](../../crates/search-source/README.md#catalogue-collections-and-source-outcomes),
[exact scope](../../crates/search-query/search-access/FUNCTIONS.md#bounded-scope-compilation),
[name/body evidence](../../crates/search-query/search-candidate-validator/FUNCTIONS.md#shared-point-evidence-and-name-origins-w4w5),
[placement](../../crates/search-query/README.md#placement) with its [catalogue lookup input](../../crates/search-query/README.md#catalogue-lookup-input)
and the wire's [Rust shapes](../../crates/search-provider-protocol/FUNCTIONS.md#w3d-w4-rust-shapes).

Code: [source publication](../../crates/search-control-redb/src/publication.rs),
[Qdrant query](../../crates/search-index-qdrant/search-qdrant-bridge/src/backend/query.rs),
[query consumer](../../bins/eliot-searchd/src/verified_query.rs), [wire](../../crates/search-provider-protocol/src/dto.rs).
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change:

- **Surface.** `eliot-search collection add|rename|remove|list` registers collections
  ([collections](../../crates/search-source/README.md#collections-registration-membership-and-class)); Search gains `mode`
  (`passages`/`documents`) and `scope` (collections, path prefixes, classes) as the
  [scope recipe](../../crates/search-query/search-access/FUNCTIONS.md#bounded-scope-compilation) and protocol
  recipe define. Source class comes from the collection-relative path, not from absolute-path ancestors.
- **Catalogue.** Register collection/namespace/source identity before body acquisition. Overlap in one namespace
  shares a source, with each membership's own relative path/class. Every source, including unavailable or binary
  input, has a published source row. SourceCard is its output projection, not a separate persisted entity.
- **Names.** Index bounded `name_unit` fields from catalogue or exact Prepared metadata/structure; preserve the
  original field owner and optional genuine body mapping. Do not copy Prepared names into CONTROL or fabricate a
  body quote. Body/name points share one ID allocator, evidence lookup and source-current-point root. At W4 the only
  name field is the catalogue basename (origin `CatalogueField`, field `basename`: the last component of the source
  locator); W6 headings, W7 titles/authors and W9 symbols add theirs through the same name producer.
- **Scope.** The [scope compiler](../../crates/search-query/search-access/FUNCTIONS.md#bounded-scope-compilation)
  resolves validated `Empty`, proven `All` or paged exact selectors. It preserves collection/path/class correlation;
  scalar membership-set IDs and proven native prefixes keep common queries compact. Arbitrary logical scopes use
  exact source pages. Empty/unknown never widens. Path/component lookup uses published catalogue indexes.
- **Ranking.** [Lexical profiles](../../crates/search-lexical/FUNCTIONS.md) define text and generation-wide lane
  statistics. [Continuation](../../crates/search-query/search-continuation/FUNCTIONS.md) owns distinct-document
  nominations, fixed fusion, group-underfill checks and further discovery. Backend work size is not a result cap;
  later approximate batches preserve the emitted prefix without claiming one global ranking.

Done: the [W4 procedure](TEST_CUTOVER.md#w4-procedure) passes: asking for a file returns that source,
unsupported/empty sources are found by name, a dominant large file does not hide other first-page documents, and
overlapping scopes stay correlated without caps or cross-membership leakage. Selected body/name evidence remains
usable after publication.

<a id="w5"></a>
### W5 — Semantic discovery

Needs: the shared point projection for vector slots; W4's name lanes for the semantic name side (body-lane
semantic search works without them). Vectors are filled by the foreground Index after its lexical publication,
resumable by the next Index; W8 later moves the same fill into its background worker. The package's `components.json` (writer in build-packages.ps1, reader `bins/eliot-searchd/src/components.rs`) is
created by whichever of W2, W5 and W7 lands first; the others add only their entries ([ownership](../../integrations/eliot-search/README.md#package-components)).

Read: [passage preparation](../../crates/search-prep/README.md#w5-semantic-passage-preparation),
[named vector slots](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#w5-named-vector-slots),
[winning passage](../../crates/search-query/search-candidate-validator/FUNCTIONS.md).

Code: [preparation caller](../../bins/eliot-searchd/src/prepared_source.rs), [stored ranges](../../crates/search-prep/search-unitizer/src/prepared.rs),
[bridge](../../crates/search-index-qdrant/search-qdrant-bridge/src/backend/query.rs),
[verified query](../../bins/eliot-searchd/src/verified_query.rs), [daemon](../../bins/eliot-searchd/src/app.rs); new
`bins/eliot-searchd/src/embedding.rs` ([code locations](../../crates/search-prep/README.md#producer-code-locations)).
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change:

- **Package/runtime.** Ship the `intfloat/multilingual-e5-small` model files (MIT, 384 dimensions, 512-token
  input) and `onnxruntime.dll` as `components.json` entries with their SHA-256, through fastembed's user-defined
  ONNX route with dynamic ONNX Runtime loading; the [preparation recipe](../../crates/search-prep/README.md#w5-semantic-passage-preparation)
  names the five model files, the dependency features, the load calls and the profile identity. CPU execution; no
  build-time or runtime downloads. The MCP process keeps one persistent
  `--session-stdio` query child that holds the loaded model for the MCP session (today MCP starts a fresh client
  and daemon per call; see the [persistent query child](../../bins/eliot-search-mcp/FUNCTIONS.md#persistent-query-child));
  Index loads it once per run; one-shot CLI cold loading remains real work. ONNX runs under the attempt-marker rule for native producers.
- **Inputs/evidence.** Explicit prefixes, pooling, normalization and exact ranges; split the full body/name/query
  input without silent truncation. A unit's named MaxSim multivector stores its bounded passages. Keep full-precision
  passage vectors/ranges for source-backed excerpt selection. A name match remains metadata navigation. Reuse each
  query-window encoding across selectors/buckets and content-derived corpus work across distinct source bindings.
- **Incremental availability.** Publish lexical points first; the vector fill (foreground Index now, W8 worker
  later) writes with `update_vectors`, never a whole-point upsert that would overwrite validity. A deleted point is
  skipped. Coalesce exact input/profile work, resume through existing preparation state and yield to interactive
  use. The Qdrant server behaviors the [bridge recipe](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#w5-named-vector-slots)
  relies on (slot on a populated collection, `update_vectors` leaving payload/validity intact, its partial write
  on a deleted point, filtered group query with the MaxSim lane) were executed over REST on 2026-12-07; W5's tests
  repeat them through the bridge's gRPC code. The offline-load check in the preparation recipe runs before W5
  lands; a failed check changes the recipe, never adds a fallback.
- **Profiles.** Create and verify a compatible named slot before selecting it through publication; preserve old
  slots/model artifacts for their live views. Never query one model's slot with another model's vectors. The
  bridge owns initial HNSW/quantization settings and readback; supported MaxSim HNSW does not prove constant server
  work or ELIOT quality. Background fill may change coverage and fresh nomination order within the same profile.
- **Query.** Lexical body/name and semantic body/name are four real lanes. Reuse W4/continuation fusion and evidence
  resolution; do not create another ranking service. State `lexical_only`, `partial_hybrid` or `full_hybrid` (or `unknown`; [states](../../crates/search-query/README.md#semantic-coverage)), with
  separate body/name coverage and unfinished input/scope progress. Missing vectors do not disable covered sources.

Done: a query without the source's words (S4) and a Russian query over English sources (S8) reach their
evidence in the first five results, and lexical tasks still pass (commands in the
[seed-task procedure](TEST_CUTOVER.md#seed-task-procedure)). Evaluate cross-boundary questions and actual
ANN recall/cost after the connected product exists; byte coverage alone is not semantic equivalence. Without W8,
the fill's resume is tested through the foreground Index: interrupt an Index during the fill, and the next Index
continues from `vector_fill_progress` ([procedure](TEST_CUTOVER.md#w5-fill-resume)). **Second of W5/W8:** if W8 has already landed, W5 also runs the
[W8 runbook](TEST_CUTOVER.md#w8-continuous-freshness)'s "embedding resumes after worker exit" case and moves the fill
into the worker as the [worker batch](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#w5w8-worker-lifetime-and-stopped-root-maintenance)
step 3 says.

<a id="w6"></a>
### W6 — Structure and guided navigation

Needs: W1's Read targets and Prepared codec 2 (defined once in the preparation recipe; W7/W9/W10 add their
record types to the same codec). Path lookup uses the published catalogue; W4's name units add heading names when
present.

Read: [Markdown producer](../../crates/search-prep/README.md#first-structural-producer),
[Inspect/Follow](../../crates/search-query/README.md#guide-outline-and-link-navigation).

Code: [preparation caller](../../bins/eliot-searchd/src/prepared_source.rs), [current codec](../../crates/search-prep/search-unitizer/src/prepared.rs),
[published inventory](../../crates/search-control-redb/src/publication.rs), [query dispatch](../../bins/eliot-searchd/src/framed_search.rs);
new `search-unitizer/src/prepared/codec2.rs` and `search-unitizer/src/structure/markdown.rs` ([code locations](../../crates/search-prep/README.md#producer-code-locations)).
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change:

Current Prepared codec 1 has only text and unit ranges: structure needs Prepared codec 2, explicit producer-profile
selection/regeneration, preserved old reads and the inspected parser dependency. Inspect composes path, outline
and cue lookup in one operation and connects a known fragment to its named container with ready-to-use Read
arguments. Purpose passages and descriptive link text come through ordinary verified reads, not an intent
extractor. A missing guide falls back to available structure and discovery. Headings produce bounded name units with their exact structural locations in W4's projection.
This route supports document links into code, not compiler-resolved callers.

Done: purpose and why-to-read cues lead to the right section and source for the explanation task (S6), and old
references still read after a new publication. CLI `inspect`/`follow`, MCP `eliot_inspect`/`eliot_follow` and
`ClientFrame::Inspect`/`Follow` use the shapes of the query recipe's [Inspect](../../crates/search-query/README.md#inspect)
and [Follow](../../crates/search-query/README.md#follow); the existing variant `RootCommand::Inspect` is renamed `RootCommand::InspectDataRoot` in both enums, the CLI's
([eliot-search app.rs](../../bins/eliot-search/src/app.rs) line 29) and the daemon's
([eliot-searchd app.rs](../../bins/eliot-searchd/src/app.rs) line 17); CLI `inspect-data-root` and daemon
`--inspect-data-root` are unchanged. W6 ships forward links; reverse links,
incoming counts and the map (`include: "map"`) belong to W12a.

<a id="w7"></a>
### W7 — Research documents: PDF first

Needs: Prepared codec 2 and W1's Read targets. Large PDFs stream through object format 2 (W3b); where it has
not landed, the existing per-object ceiling is a W3b defect, never a W7 policy. PDF and W9 code depth are independent.
The package's `components.json` (writer in build-packages.ps1, reader `bins/eliot-searchd/src/components.rs`) is
created by whichever of W2, W5 and W7 lands first; the others add only their entries ([ownership](../../integrations/eliot-search/README.md#package-components)). `owned_child.rs` is created by whichever of W7 and W10 lands first.

Read: [PDF memory/coordinates](../../crates/search-prep/README.md#w7-pdf-extraction-memory-and-coordinates),
[representation and Exact](../../crates/search-query/search-exact/FUNCTIONS.md#retained-decodedutf8-identity-mode).

Code: [prepare](../../bins/eliot-searchd/src/prepared_source.rs), [Prepared codec](../../crates/search-prep/search-unitizer/src/prepared.rs),
[query](../../bins/eliot-searchd/src/verified_query.rs), [Exact](../../bins/eliot-searchd/src/decoded_exact.rs),
[wire](../../crates/search-provider-protocol/src/dto.rs), [package](../../integrations/eliot-search/scripts/build-packages.ps1); new
`bins/eliot-searchd/src/pdf_extract.rs` and `owned_child.rs` ([code locations](../../crates/search-prep/README.md#producer-code-locations)).
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change:

- **Extracted representation.** Retained original bytes → extracted UTF-8 text, a coordinate map (page → text
  range), explicit synthetic page separators outside evidence ranges and per-page gaps → an ordinary Prepared
  artifact of representation Extracted. The same reader, units,
  vectors and Qdrant points serve it; citations carry the page; Exact gains an Extracted mode. No query-time
  extraction.
- **Routing.** A source goes to PDF extraction when its name ends in `.pdf` (any case) and `%PDF-` appears in its
  first 1024 bytes, under the extraction profile the [preparation recipe](../../crates/search-prep/README.md#w7-pdf-extraction-memory-and-coordinates)
  defines; everything else keeps its current route.
- **Donor and isolation.** pdfium-render (MIT OR Apache-2.0) over PDFium, with `pdfium.dll` from
  pdfium-binaries (MIT packaging; PDFium is BSD-style licensed) as the package's `pdfium` component, loaded by
  absolute path. Extraction runs in a short-lived child `eliot-searchd --extract-pdf` (owned stdio, no inherited
  handles, the [frame protocol](../../crates/search-prep/README.md#extraction-child-protocol)); a crashed or stalled
  child is recorded as `producer_crashed`/`producer_stalled` for that input instead of a retry loop. Missing library,
  encrypted or unloadable PDFs and unreadable pages are per-source/per-page gaps with the recipe's codes.
  Text comes per page in PDFium's order; a citation is a page number plus a range in the extracted text, never a
  raw-PDF offset.
- **Pages without a text layer** are reported per page as unsupported. OCR is later depth.
- **Metadata.** Persist the PDF Info dictionary fields (title, author, subject, keywords, creator, producer, dates)
  as METADATA records in the same immutable Prepared artifact; abstract and bibliography entries are recorded as
  unsupported (`state` 2), because PDFium has no source for them. Name search and orientation reference those
  records; CONTROL does not copy them. Missing fields remain explicit. Following a bibliography entry to a document
  (normalized DOI/arXiv ID with version distinction; an exact title is only a candidate, ambiguity preserved)
  belongs to the later producer that extracts bibliographies, not to W7. A citation does not assert support for a
  claim.
- **Scientific reading.** Page coordinates alone do not qualify column reading order, tables, equations or
  bibliography extraction. Record supported structure and extraction losses; preserve original page references
  and image-only gaps. Do not return interleaved columns as a verified reconstruction of the author's reasoning.
- **Later, not part of W7's Done:** HTML (html2text), DOCX (docx-rs), notebooks (cells as coordinates) and
  LaTeX/BibTeX through the same route, each with its own profile id.

Done: the PDF seed tasks (S14–S16) over the [PDF corpus](../../qualification/pdf-corpus.md) are answered with
page-cited evidence, unreadable pages are listed, and a PDF that PDFium rejects or crashes on becomes a gap without
stopping the run.

<a id="w8"></a>
### W8 — Continuous freshness

Needs: W3a's shared root and writer lock. It publishes through whichever publisher exists (source-local once W3c
lands, so a small edit stays cheap) and whichever endpoint rule exists: before W2 the worker requires the
launcher's `--qdrant-url`, and after W2 it may resolve the managed server
([worker request](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#worker-request)). W8 introduces the
background worker. If W5 is in the tree, the worker also runs W5's vector fill; otherwise its batch has no fill step.

Read: [worker lifetime](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#w5w8-worker-lifetime-and-stopped-root-maintenance),
[watch client cutover](../../bins/eliot-search/FUNCTIONS.md#w8-watch-client-cutover),
[source observations](../../crates/search-source/README.md#identity-and-current-state).

Code: [foreground watch](../../bins/eliot-search/src/app/watch.rs), [Index/reconcile](../../bins/eliot-searchd/src/native_root_command.rs)
(`index_sources`, `index_command`, the `CANCELLED` flag), [daemon commands](../../bins/eliot-searchd/src/app/bootstrap.rs)
(`is_command`), [Search/window launch points](../../bins/eliot-searchd/src/framed_search.rs),
[root locks](../../crates/search-runtime/search-runtime-owner/src/plain_root.rs). New daemon module
`bins/eliot-searchd/src/worker.rs`; new daemon commands `--worker` and `--worker-status`; new setting
`[worker] interval_ms` and `full_verify_interval_ms`; new CONTROL table `reconcile_status`; new summary field `QuerySummary.freshness`
([protocol](../../crates/search-provider-protocol/FUNCTIONS.md#query-scope-summary)).

Change:

One background mode of the existing daemon reconciles saved selections and embeds corpus inputs. CLI and MCP
start it on demand through the `eliot-searchd` child that already holds the root (after Index, at Search/window
Open, in `--worker-status`); `watch` observes that same worker, replacing its independent bare-Index polling loop. Leaving the
foreground watcher stops its wait, not the shared worker.

The [root owner](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#w5w8-worker-lifetime-and-stopped-root-maintenance)
owns the start/owner locks, idle lifetime and incarnation-bound stop. A worker keeps owner.lock across idle,
runs a has-work check under the shared root every `[worker] interval_ms` and takes writer.lock only for a real
batch or one short status write; maintenance can stop it without inverse lock
order. Detached startup inherits no CLI/MCP pipes. No active-client registry, new socket or scheduler service.

Reuse desired-state/pending-preparation records and periodic polling reconcile; polling is the selected change
detection. A filesystem-notification producer is not selected (`notify` is CC0, which `deny.toml` does not allow).
Coalesce duplicate input/profile work and publish successful independent changes. The worker's writer-lock
acquisition, intervals and stop marker follow the root recipe. Live verification is opt-in for selected sources: size/time are hints, a digest is an observed content
match. Status uses last reconcile, known lag and coverage; never scan/stat/hash the corpus for a small response.

The launch points, the batch (`index_sources` over stored admissions, then W5's fill), the no-deadline batch with
cooperative stop, the stop pre-signal and the status probe are all in the
[worker recipe](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#w5w8-worker-lifetime-and-stopped-root-maintenance).

Done: edits become searchable without a command, multiple clients cause one reconcile loop, maintenance stops an
idle worker and a worker in a long batch, a stopped or killed worker is replaced by the next launch, and observed
staleness is visible in `watch` output and `QuerySummary.freshness`. Every W8 step of the
[W8 runbook](TEST_CUTOVER.md#w8-continuous-freshness) gives its expected output. **Second of W5/W8:** whichever of
W5 and W8 lands second also runs the runbook's "embedding resumes after worker exit" case, which needs both W5's
`vector_fill_progress` and W8's worker. The program that lands first does not test it.

<a id="w9"></a>
### W9 — Code outline

Needs: Prepared codec 2 (outline record type) and W1's Read targets; independent of W6 and W7.

Read: [Rust outline producer](../../crates/search-prep/search-code-enricher/FUNCTIONS.md),
[structure codec](../../crates/search-prep/README.md#first-structural-producer).

Code: [prepare](../../bins/eliot-searchd/src/prepared_source.rs), [current Prepared codec](../../crates/search-prep/search-unitizer/src/prepared.rs),
[query dispatch](../../bins/eliot-searchd/src/framed_search.rs); new `search-unitizer/src/structure/rust_tags.rs`
([code locations](../../crates/search-prep/README.md#producer-code-locations)). The outline policy directory has no live Rust crate and gets none.
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change:

Connect the Rust outline producer and add the narrow capture that gives a method its owning `impl` type. Then Python, TypeScript/JavaScript, Go, C/C++ and
Java: each is a grammar and its tags query under its own structural profile, through the same Prepared artifact,
Inspect and Read. The donor's u32 byte/point coordinates cannot represent an arbitrarily large syntax tree;
preflight that boundary and report an outline-only gap while retaining full text Search/Read. Never wrap offsets
or label a partial parse complete. Definition names produce bounded W4 name units with their exact structural locations. Unsupported languages keep text navigation.

tree-sitter runs in-process under the attempt-marker rule. The outline record stores the owner captured by the
recipe's narrow `impl` query; the query and the bundled tags were executed against `dto.rs` and `layout.rs` at
`7ac7bd2e` on 2026-12-07 (see the recipe).

Done: the duplicate-name task (S13) reaches the right definition with its owning `impl` type.

<a id="w10"></a>
### W10 — Code relations

Needs: Prepared codec 2 (relation records), the shared point projection (`relation` kind) and the Follow shape;
W9's definitions when present. The graph client spawns through `bins/eliot-searchd/src/owned_child.rs`, which
whichever of W7 and W10 lands first creates ([code locations](../../crates/search-prep/README.md#producer-code-locations)).

Read: [code relations](../../crates/search-prep/search-code-enricher/FUNCTIONS.md#w10-code-relations),
[Follow](../../crates/search-query/README.md#guide-outline-and-link-navigation).

Code: [prepare](../../bins/eliot-searchd/src/prepared_source.rs), [Prepared codec](../../crates/search-prep/search-unitizer/src/prepared.rs),
[bridge projection](../../crates/search-index-qdrant/search-qdrant-bridge/src/model.rs) (`PointInput`, model.rs:102-110) and its [payload codec](../../crates/search-index-qdrant/search-qdrant-bridge/src/codec.rs) (codec.rs:55-70), [query dispatch](../../bins/eliot-searchd/src/framed_search.rs).
There is no relation producer or handler yet. New modules ([code locations](../../crates/search-prep/README.md#producer-code-locations)): own relations in
`search-unitizer/src/structure/rust_tags.rs`; the graph client in `bins/eliot-searchd/src/code_graph.rs`, spawning
through `bins/eliot-searchd/src/owned_child.rs`; anchor binding in `search-unitizer/src/structure/graph_facts.rs`.
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change:

Two producers fill the same relation records; Qdrant is their index (point kind `relation`), no second index or
SCIP import. ELIOT never runs a compiler, build script or language server on a source.

- **Own syntax relations.** The tree-sitter tags queries that W9 uses also capture references (Rust:
  `@reference.call`, `@reference.implementation`). Each becomes a name-resolved relation record: origin range,
  relation kind, target name, producer.
- **Imported code graph (optional).** When the user configures their codebase-memory-mcp executable and project,
  preparation acts as a read-only MCP client: it pages `query_graph` with the recipe's Cypher for
  DEFINES/CALLS/IMPORTS/IMPLEMENTS edges and never calls indexing or write tools, never at query time. The graph
  has no file time or hash, so each fact binds to a retained revision only when its anchor text (definition name,
  callee) is at the stated line of that revision; line ranges convert to bytes through the retained text.
  Anything else stays unbound.

Follow returns definitions, references, callers and implementations one hop at a time with use site, producer and
coverage (`name_resolved`, `graph_resolved` with strategy/confidence, `unbound`). An empty result is not proof of no usage.

Done: S10's callers are returned with coverage stated, from ELIOT's own relations and, when configured, from the
imported graph; after an edit that moves a function, the imported facts of that function are reported unbound.

<a id="w11"></a>
### W11 — History

Needs: the Follow shape and W1's Read targets; a local repository object database selected by the user.

Read: [source identity](../../crates/search-source/README.md#identity-and-current-state),
[Follow scope](../../crates/search-query/README.md#guide-outline-and-link-navigation);
[gix evidence](../audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#code-and-history-donors) when selecting its API.

Code: [source admission](../../bins/eliot-searchd/src/native_root_command.rs), [prepare](../../bins/eliot-searchd/src/prepared_source.rs),
[published inventory](../../crates/search-control-redb/src/publication.rs), [query dispatch](../../bins/eliot-searchd/src/framed_search.rs).
History acquisition and Follow are planned integrations, not existing commands. New `bins/eliot-searchd/src/history.rs`
and `search-unitizer/src/structure/commit_record.rs` ([code locations](../../crates/search-prep/README.md#producer-code-locations)).
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change:

Read a selected repository's object database with gix, read-only and with isolated configuration: no `git`
executable, hooks, filters, textconv/diff drivers, system/global/user config or external alternates. Each commit is
a source in that repository's history namespace; its retained bytes are the canonical commit record the
[history recipe](../../crates/search-source/README.md#history-acquisition) defines (id, parents, author,
author date, message, changed paths), so it is searched and read like any text. Commits are added incrementally
from the last recorded tip per ref, in pages, without a count cap; shallow or partial clones report missing
objects as gaps. Each changed path becomes a `commit` relation point carrying the path and new blob id. A retained
file revision binds to commits by its git blob id, which ELIOT computes from the retained bytes and compares with
those points at Follow time (`blob_bound`/`path_only`); autocrlf/filter differences leave it `path_only`. Follow
leads from a location to the commits that changed its file and from a commit to its changed locations. Line-level
blame is not part of W11.

Commit messages contain only the rationale actually recorded there. Locally imported issue/PR discussions and
research metadata may enter as ordinary sources with origin URL, observed time, author and version. An external
collector can produce them; Search/Follow never fetch an unknown link at query time. Preserve authors' claims,
actual changes and agent inference separately.

Done: "why was this changed" (S11) reaches the named commit's message, and that commit's changed locations read
through Follow (commands in the [seed-task procedure](TEST_CUTOVER.md#seed-task-procedure)).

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
[query dispatch](../../bins/eliot-searchd/src/framed_search.rs); citations are parsed in W6's
`search-unitizer/src/structure/markdown.rs`. Extend the W1/W6 handlers when delivered;
current root `Inspect` is a different operation, not an existing content-navigation handler.
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change: Keep notes as ordinary Markdown sources in any registered collection (a notes collection is a convention). The optional `eliot-citations` fenced
block carries versioned JSON Lines with the path, emitted Read reference and half-open range. Stream it through
the existing decoder; preparation writes the citation records into the note's Prepared artifact and the Index
publication projects them into `relation` points ([timing](../../crates/search-query/README.md#version-bound-notes)). The note remains the original binding,
not a sidecar/CONTROL-only record or new note RPC. Mark changed/deleted/unavailable/unchecked references without
rebinding to today's head. Same-source citations across revisions are self-history, not independent support;
a note alone does not promise perpetual retention.

Inspect `include: ["map"]` projects catalogue, Prepared structure and reverse relations as the
[orientation map](../../crates/search-query/README.md#orientation-map) defines: `entry_guides`,
`responsibility_cues` and `most_referenced.files` in W12a (request, response, CLI/MCP mapping and selection rules
are there).
Maintain target resolution (`target_source_key` on relation points) on Index, including unchanged neighbours when
targets move, disappear, reappear or change structure/fragments; counts are not stored. Keys include
collection/view, origin membership and normalized target path, with unresolved destinations retained. Links and
code relations are `relation` points in the shared projection, read at the view's `(physical generation, g)`;
incoming counts are Qdrant counts over those points in that view, so old Inspect/Follow never read today's mutable
aggregates. No second map document, summary cache or per-request whole-corpus map build. Authored responsibility
cues remain quoted source facts.

Done: S17 ([procedure](TEST_CUTOVER.md#seed-task-procedure)): orientation works without a guide, and a returning
session sees a note's cited source marked `changed` after an edit while the exact retained citation still reads its
original revision.

<a id="w12b"></a>
### W12b — Enrich the same map with delivered producers

Needs: W12a and the producer being connected. W12b applies to two producers, each landing on its own: W10 (code
relations) adds `map.most_referenced.names`; W11 (history) adds `map.recent_changes`. W7 and W9 add nothing to the
map beyond the W4 name units they already feed.

Read: the [orientation map](../../crates/search-query/README.md#orientation-map) and the connected producer's rule.

Code: [prepare](../../bins/eliot-searchd/src/prepared_source.rs), [published facts](../../crates/search-control-redb/src/publication.rs),
[query dispatch](../../bins/eliot-searchd/src/framed_search.rs) and the delivered producer. Extend the W12a
handlers through these paths; no separate map engine.
Use [public query wiring](CODE_MAP.md#public-query-wiring) for changed requests/results, schemas and agent delivery.

Change: fill the map part that belongs to the connected producer, with its provenance (`coverage.producers`) and
its binding labels. Conflicting guidance stays visible in the defined shape: every guide candidate of one directory
is listed in `responsibility_cues[].cues`, none marked authoritative, each with its own read target and revision.
Reuse ordinary notes and retained reads for explanations.

Done: S18 (W10) and S19 (W11) in the [seed-task procedure](TEST_CUTOVER.md#seed-task-procedure), each run when its
producer lands; before that, the same call reports the part as `coverage.missing` with `PRODUCER_UNAVAILABLE`.

<a id="minimal-cross-owner-values"></a>
## Cross-owner values

| Value | Meaning |
|---|---|
| PlainRootGuard | Current root-owner type retaining the root path and process-lock handle |
| ObjectRef | Format version, kind, content address and exact length; no crypto profile |
| SourceRecord | Source identity, non-reset row/registration guard, retained reference and selection facts |
| Collection membership | Stable collection/source identity with correlated relative path/class; immutable scope-set IDs compact shared collection/class predicates |
| Point evidence | One source-bound tagged location of point kind `body`, `name` or `relation`; Name references canonical catalogue or Prepared fields and never fabricates body evidence; a relation carries its origin range, kind, target and coverage |
| Read target | `{read_ref, start, end}` (bytes) or `{read_ref, line_start, line_end}`; `read_ref` = `r1:<object-format>:<byte-length>:<blake3>` of the Prepared artifact |
| Object format / Prepared codec | Object format 1 or 2 (W3b segments) stores any object; Prepared codec 1 (text + units) or 2 (adds structure, extracted pages, outline, relation records) is the artifact's record layout; the two version independently |
| Attempt marker | Durable `(input ObjectRef, producer profile)` row written before a native producer runs; a leftover row is a strike, the second strike (or a crash the parent observes) makes it `crashed` (`producer_crashed`) |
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
