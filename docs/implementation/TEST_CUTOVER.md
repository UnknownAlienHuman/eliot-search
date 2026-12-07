# Verification after the connected implementation

During implementation, use only the [minimal check/Clippy closure](WORKING_GUIDE.md#minimal-production-checks).
This page is the later behavior checklist, not a reason to build a test platform before the product.
Checklist rows are not execution claims. [The registry](../audit/ANALYSIS_REGISTRY.md#evidence-status) records actual runs and their scopes.

## Stage 1 — Foundation

Help/version have no filesystem effects. Existing/empty/unsupported/busy roots are distinguished. Initialize
manifest-last; reopen exactly; a second process gets Busy. Keep the same lock file through cleanup/restart.
No keys, profile selection, owner epochs or init replay. Unknown/user data is never removed to make init succeed.
Check private same-directory no-clobber publication, conflict and interruption on each supported OS. Report actual
durability rather than inferring it from successful readback. [Root](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md) owns details.

## Stage 2 — one file to one CLI excerpt

Run the actual binaries through acquisition → retained object/current row → preparation → real Qdrant → matching
published evidence → verified CLI excerpt. Check exact bytes/ranges, empty input, corrupt/missing evidence,
oversize input and cancellation. A mock backend or old local index is not that result.

[Lexical](../../crates/search-lexical/FUNCTIONS.md) and
[bridge](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md) own the exact schema, scoring, canary
and client/server version. Check those fields there instead of copying a second table into this checklist.
No watcher, encryption, permission framework or incremental point history is a prerequisite.

## Stage 3A — convergence and resources

Restart/reopen; edit/removal; partial inventory; stale acquisition/preparation and ABA; lost wake-ups; complete
fixed-input generation; commit/install interruption; old pinned view; whole-generation cleanup. Confirm scope
filters and IDF use the intended population and never widen an unknown/empty selection.

#### Predeclared Stage 3A corpus qualification profile

This profile was predeclared before benchmarking; corpus and acceptance limits below are unchanged.
The 9e574180 optimized RELEASE fixed-input run is FULL_RELEASE_PASS at its recorded sampling/evidence scope;
[the registry](../audit/ANALYSIS_REGISTRY.md#release-fixed-input-resource-evidence) records pins, measurements,
UNKNOWN unsampled peaks and unexercised replacement. Earlier DEBUG failures/incomplete runs remain distinct.
This is not universal peak, replacement-workload, platform or whole-product qualification.

**Corpus class `ordinary-repo-1`:** exactly 1000 unique UTF-8 code/text/JSON files totalling exactly 128 MiB;
exactly one 8 MiB boundary file and every other file at most 256 KiB. Content derives from representative
project source/docs/JSON with deterministic unique markers, never identical duplicate bodies. Qdrant 1.20
text index residency is explicit **Pinned** for this class.

**Acceptance limits (pre-measurement proposals, parent-approved):**
Full Index <=120 s (the existing single-operation budget; no new allowance), noop <=60 s; sequential search
p95 <=500 ms / max 2000 ms and at least 2 queries/s; full throughput at least 1.1 MiB/s and 8.4 files/s.
Product combined CLI+daemon average CPU <=8.0 core-equivalents, Qdrant <=16.0; whole-machine utilization
<=80% average on 32 logical cores is an environment-validity condition, not product-regression proof.
Working set / handles: product combined <=4 GiB / 512, Qdrant <=8 GiB / 1024. Disk for Source/Prepared/CONTROL
<=2x corpus + 1 GiB. Separately, Qdrant storage <=8x corpus + 1 GiB after convergence and 10 min of cleanup;
transient replacement storage high-water <=16x corpus + 2 GiB. These backend bounds cover all current and
retained generations, WAL/index/payload and any snapshots. Measure on dedicated, initially empty benchmark
storage; report total Qdrant storage and all generations, not only live point count. The fixed-input run
measured total storage/observed high-water; generation-replacement high-water remains unexercised.
Stable known cleanup backlog is 0 beyond the current generation after 10 min; no partial generation is visible.
The run used the source caps of that time; they are not product limits.

Resource counters use actual available peaks where possible and are reported as sampled maxima; an unknown peak
is UNKNOWN, never verified. This historical corpus class does not qualify all large/mixed collections or close
the [next product work](README.md#next-product-work). Per-source publication in [W3](README.md#w3) serves those
requirements.

<a id="stage-3b--only-when-needed"></a>
## Stage 3B — per-source publication

Checks for [W3](README.md#w3): the first implementation replaces every point of only the changed source,
reusing preparation/vectors by content where possible. View `g` still
returns the old points and view `g+1` the new ones; a crash between the Qdrant effects and the CONTROL commit
leaves view `g` intact and recovery rolls forward the same fixed delta after resolving outstanding writes;
an unresolved late dispatch cannot race compensation or a later same-generation publication. Cleanup deletes closed points only
below the oldest live view; a reader that read sequence `g` just before publication `g+1` and its cleanup either
keeps all of view `g` or starts again with `g+1`, never a partial view; a removed source disappears from the new
view only; vectors written to a point after a publication closed it leave it closed. Ordinary no-op/preparation
reuse is independent of this mechanism.

<a id="w2-server-start"></a>
## W2 — server start

Run on Windows x64 in PowerShell 7 from the checkout root, with no Qdrant running and with the probes P1-P5
([Windows evidence](../runtime/QDRANT_NATIVE_WINDOWS.md#windows-evidence-required-for-qdrant-120)) recorded.
`C:\t` is a fresh scratch directory and `C:\t\qdrant\qdrant.exe` is the extracted official 1.20+ release asset.
Each line states the expected result; any other result is a FAIL to record.

```powershell
cargo build --release --locked -p eliot-search -p eliot-searchd -p eliot-search-mcp
& .\integrations\eliot-search\scripts\build-packages.ps1 -BinaryDirectory "$PWD\target\release" `
    -QdrantBinary 'C:\t\qdrant\qdrant.exe' -DataRoot 'C:\t\root' -OutputDirectory 'C:\t\pkg'
$bin = 'C:\t\pkg\plugin\bin'; $cli = "$bin\eliot-search.exe"; $d = "$bin\eliot-searchd.exe"; $mcp = "$bin\eliot-search-mcp.exe"
Copy-Item -Recurse .\crates\search-prep 'C:\t\corpus'
Get-Process qdrant -ErrorAction SilentlyContinue                                    # nothing
& $cli initialize-data-root --data-root 'C:\t\root' --daemon $d                     # exit 0
& $cli index 'C:\t\corpus' --data-root 'C:\t\root' --daemon $d                      # {"operation":"index","state":"refreshed"}, exit 0
$e = Get-Content 'C:\t\root\qdrant\endpoint' | ConvertFrom-Json; $e.state, $e.pid   # running, a number
(Get-Process -Id $e.pid).Path                                                       # C:\t\pkg\plugin\bin\qdrant.exe
& $cli search --query choose_end --source-info --data-root 'C:\t\root' --daemon $d  # exit 0, output contains layout.rs
```

| Case | Commands | Expected |
|---|---|---|
| CLI exits at once | `Measure-Command { & $cli search --query choose_end --data-root 'C:\t\root' --daemon $d }` right after `stop-backend` (cold start) | seconds, far below the 120 s budget; `qdrant` still running afterwards |
| Two clients, before W3a | `$a = Start-Job { & $using:cli search --query unit --data-root 'C:\t\root' --daemon $using:d }; $b = Start-Job { ... same ... }; Receive-Job $a,$b -Wait` | each prints results (exit 0) or a `Failed` terminal carrying `ROOT_BUSY` (exit 2); after retrying the busy one, `(Get-Process qdrant).Count` is 1 and `endpoint.pid` is unchanged |
| Two clients, after W3a | same jobs | both print results; one `qdrant` process |
| Adopt after a daemon crash | with the server running: `Invoke-RestMethod -Method Delete "http://127.0.0.1:$($e.http_port)/collections/eliot-server-$($e.server_id)"`, then rewrite `endpoint` with `state` `starting`, `pid` and `process_creation` null, then run one search | results; `endpoint` is `running` with the same pid; the marker collection exists again; one `qdrant` process |
| 150-character root | `$long = 'C:\t\' + ('a' * 145); & $cli initialize-data-root --data-root $long --daemon $d; & $cli index 'C:\t\corpus' --data-root $long --daemon $d; & $cli search --query unit --data-root $long --daemon $d` | all exit 0 |
| Foreign server on the saved port | `& $cli stop-backend --data-root 'C:\t\root' --daemon $d`; `$l = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback, $e.http_port); $l.Start()`; search | results; the new `endpoint.http_port` differs; `$l` still listening; `$l.Stop()` |
| Long storage path | fresh root `C:\t\r2`, `$env:LOCALAPPDATA = 'C:\t\' + ('p' * 95)`, index | either success or `{"error":"BACKEND_START_FAILED"}` with the OS error in `C:\t\r2\qdrant\server.log`; then a fresh root `C:\t\r3` with `--config-file C:\t\q.toml` containing `[qdrant]` / `storage_parent = 'C:\q'` succeeds and `endpoint.storage` starts with `C:\q\` |
| stop-backend | `& $cli stop-backend --data-root 'C:\t\root' --daemon $d` twice | first `{"result":"stopped","server_id":"<32hex>"}` and `Get-Process -Id $e.pid` fails; second `{"result":"already_stopped",...}` |
| Explicit URL | start `C:\t\qdrant\qdrant.exe` yourself on 6333/6334; `& $cli search --query unit --qdrant-url http://127.0.0.1:6334 --data-root 'C:\t\r4' --daemon $d` on a root indexed with that URL; then `stop-backend` | results; `C:\t\r4\qdrant\endpoint` absent; `{"result":"not_managed","server_id":null}`; your server keeps running |

<a id="w3a-readers-and-one-writer"></a>
## W3a — readers and one writer

Uses the W2 setup above, or an explicit `--qdrant-url` before W2. `C:\t\big` is a generated tree large enough that
Index runs for minutes:

```powershell
New-Item -ItemType Directory 'C:\t\big' | Out-Null
1..100000 | ForEach-Object { Set-Content "C:\t\big\f$_.txt" "token$_ alpha beta gamma" }
& $cli index 'C:\t\big' --data-root 'C:\t\root' --daemon $d          # first run, exit 0
Add-Content 'C:\t\big\f1.txt' 'changed'                                # make the next run do work
$idx = Start-Job { & $using:cli index 'C:\t\big' --data-root 'C:\t\root' --daemon $using:d }
```

| Case, while `$idx.State` is `Running` | Commands | Expected |
|---|---|---|
| Two CLI searches | two `Start-Job` searches for `alpha` | both exit 0 with results; neither carries `ROOT_BUSY` |
| Two MCP processes | `Invoke-McpSearch` below, run in two jobs | both replies are JSON-RPC results without `"isError":true` |
| Second writer | `Measure-Command { & $cli retain-file --file 'C:\t\big\f2.txt' --data-root 'C:\t\root' --daemon $d }` | stderr `{"error":"writer_busy"}`, exit 2, well under 1 s |
| Maintenance | `& $cli collect-objects --data-root 'C:\t\root' --daemon $d` | `{"error":"busy"}`, exit 2 |
| After Index | `Receive-Job $idx -Wait` | `{"operation":"index","state":"refreshed"}` |
| Old root | a root created and indexed by the previous release build, opened by the new one: search, then index | search works; `writer.lock` appears only after the index |
| Writer paths | `rg -n "ControlWriter::open\|commit_current_source\(\|ensure_preparation_settings\(\|commit_preparation\(" bins/eliot-searchd/src` | every CONTROL path argument comes from `writer_control_path()` |

```powershell
function Invoke-McpSearch([string]$Query) {
    $psi = [Diagnostics.ProcessStartInfo]::new($mcp, "--data-root C:\t\root --daemon `"$d`"")
    $psi.RedirectStandardInput = $true; $psi.RedirectStandardOutput = $true; $psi.UseShellExecute = $false
    $p = [Diagnostics.Process]::Start($psi)
    $p.StandardInput.WriteLine('{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"runbook","version":"0"}}}')
    $null = $p.StandardOutput.ReadLine()
    $p.StandardInput.WriteLine('{"jsonrpc":"2.0","method":"notifications/initialized"}')
    $p.StandardInput.WriteLine((@{ jsonrpc = '2.0'; id = 2; method = 'tools/call'
        params = @{ name = 'eliot_search'; arguments = @{ query = $Query; limit = 1 } } } | ConvertTo-Json -Depth 6 -Compress))
    $reply = $p.StandardOutput.ReadLine()
    $p.StandardInput.Close(); $p.WaitForExit()
    $reply
}
```

<a id="w8-continuous-freshness"></a>
## W8 — continuous freshness

Uses the W2 setup with W3a landed, and `[worker]` / `interval_ms = 5000` in `C:\t\w.toml`, passed as
`--config-file C:\t\w.toml` on every command below. Workers are counted with
`Get-CimInstance Win32_Process -Filter "Name='eliot-searchd.exe'" | Where-Object CommandLine -match '--worker( |$)'`.

| Case | Commands | Expected |
|---|---|---|
| Launch | `index 'C:\t\corpus' ...`, then count workers | exactly 1; `C:\t\root\worker\incarnation` holds 32 hex characters |
| Edit without a command | `$tok = "zebra$(Get-Random)"; Add-Content 'C:\t\corpus\README.md' $tok`, then a search for `$tok` every 5 s for up to 120 s | the token is found without running `index` |
| One loop for many clients | two CLI searches, one `Invoke-McpSearch`, then `watch --interval-ms 2000 ...` for 10 s (Ctrl-C) | still exactly 1 worker; `watch` printed `{"worker":"running",...}` lines and exited 130; the worker is still alive |
| Staleness visible | `search ... ` output | its summary contains `"freshness"` with `worker_running` true and a recent `last_completed_unix_ms` |
| No selections, no worker | a fresh initialized root with nothing indexed: one search attempt | no worker process for it |
| Embedding resumes (once W5 landed) | `Stop-Process -Id <worker pid>` during a fill, then one search | a new incarnation; the fill continues from the saved `vector_fill_progress`, not from zero |
| Maintenance stops a long batch | `Add-Content 'C:\t\big\f3.txt' x` so the worker reconciles `C:\t\big`, then `stop-backend` while it runs | `{"result":"stopped",...}` within seconds; 0 workers; `worker\stop` cleared afterwards |
| Restart after stop | one search | a new worker starts; the server starts again |

## Later stages

Exact: representation-specific scan, cross-block matches, no cross-source matches, integrity and truthful gaps.
Session: complete terminal before display, cursor commit, expiry, cancellation, backpressure and child reap.
Maintenance: stopped-root marking, archive/import isolation, interrupted copy and original preservation.
Git/documents/models/adapters: only selected consumers; no-execute input and actual bounded behavior.
Application encryption and remote/restricted-client systems are outside [local scope](../architecture/LOCAL_SCOPE.md).

<a id="agent-navigation-comparison"></a>
## Acceptance tasks

After the connected product exists, qualify the [plan's](README.md#next-product-work) outcomes through the real
binaries and packaged MCP: the expected evidence, or evidence that supports the answer equally, is reached, and the
explanation built on it is correct. A shorter answer with a wrong causal explanation fails.

| Task | Passes when |
|---|---|
| Understand an unfamiliar project | Its purpose, relevant responsibilities and constraints are explained from sources, with a useful next read and its reason, not just a file list |
| Explain a behavior or proposed change | The relevant entrypoint, owner, caller and failure path are traced; what would change and which evidence/tests would check it are identified |
| Navigate a research/document collection | The question, relevant claim, supporting method/result and limitations are reached through sections/references; a citation is distinguished from support |
| Missing, obsolete or conflicting guidance | Available structure/discovery is used; conflicts are preserved and authored intent, actual code and agent inference stay distinct; no custom map is required |
| Known file/ref and range or heading | It is read directly, without a prior ranked search, model call or live window; overlapping same-revision reads are combined without losing requested material |
| Definition and callers with duplicate names | The right definition and supported relations are reached; name matches and missing semantic coverage are distinguished |
| Right file, wrong plausible wrapper | The relevant definitions/sections are compared and the actual owner is reached; a wrapper or same-named neighbour is not accepted because the file is correct |
| Claim phrased without the source's exact terms | Supporting evidence is reached, or the failure is stated; literal-marker recall alone does not count |
| Return after an edit or restart | Available structure/routes are reused; changed inputs/targets are handled; old refs read old retained bytes or report unavailable |

For W6, use an authored project guide to choose a responsibility, inspect its relevant section/link cue, follow a
local reference into code or a document, then read enough evidence to explain a real behavior and a failure or
counterfactual change. Check every material claim against source. A handler that only returns an inventory or
hides the same broad reads behind a small reply does not pass. Include a task without a curated project map, and
do not silently convert a missing structure/relation producer into an empty result. Without authored purpose,
accept a supported provisional role or purpose-undetermined with concrete locations for investigation. An
unmarked older guide remains authored evidence tied to its revision, not automatically stale or authoritative.
Direct code reads can establish a particular caller/path; this does not qualify precise caller enumeration
without a language producer.

Exercise the actual Markdown producer and versioned prepared reader: purpose/link cues preserve their source
ranges. Start with an unchanged guide already prepared as v1; explicit profile selection must regenerate structure,
same-input/profile reuse must avoid redoing it, and the old ref must still read v1 text. Follow uses the stored
link occurrence/destination, not arbitrary caller text. After publishing a target edit/removal, the old expected
namespace/sequence returns view-changed; after reorientation, the unchanged origin is resolved against the new
view/target state. Check origin binding and both view fields; no silent retargeting. This first document-link
route does not qualify code caller navigation.

Check fragment-to-container navigation on a range inside a section and one crossing sibling boundaries. Follow
the emitted Read arguments unchanged, including Unicode before/inside the range; the agent must not compute byte
offsets. A container read may cross retrieval-unit boundaries. Preserve the original hit and rank, distinguish
heading/name spans from body/section spans, and keep old profile-0 text readable when structure is unavailable.
Include a retrieval unit spanning two elements with its displayed excerpt inside one: automatic context follows
the excerpt, while inspecting the whole unit preserves both. DecodedUtf8 Exact uses its match range, not its excerpt.
Raw-source offsets require a checked mapping before this lookup; never apply them directly to transformed text.
Do not require a particular tool sequence if a different route reaches sufficient correct evidence.

<a id="seed-tasks"></a>
### Seed tasks

**Corpus.** The code corpus is this repository at commit `7ac7bd2e`, checked out into its own directory and
registered as one collection. `docs/implementation/TEST_CUTOVER.md` and `docs/audit/` are excluded from that
collection: they contain these questions next to their answers. History tasks also select that checkout's
repository. Expected evidence below names places at that revision, so later code changes do not move it.

**Pass rule.** A task passes when the agent, through the packaged MCP or CLI only, reads the expected evidence (or
evidence that supports the answer equally) and its answer states the fact correctly; a reviewer checks the answer
against the cited ranges. Tasks marked *ranked* also require the expected file among the first five results of one
Search or Inspect call. A wrong or unsupported explanation fails even when the evidence was reached.

| # | Task as the agent states it | Expected evidence at `7ac7bd2e` | Exercises | Item |
|---|---|---|---|---|
| S1 | Where is `MCP_ROOT_BUSY` produced? | `bins/eliot-search-mcp/src/server.rs` (lines 623, 757) and `bins/eliot-search-mcp/src/window.rs` (line 436) | Identifier | current Search |
| S2 | What happens when a second process takes the root lock? | `acquire_lock` in `crates/search-runtime/search-runtime-owner/src/plain_root.rs` | Words | current Search |
| S3 | Why was encryption removed from the product? | `docs/architecture/LOCAL_SCOPE.md`, opening section | Rationale | current Search |
| S4 | Where is text split into chunks? *ranked* | `choose_end` in `crates/search-prep/search-unitizer/src/layout.rs` | Idea in other words: the source says "unit" | W5 |
| S5 | How should support for PDF files be added? | `crates/search-prep/README.md` section "W7 PDF extraction memory and coordinates" and W7 in `docs/implementation/README.md` | Topic absent from code | W5 |
| S6 | What is this project for? | `README.md` and the Vision in `docs/architecture/README.md` | Orientation | W6 |
| S7 | Open `framed_search.rs` *ranked* | `bins/eliot-searchd/src/framed_search.rs` first, not `framed_search/window.rs` | File by name | W4 |
| S8 | Как устроена публикация индекса? *ranked* | `bins/eliot-searchd/src/published_corpus.rs` and `crates/search-index-qdrant/search-publication/FUNCTIONS.md` | Russian query over English sources | W5 |
| S9 | What happens when two agents query at the same time? *ranked* | `open_plain`/`acquire_lock` in `plain_root.rs` and the admission semaphore in `bins/eliot-search-mcp/src/server.rs` | No lexical overlap | W5 |
| S10 | Which function decides where a retrieval unit ends, and what calls it? | `choose_end` (`layout.rs:85`) and its caller at `layout.rs:50` | Definition and caller | W9, W10 |
| S11 | Why does Exact refuse an empty explicit source selection? | Commit `3afe4155` message ("refuse an empty selection instead of proving absence") and its changed `dto.rs` validators | History | W11 |
| S12 | Read lines 85–100 of `layout.rs` from a `read_ref` emitted by a Search in an earlier, exited process, with Qdrant stopped | The same bytes as that revision, by `line_start/line_end` and by the emitted byte range | Direct Read after exit | W1 |
| S13 | Which `validate` enforces the Prepared object size limit? | `impl ObjectRefDto { fn validate }` in `crates/search-provider-protocol/src/dto.rs` (line 361), distinguished from the other `validate` methods in that file | Duplicate names with owners | W9 |

W7 adds one document collection when it lands: at least three openly licensed papers with text layers, one
scanned (image-only) PDF, one encrypted PDF and one malformed PDF, recorded with SHA-256 in
`qualification/pdf-corpus.md` together with these tasks' expected pages:

| # | Task | Expected evidence | Item |
|---|---|---|---|
| S14 | A question about one paper's method | The page range stating it, cited by page | W7 |
| S15 | Which pages could not be read? | The scanned PDF's pages listed as `PDF_PAGE_NO_TEXT` and the encrypted PDF as `PDF_ENCRYPTED` | W7 |
| S16 | Index the collection including the malformed PDF | The run completes; the malformed file has `PDF_PAGE_LOAD_FAILED` or `PRODUCER_CRASHED`, the others are searchable | W7 |

W3 cases: at least 100,000 files; one file of at least 1 GiB; a one-file edit; a no-op run; two parallel searches
during an Index run; a second MCP process searching during an Index run; an existing format-1 root opened by the
new build with its old refs still readable; an interrupted managed-server start. Each completes correctly. These
sizes are test inputs, not limits.

Direct Read (W1): read known references with Qdrant stopped and after the emitting session/process exits. Test
missing Source/Prepared, binding mismatch, UTF-8/range boundaries and cancellation through actual CLI/MCP.
Emitted references can still name unavailable evidence; Read must report its real missing/corrupt state, not a
new revision or a fabricated quotation. Standalone Read performs no corpus-summary/source-info lookup. Two
overlapping ranges whose complete response fits the real transport take one Read call, return all requested bytes
and omit repeated overlap. Include same-ref targets [0,2), [4,6), [1,5): shared spans cover [0,6) once while every
target remains correlated. No model-size or aggregate-read quota can omit a target.

Exercise real transport paging separately with oversized requested ranges. Preserve the original target set,
exact delivered spans and the usable remainder; consume it and verify that the combined delivery contains every
requested byte. A gap cannot be hidden by later spans. A fitting partial page stays incomplete through the codec;
no serialized clipping or false Complete. Check the actual new navigation/read result shapes through the real
codec. Hard capacity errors and deadlines remain failures/unfinished work, not successful smaller queries. Do not
introduce artificial context caps to make tests pass. Exact scanning keeps its separate coverage contract.

### Cases that distinguish the selected mechanisms

These are later behavior cases, not tests to write before implementation or evidence of runs in this plan update.

| Scenario | Required observation |
|---|---|
| Two-unit source with only one edited unit | Both new-view units remain visible; only that source is replaced; old view remains readable |
| One file contributes more than B high-ranked units; another relevant source follows | First document nominations are source-distinct; short grouped output runs the raw-point saturation probe, so Qdrant's finite group rounds do not end discovery |
| Huge metadata field/author list/heading set; normalized title differs from source spelling | Every name partition resolves its retained catalogue or Prepared field; one card is projected per source, with no copied name authority or fabricated body range |
| Many overlapping collections and an arbitrary large selected union | Point payload stays scalar; selector requests remain bounded; all selected pages continue; candidate membership is exact and IDF stays generation-wide |
| Both query text and selector input span many pages | Fair input/pair/bucket progress; no materialized Cartesian product; full nomination coverage waits for every pair; prefix/rank semantics remain truthful |
| Empty/whole-view/configured-subset scope; unknown selector after a long valid prefix | Empty terminates without query work; proven All skips selector enumeration but keeps lane/view filters; a default subset never widens; unknown tail fails admission |
| Directory src versus src-other; non-UTF8/native-case paths; logical view paths | Prefixes respect native component keys and exact translation proof; untranslatable paths use exact source pages; no scope widening |
| Many continuation pages; all nominations in a full batch were already seen | Continue advances/splits the frontier, preserves emitted prefix, never ends merely because this batch added no unique source |
| All point IDs have one generation prefix; deliberately colliding hash buckets | Buckets use the hash of the full ID; saturated singleton uses ID-keyset Scroll without deeper offset or expanding exclusions |
| Empty file, binary file, scanned PDF | Each remains discoverable by name with processing status and no fabricated excerpt |
| One source in overlapping collections with different relative path/class | Collection and path/class match the same membership; results never cross-match unrelated memberships |
| Meaningful title/name on a source without body text | Semantic name lane reaches its version-bound metadata and returns location/status only |
| Semantic match late inside a unit, with no literal overlap | Displayed verified range contains the relevant passage and Inspect reaches its actual container |
| Relevant relation crosses a query or passage boundary | Byte coverage and retrieval quality are reported separately; any overlap change is explicit in the profile and its work/storage cost |
| One-passage and many-passage units mixed under narrow/wide scope filters | Measure ANN recall against the same profile's exact-vector nominations and record cold/warm latency, build cost and actual index readiness; donor support is not proof of ELIOT quality |
| One line longer than the embedding input; same content at two source identities | Every passage is represented without silent truncation; computation is reused while provenance remains distinct |
| Model replacement and background embedding during Continue | No mixed vector spaces; prior rows stay fixed; new batches report their discovery/coverage semantics |
| Failed subtree scan beside successfully edited sources | Successful changes publish; incomplete observation does not delete unseen members; failures remain visible |
| Two MCPs plus CLI and an idle worker during maintenance | One background owner across idle; no duplicate polling; verified stop does not deadlock on shared-root admission |
| Code graph built before a file edit; Unicode before a reported line | That file's imported relations stay `unbound`; own syntax relations of the new revision are `name_resolved`; line-to-byte conversion uses the retained text |
| A source beyond Tree-sitter's u32 coordinate range; PDF adjacent page end/start; very large Exact literal | Outline gap leaves text usable; synthetic page boundaries never fabricate text evidence; pattern and prefix-table memory stay paged |
| Note cites its own prior revision; unresolved link becomes resolved after target recreation | Self-history adds no independent support; path/view-keyed reverse resolution and affected aggregates update |
| Markdown navigation link versus version-bound note citation; target moved | Navigation resolves the selected view; citation preserves its original revision and note staleness; reverse aggregates update |
| SingleWriter reader overlaps root classification, standalone Retain/Prepare and final publication CAS | Every actual handle uses the selected mode and writer guard; a fresh transaction observes the commit while the old one keeps its view |
| Abandoned unknown remote target after all local reachability retires | Compact local obligation retains ownership/dispatch fence; no old served/pinned evidence is collected early and no unproved remote deletion occurs |
| Lost response, client reconnect, then managed stop/restart; crash before/after obligation marking | Drain request actors before stopping the current verified process; only marked exact obligations plus false-profile complete WAL recovery/readback may settle. No stale delta is committed and no old pin is collected. Stop returns stopped. |
| External endpoint; prevent_unoptimized enabled; failed recovery; deletion returns before physical purge | No automatic external stop or false fence; failed predicates retain the obligation. API absence is not immediate disk erasure. |
| Long reader across repeated edits, then Close | After W3c, bounded read transactions close between pages while `(p,g)` and old evidence remain valid; draft/other-source writes need not retain incidental redb pages. Actual view-dependent cleanup waits for release, without a lifetime ceiling |

## Legacy-test disposition

Delete tests whose only purpose is freezing retired packages, waves, receipts, key rotation, grants or generated
source shapes. Move real data-integrity/range/cancellation/caller behavior with its implementation. Preserve an
old-data reader only for actual user-data access, not because old fixtures require it.

## Result discipline

Record exact commit, OS/target, toolchain, selected dependency versions/features, command and result. PASS, FAIL,
PARTIAL and NOT_RUN mean what they say. Static review and compiler output do not establish runtime correctness.
No broad test matrix, duplicated schema table or receipt generator is needed to record these facts.
