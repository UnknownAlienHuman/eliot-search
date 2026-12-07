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

**Acceptance figures of that historical run (pre-measurement proposals for the 9e574180 profile only; they are
not limits or gates for any W program, which record observations as in
[W3 qualification inputs](#w3-qualification-inputs)):**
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
| Old root | the [old-root procedure](#w3a-old-root) below | each line's expected result |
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

<a id="w3a-old-root"></a>
**Old root.** The "previous build" is the main commit your W3a branch starts from, built into its own directory.
Start `C:\t\qdrant\qdrant.exe` yourself (ports 6333/6334) for this case, and use the same explicit URL with both
builds, so the result does not depend on W2:

```powershell
$base = git merge-base HEAD origin/main                     # the main commit the W3a branch starts from
git worktree add --detach 'C:\t\old' $base
cargo build --release --locked -p eliot-search -p eliot-searchd --manifest-path 'C:\t\old\Cargo.toml' --target-dir 'C:\t\old-target'
$oldCli = 'C:\t\old-target\release\eliot-search.exe'; $oldD = 'C:\t\old-target\release\eliot-searchd.exe'
$u = 'http://127.0.0.1:6334'
& $oldCli initialize-data-root --data-root 'C:\t\oldroot' --daemon $oldD                        # exit 0
& $oldCli index 'C:\t\corpus' --qdrant-url $u --data-root 'C:\t\oldroot' --daemon $oldD          # {"operation":"index","state":"refreshed"}
Test-Path 'C:\t\oldroot\writer.lock'                                                             # False
& $cli search --query unit --qdrant-url $u --data-root 'C:\t\oldroot' --daemon $d                # exit 0 with results
Test-Path 'C:\t\oldroot\writer.lock'                                                             # False: readers never create it
& $cli index 'C:\t\corpus' --qdrant-url $u --data-root 'C:\t\oldroot' --daemon $d                # {"operation":"index","state":"refreshed"}
Test-Path 'C:\t\oldroot\writer.lock'                                                             # True
git worktree remove 'C:\t\old'
```

<a id="w5-fill-resume"></a>
## W5 — vector fill resumes after an interrupted Index

Needs W5 without W8 (with W8 present, its runbook's "embedding resumes after worker exit" case replaces this one). The
root `$q\root` has the seed corpus indexed by a build before W5, so the first W5 `index` finds every lexical point
and no vectors. `$cache` is `$q\root\cache\vectors\<profile_id>`. Coverage is the `progress.semantic` object of the
printed search result (`state`, `body.covered`, `body.total`; [protocol](../../crates/search-provider-protocol/FUNCTIONS.md),
[counting](../../crates/search-query/README.md#semantic-coverage)); `Get-Semantic` finds it wherever the terminal
nests it.

```powershell
function Get-Semantic {
  $todo = [System.Collections.Stack]::new()
  $todo.Push((eliot-search search --query "unit" --data-root "$q\root" | ConvertFrom-Json -Depth 64))
  while ($todo.Count) { $o = $todo.Pop()
    if ($o -is [pscustomobject]) { if ($o.PSObject.Properties['semantic']) { return $o.semantic }
      $o.PSObject.Properties.Value | ForEach-Object { $todo.Push($_) } }
    elseif ($o -is [array]) { $o | ForEach-Object { $todo.Push($_) } } } }
$cli = Start-Process eliot-search -ArgumentList @('index', '--data-root', "$q\root") -PassThru -NoNewWindow
do { Start-Sleep -Milliseconds 200 } until ((Get-ChildItem $cache -Filter *.elsvec -ErrorAction SilentlyContinue).Count -gt 0)
$daemon = Get-CimInstance Win32_Process -Filter "ParentProcessId=$($cli.Id) AND Name='eliot-searchd.exe'"
Stop-Process -Id $daemon.ProcessId -Force; Stop-Process -Id $cli.Id -Force -ErrorAction SilentlyContinue
$before = Get-ChildItem $cache -Filter *.elsvec | Select-Object Name, LastWriteTimeUtc
$c1 = Get-Semantic
eliot-search index --data-root "$q\root"
$c2 = Get-Semantic
$after = Get-ChildItem $cache -Filter *.elsvec | Select-Object Name, LastWriteTimeUtc
```

| Check | Expected |
|---|---|
| `$c1` | `body.covered < body.total` (the kill landed during the fill), `state` `lexical_only` or `partial_hybrid`, and the search still returns lexical results |
| The second `index` | exit 0 |
| `$c2` | `body.covered = body.total`, `state` `full_hybrid` |
| `Compare-Object $before $after -Property Name, LastWriteTimeUtc` | only new files, none of `$before` rewritten: the rerun continued from `vector_fill_progress` and the cache instead of recomputing from zero |

The poll watches the cache directory, not a search, so it needs no concurrent reader (W3a). If the fill finished
before the kill (`$c1` already full), repeat with a larger corpus; that is a test-input change, not a pass.

<a id="w8-continuous-freshness"></a>
## W8 — continuous freshness

Needs W3a. With W2 in the tree, use the W2 setup above. Before W2, start `C:\t\qdrant\qdrant.exe` yourself and add
`--qdrant-url http://127.0.0.1:6334` to every command below. Put `[worker]` / `interval_ms = 5000` in `C:\t\w.toml`
and pass `--config-file C:\t\w.toml` on every command. Workers are counted with
`Get-CimInstance Win32_Process -Filter "Name='eliot-searchd.exe'" | Where-Object CommandLine -match '--worker( |$)'`.

| Case | Commands | Expected |
|---|---|---|
| Launch | `index 'C:\t\corpus' ...`, then count workers | exactly 1; `C:\t\root\worker\incarnation` holds 32 hex characters |
| Edit without a command | `$tok = "zebra$(Get-Random)"; Add-Content 'C:\t\corpus\README.md' $tok`, then a search for `$tok` every 5 s for up to 120 s | the token is found without running `index` |
| One loop for many clients | two CLI searches, one `Invoke-McpSearch`, then `watch --interval-ms 2000 ...` for 10 s (Ctrl-C) | still exactly 1 worker; `watch` printed `{"worker":"running",...}` lines and exited 130; the worker is still alive |
| Staleness visible | `search ...` output | its summary contains `"freshness"` with `worker_running` true and a recent `last_completed_unix_ms` |
| No selections, no worker | a fresh initialized root with nothing indexed: one search attempt | no worker process for it |
| Killed worker is replaced | `Stop-Process -Id <worker pid>`, then one search | exactly 1 worker again, with a new `incarnation` |
| Maintenance stops a long batch | `Add-Content 'C:\t\big\f3.txt' x` so the worker reconciles `C:\t\big`, then `collect-objects ...` while it runs | the collection completes within seconds instead of `busy`; 0 workers; `worker\stop` cleared afterwards |
| With W2: stop-backend | same as above with `stop-backend ...`, then one search | `{"result":"stopped",...}` within seconds and 0 workers; the search starts a new worker and the server again |
| Second of W5/W8 only: embedding resumes after worker exit | `Stop-Process -Id <worker pid>` during a vector fill, then one search | a new incarnation; the fill continues from the saved `vector_fill_progress`, not from zero. Run by whichever of W5 and W8 lands second ([W5](README.md#w5), [W8](README.md#w8)) |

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
| S13 | Which `validate` enforces the Prepared object size limit? | `impl ObjectRefDto { fn validate }` in `crates/search-provider-protocol/src/dto.rs` (line 361 at `7ac7bd2e`; 24 methods there are named exactly `validate`), distinguished from the other `validate` methods in that file | Duplicate names with owners | W9 |

W7 adds one document collection, the [PDF corpus](../../qualification/pdf-corpus.md): three CC BY 4.0 papers with
text layers, one scanned (image-only) PDF, one encrypted PDF and one malformed PDF, each with its SHA-256:

| # | Task | Expected evidence | Item |
|---|---|---|---|
| S14 | How does E5 filter the noisy CCPairs before training? *ranked* | `2212.03533v2.pdf` page 3 (consistency-based filter), cited by `page_number` 3 | W7 |
| S15 | Which pages could not be read? | `scanned-mistral-p1-2.pdf` pages 1 and 2 as `pdf_page_no_text`; `encrypted-mistral-p1.pdf` as the source gap `pdf_encrypted` | W7 |
| S16 | Index the collection including the malformed PDF | The run completes; `malformed.pdf` has the source gap `pdf_load_failed` (or `producer_crashed` if PDFium crashes on it); the three papers are searchable | W7 |

W12 adds three tasks over the same root (the `notes` collection holds one note written by S17's steps):

| # | Task | Expected evidence | Item |
|---|---|---|---|
| S17 | Orient in a directory without a guide; return to a note after its cited file changed | `map` of the whole collection and of a guide-less directory; the note's citation `changed`, its original bytes still readable | W12a |
| S18 | Which names does this repository call most? | `map.most_referenced.names` from code relations, with binding labels | W12b (W10) |
| S19 | What changed most recently? | `map.recent_changes`: `7ac7bd2e`, then `7eb16447`, then `c7af75be` | W12b (W11) |

<a id="seed-task-procedure"></a>
### Seed-task procedure

Setup (PowerShell; `$q` is any empty directory; commands as the [CLI recipe](../../bins/eliot-search/FUNCTIONS.md)
defines them, each with `--data-root $q\root`, written once here as `$r`):

```powershell
git clone --no-checkout --no-tags https://github.com/UnknownAlienHuman/eliot-search $q\repo
git -C $q\repo checkout --detach 7ac7bd2e
git -C $q\repo for-each-ref --format='%(refname)' refs/heads refs/remotes | ForEach-Object { git -C $q\repo update-ref -d $_ }
Remove-Item $q\repo\docs\implementation\TEST_CUTOVER.md; Remove-Item -Recurse $q\repo\docs\audit
eliot-search initialize-data-root $r
eliot-search collection add eliot $q\repo $r
eliot-search history add eliot $q\repo $r          # W11
eliot-search collection add papers $q\papers $r    # W7, after the corpus check in qualification/pdf-corpus.md
eliot-search collection add notes $q\notes $r      # W12a; $q\notes starts empty, S17 writes the note
eliot-search index $r
```

The deleted files are working-tree deletions only, so the repository's history (S11) is intact. Deleting every
branch and remote ref leaves only the detached `HEAD`, so history is exactly the ancestors of `7ac7bd2e`. Line numbers and
counts below are those of the corpus commit `7ac7bd2e` (check with `git show 7ac7bd2e:<path>`), not of today's
tree. `--documents` and `--collection` arrive with W4: a program that lands before W4 runs its tasks without those
flags on a root that holds only the corpus the task needs (one root for the repository, a separate root for the
papers). Each task below is
one CLI run per step; the MCP tools with the same names take the same fields. A step's output is checked by
reading it, not by a script that searches for the expected answer.

| # | Steps | Passes when |
|---|---|---|
| S4 | `search --query "Where is text split into chunks?" --documents --collection eliot` | `crates/search-prep/search-unitizer/src/layout.rs` is among the first five documents |
| S6 | `inspect --scope --collection eliot --include guides`, then `read` of the guide entry it lists | The guide candidates include `README.md` and the Vision section of `docs/architecture/README.md`; the read text states the purpose |
| S8 | `search --query "Как устроена публикация индекса?" --documents --collection eliot` | `published_corpus.rs` or `search-publication/FUNCTIONS.md` is among the first five documents |
| S10 | `inspect --path crates/search-prep/search-unitizer/src/layout.rs --collection eliot --include outline`, then `follow --ref <its read_ref> --range <choose_end def range> --relation call --direction in` | The outline lists `choose_end` at line 85; Follow returns the call at line 50 with `binding: "name_resolved"` |
| S11 | `search --query "refuse an empty selection"`, then `follow --commit <the commit's ref> --direction out` | Commit `3afe4155` is found and its message quoted; Follow lists `crates/search-provider-protocol/src/dto.rs` with a Read target |
| S13 | `inspect --path crates/search-provider-protocol/src/dto.rs --collection eliot --include outline` | At `7ac7bd2e` the outline has 24 `definition` entries named exactly `validate` (the file has 35 functions whose name begins with `validate`), each with `owner.type`; the one with `line_start` 361 has `owner.type` `ObjectRefDto` |
| S14 | `search --query "How does E5 filter the noisy CCPairs before training?" --documents --collection papers`, then `read` of the hit | `2212.03533v2.pdf` is among the first five; the citation carries page 3 |
| S15 | `inspect --path scanned-mistral-p1-2.pdf --collection papers` and the same for `encrypted-mistral-p1.pdf` | `preparation.pages.gaps` lists pages 1 and 2 with `pdf_page_no_text`; the encrypted file has `preparation.gap` `pdf_encrypted` |
| S16 | `index $r` exit status and the `malformed.pdf` source state from `inspect --path malformed.pdf --collection papers` | Exit 0; `preparation.gap` is `pdf_load_failed` or `producer_crashed`; S14 still passes |
| S17 | (1) `inspect --path crates/search-prep/search-unitizer/src/layout.rs --collection eliot --include outline`; take the `choose_end` entry's `read` (`read_ref`, `start`, `end`). (2) Write `$q\notes\layout.md`: a heading, one sentence, and an `eliot-citations` block with `{"eliot_citations": 1}` and one record `{"path": "crates/search-prep/search-unitizer/src/layout.rs", "read_ref": <it>, "start": <it>, "end": <it>}`. (3) `index $r`; `inspect --path layout.md --collection notes`. (4) `Add-Content $q\repo\crates\search-prep\search-unitizer\src\layout.rs '// edit'`; `index $r`; `inspect --path layout.md --collection notes`; `read <read_ref> --range <start> <end>`. (5) `inspect --scope --collection eliot --include map`, and the same with `--path-prefix crates/search-prep/search-unitizer/src` | (3) the citation's `status` is `unchanged`; (4) it is `changed`, and the read returns the same bytes as step 1's range (the original revision); (5) whole collection: `entry_guides` has `README.md`, `responsibility_cues` has `crates/search-prep` with both its `README.md` and `AGENTS.md` cues, `most_referenced.files` is non-empty; guide-less directory: `entry_guides` empty with a `GUIDE_NONE` gap, and the other parts still answer. The first `most_referenced.files` entry's `incoming` equals the number of `link`, `citation` and `import` results of `follow` on that target with `--direction in`, paged to the end |
| S18 | `inspect --scope --collection eliot --include map` on a build with W10 | `most_referenced.names` is non-empty; each entry has `by_kind` and `labels` (at least `name_resolved`); `coverage.producers` lists a `tree-sitter-tags@` value. On a W12a build without W10 the same call has a `coverage.missing` entry for `most_referenced.names` with `PRODUCER_UNAVAILABLE` |
| S19 | `inspect --scope --collection eliot --include map` on a build with W11 | `recent_changes` starts `7ac7bd2e`, `7eb16447`, `c7af75be`, each with its subject and a `read` of its commit record |

Record each run under [result discipline](#result-discipline).

W3 cases: at least 100,000 files; one file of at least 1 GiB; a one-file edit; a no-op run; two parallel searches
during an Index run; a second MCP process searching during an Index run; an existing format-1 root opened by the
new build with its old refs still readable; an interrupted managed-server start. Each completes correctly. These
sizes are test inputs, not limits. The inputs and the measurement are below.

<a id="w3-qualification-inputs"></a>
#### W3 qualification inputs

All inputs are generated deterministically outside the data root. `$Base` is any empty directory on a local NTFS
volume, for example `$Base = 'D:\eliot-w3'`. The small input of each pair gives the comparison for the
working-set observation.

```powershell
# Trees: 10,000 and 100,000 small UTF-8 files, 1,000 per directory, each with a unique marker.
foreach ($count in 10000, 100000) {
  $root = Join-Path $Base "tree$count"
  foreach ($d in 0..($count / 1000 - 1)) {
    $dir = Join-Path $root ('d{0:D3}' -f $d)
    New-Item -ItemType Directory -Force $dir | Out-Null
    foreach ($f in 0..999) {
      $n = $d * 1000 + $f
      [IO.File]::WriteAllText((Join-Path $dir ('f{0:D6}.txt' -f $n)),
        "file $n marker w3-tree-$n`nsecond line of file $n`n", [Text.UTF8Encoding]::new($false))
    }
  }
}
# Large files: 128 MiB and 1 GiB of 32-byte ASCII lines; block b, line l reads "b0000-l00000 w3-large-file-xxxx".
foreach ($blocks in 128, 1024) {
  $big = Join-Path $Base "big$blocks"
  New-Item -ItemType Directory -Force $big | Out-Null
  $out = [IO.File]::Create((Join-Path $big "w3-$($blocks)mib.txt"))
  try {
    $sb = [Text.StringBuilder]::new(1MB)
    foreach ($b in 0..($blocks - 1)) {
      [void]$sb.Clear()
      foreach ($l in 0..32767) { [void]$sb.AppendFormat('b{0:D4}-l{1:D5} w3-large-file-xxxx', $b, $l).Append("`n") }
      $bytes = [Text.Encoding]::ASCII.GetBytes($sb.ToString())
      $out.Write($bytes, 0, $bytes.Length)
    }
  } finally { $out.Dispose() }
}
```

Each large file is exactly `blocks x 1 MiB` of 32-byte lines. In the 1 GiB file the last line
`b1023-l32767 w3-large-file-xxxx` starts at byte 1,073,741,792 and is line 33,554,432; the steps below use these
values.

**Working-set observation.** Start each Index or Search through the CLI and sample its daemon child until it
exits. `PeakWorkingSet64` is the OS's lifetime peak for the process, so the last sample before exit is the
recorded value:

```powershell
function Get-DaemonChild($cli) {        # the eliot-searchd child of a running eliot-search process
  Get-CimInstance Win32_Process -Filter "ParentProcessId=$($cli.Id) AND Name='eliot-searchd.exe'" |
    ForEach-Object { Get-Process -Id $_.ProcessId -ErrorAction SilentlyContinue }
}
function Start-Cli([string[]]$ArgumentList) {   # values must not contain spaces
  $cli = Start-Process eliot-search -ArgumentList $ArgumentList -PassThru -NoNewWindow
  $null = $cli.Handle                   # keeps the handle so ExitCode is available after exit
  $cli
}
function Measure-DaemonPeak([string[]]$ArgumentList) {
  $cli = Start-Cli $ArgumentList
  $peak = 0
  while (-not $cli.HasExited) {
    Get-DaemonChild $cli | ForEach-Object { $peak = [Math]::Max($peak, $_.PeakWorkingSet64) }
    Start-Sleep -Milliseconds 200
  }
  "eliot-searchd peak working set: {0:N0} bytes, exit {1}" -f $peak, $cli.ExitCode
}
# for example:
Measure-DaemonPeak @('index', "$Base\tree100000", '--data-root', $RTree, '--qdrant-url', $Q)
```

Record both values of each pair (10,000/100,000 files; 128 MiB/1 GiB) with the result. They are observations,
not gates. The run passes when every case completes correctly. A peak that grows with input size points at a
corpus- or object-sized buffer, which the W3b design forbids; report it as a defect with the two numbers.

<a id="w3b-runbook"></a>
#### W3b runbook

Common values: `$Q = 'http://127.0.0.1:6334'` (gRPC, as `--qdrant-url`), `$Rest = 'http://127.0.0.1:6333'`, and
one fresh data root per input, created with `eliot-search initialize-data-root --data-root $R`. Every `index`
prints exactly `{"operation":"index","state":"refreshed"}`.

1. **Index and search the large inputs.**

   ```powershell
   eliot-search index "$Base\tree100000" --data-root $RTree --qdrant-url $Q
   eliot-search search --query "w3-tree-99999" --limit 5 --source-info --data-root $RTree --qdrant-url $Q
   eliot-search index "$Base\big1024" --data-root $RBig --qdrant-url $Q
   ```

   The search's first item names `...\d099\f099999.txt` in its source info.

2. **Read back the end of the 1 GiB file.** Without W1 there are three reads: decoded Exact, raw Exact and session expansion.

   ```powershell
   eliot-search exact --decoded-utf8 --literal "b1023-l32767" --limit 1 --data-root $RBig
   eliot-search exact --raw --literal "b1023-l32767" --limit 1 --data-root $RBig
   ```

   Each prints one terminal whose result has `scan_complete: true` and one match item. The decoded match has
   `source_start: 1073741792`, `source_end: 1073741804`, `line: 33554432` and `text: "b1023-l32767"`. The raw
   match has `start: 1073741792`, `end: 1073741804`, `line: 33554432` and `bytes_ascii: "b1023-l32767"`. Then
   expand the decoded hit through a session:

   ```powershell
   @'
   {"type":"open","request_id":1,"remaining_ms":110000,"query":{"mode":"decoded_utf8","request":{"literal":"b1023-l32767","source_ids":null,"limit":1}}}
   {"type":"expand","request_id":2,"remaining_ms":100000,"window_id":1,"item_index":0,"before_bytes":64,"after_bytes":32}
   {"type":"close","request_id":3}
   '@ | eliot-search session --data-root $RBig
   ```

   The second reply is `"status":"expanded"`. Its `before` range is `[1073741728, 1073741792)` with
   `content.text` = `"b1023-l32765 w3-large-file-xxxx\nb1023-l32766 w3-large-file-xxxx\n"`. Its `after` range
   starts at 1073741804 and ends at the file end 1073741824 with text `" w3-large-file-xxxx\n"`.

   With W1 landed, Read the same bytes through the `r1:` ref built from that match's `prepared`
   (`r1:{version}:{bytes}:{digest}`):

   ```powershell
   eliot-search read $Ref --range 1073741792 1073741804 --lines 33554432 33554432 --data-root $RBig
   ```

   Both targets are `complete`. The byte target's text is `b1023-l32767`; the line target covers
   `[1073741792, 1073741824)`, text `b1023-l32767 w3-large-file-xxxx\n`.

3. **Archive round trip and collection on the large root.**

   ```powershell
   eliot-search archive-export --archive-path "$Base\archive-big" --data-root $RBig
   eliot-search archive-import --archive-path "$Base\archive-big" --data-root "$Base\imported-big" --qdrant-url $Q
   eliot-search exact --decoded-utf8 --literal "b1023-l32767" --limit 1 --data-root "$Base\imported-big"
   eliot-search collect-objects --data-root $RBig
   eliot-search collect-objects --data-root $RBig
   eliot-search exact --decoded-utf8 --literal "b1023-l32767" --limit 1 --data-root $RBig
   ```

   - Export prints `{"operation":"archive-export","state":"complete","generation":G,"control_bytes":B,"objects":O}`.
     `O` counts every copied file, nodes and segments included, and `archive.header` has `"version": 2` with
     `"object_formats": [2]`.
   - Import prints `"operation":"archive-import","state":"complete"` with `"source_count":1`, and Exact on the
     imported root prints the same match as step 2.
   - Each collect prints `{"operation":"collect-objects","state":"collected","marked":M,"verified":M,...}`. The
     second run has `"deleted":0` and the same `M` as the first. "Nothing reachable is deleted" is shown by the
     final Exact printing the same match and by a second export reporting the same `O`.

4. **Format 1 root from the previous build.**

   ```powershell
   git worktree add "$Base\prev" (git merge-base origin/main HEAD)    # run in the W3b checkout
   cargo build --release --manifest-path "$Base\prev\Cargo.toml"
   $Prev = "$Base\prev\target\release"
   & "$Prev\eliot-search.exe" initialize-data-root --data-root $RV1 --daemon "$Prev\eliot-searchd.exe"
   & "$Prev\eliot-search.exe" index "$Base\tree10000" --data-root $RV1 --qdrant-url $Q --daemon "$Prev\eliot-searchd.exe"
   & "$Prev\eliot-search.exe" exact --decoded-utf8 --literal "w3-tree-1234" --limit 1 --data-root $RV1 --daemon "$Prev\eliot-searchd.exe" > "$Base\v1-exact.json"
   ```

   With the new build on the same `$RV1`, `exact` for `w3-tree-1234` prints a match with the same `source`,
   `prepared`, `source_start` and `source_end` as `v1-exact.json`, and a search for `w3-tree-1234` returns
   `f001234.txt`. An archive export writes `"version": 1` with `"object_format": 1`, its import succeeds, and
   collect-objects followed by that Exact still prints the same match. Then index one edited file in
   `tree10000`: its new Source and Prepared objects are format 2, and the Exact for an unedited file is
   unchanged.

<a id="w3c-runbook"></a>
#### W3c runbook

Uses `$RTree` from the W3b runbook, or a root built the same way from `tree10000`, indexed once by the W3c build
so that its current generation has the `validity1` profile. The current collection is the `eliot_*` collection
with the highest `_g<number>` that `Invoke-RestMethod "$Rest/collections"` lists; `$C` below is its name (recompute it after a rerun). Point counts use Qdrant's
REST count:

```powershell
function Count-Points($filter) {
  (Invoke-RestMethod -Method Post "$Rest/collections/$C/points/count" -ContentType 'application/json' `
    -Body (@{ filter = $filter; exact = $true } | ConvertTo-Json -Depth 8)).result.count
}
$born   = @{ must = @(@{ key = 'valid_from'; range = @{ gte = 1 } }) }
$closed = @{ must_not = @(@{ is_empty = @{ key = 'valid_to' } }) }
```

A closed point is deleted by the cleanup step right after its commit whenever no older view is locked, which is
the case in steps 1 and 2. Observe effects by comparing point-ID sets, not by counting closed points:

```powershell
function Save-Points($path) {           # every point ID with its source_key and validity
  $offset = $null; $rows = @()
  do {
    $body = @{ limit = 10000; with_payload = @('source_key', 'valid_from', 'valid_to'); with_vector = $false }
    if ($offset) { $body.offset = $offset }
    $page = (Invoke-RestMethod -Method Post "$Rest/collections/$C/points/scroll" -ContentType 'application/json' `
      -Body ($body | ConvertTo-Json -Depth 6)).result
    $rows += $page.points | ForEach-Object { [pscustomobject]@{ id = $_.id; key = $_.payload.source_key;
      from = $_.payload.valid_from; to = $_.payload.valid_to } }
    $offset = $page.next_page_offset
  } while ($offset)
  $rows | Export-Csv $path -NoTypeInformation
}
```

1. **One-file edit.** `Save-Points before.csv`. Append `"edited marker w3-edit-1234"` to
   `tree100000\d001\f001234.txt`, run `eliot-search index "$Base\tree100000" --data-root $RTree --qdrant-url $Q`,
   then `Save-Points after.csv`. Each tree file is one unit, so `Compare-Object` on the `id` columns shows exactly
   one ID only in `before` and one only in `after`. Both rows have the same `key`; the new row has `from` >= 1 and
   no `to`. `Count-Points $born` rose by 1, and a search for `w3-edit-1234` returns `f001234.txt`. Since nothing
   else changed, only that source's insert and close pages were dispatched. A second `index` with no edit leaves
   `Save-Points` output identical.
2. **No mixed view after a kill during dispatch.** Append `"bulk marker w3-bulk"` to all 1,000 files in
   `tree100000\d042`. Then, with the helpers from the working-set script:

   ```powershell
   $before = Count-Points $born
   $cli = Start-Cli @('index', "$Base\tree100000", '--data-root', $RTree, '--qdrant-url', $Q)
   while (-not $cli.HasExited -and (Count-Points $born) -le $before) { Start-Sleep -Milliseconds 100 }
   if (-not $cli.HasExited) { Get-DaemonChild $cli | Stop-Process -Force }
   ```

   Then:
   - Before any rerun, `search --query "w3-bulk"` returns no item: the inserted points have `valid_from = h`,
     and the committed view `g` filters them out.
   - Rerun `index`. It prints `refreshed`, and `search --query "w3-bulk" --limit 64` returns d042 files only. Record
     which restart action ran, by whether `$Rest/collections` lists the same collection (the delta resumed and
     committed `h`) or a new `eliot_*_g<p+1>` collection (in-flight dispatch, so a fresh complete build; the old
     collection stays until cleanup proves its writers gone). Either passes.
   - After the rerun, the open points of the current collection (`Count-Points @{ must = @(@{ is_empty = @{ key =
     'valid_to' } }) }`) number exactly 100,000, one per file.
   - If `index` printed `refreshed` before the kill landed (the delta committed first), repeat with two more
     directories edited, so dispatch lasts longer.
3. **An old window still resolves (needs W3a).** Start `eliot-search session --data-root $RTree --qdrant-url $Q`
   as a `System.Diagnostics.Process` with redirected stdin/stdout. Send
   `{"type":"open","request_id":1,"remaining_ms":110000,"query":{"mode":"search","request":{"query":"w3-tree-5678","limit":1}}}`
   and read the page reply, whose item 0 is `f005678.txt`. While that session stays open, append a line to
   `f005678.txt` and run `index` in another shell (it succeeds because W3a shares the root). Then send
   `{"type":"expand","request_id":2,"remaining_ms":100000,"window_id":1,"item_index":0,"before_bytes":0,"after_bytes":64}`.
   The reply is `"status":"expanded"` with the old file's text (no appended line), then
   `{"type":"close","request_id":3}`. A new search for the appended text finds the edited file.

<a id="s12-procedure"></a>
**S12 procedure (W1).** Placeholders: `<REPO>` this repository, `<CORPUS>` and `<ROOT>` new directories,
`<BIN>` = `.\target\release`, `<QDRANT_EXE>`, `<QDRANT_CONFIG>`, `<QDRANT_URL>` (gRPC) and `<QDRANT_HTTP>` an
operator-owned Qdrant ([operator storage](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#operator-qdrant-storage)).
After W2, omit `--qdrant-url` and the `Start-Process`/`Stop-Process` lines and stop the server with
`<BIN>\eliot-search.exe stop-backend --data-root <ROOT>`.

```powershell
cargo build --release --locked -p eliot-search -p eliot-searchd -p eliot-search-mcp --bins
git -C <REPO> worktree add --detach <CORPUS> 7ac7bd2e
Set-Content -Path <CORPUS>\.ignore -Value "docs/implementation/TEST_CUTOVER.md", "docs/audit/"
<BIN>\eliot-search.exe initialize-data-root --data-root <ROOT> --daemon <BIN>\eliot-searchd.exe
$qdrant = Start-Process <QDRANT_EXE> -ArgumentList '--config-path', '<QDRANT_CONFIG>', '--disable-telemetry' -PassThru
<BIN>\eliot-search.exe index <CORPUS> --data-root <ROOT> --qdrant-url <QDRANT_URL> --daemon <BIN>\eliot-searchd.exe
<BIN>\eliot-search.exe search --query "choose_end" --limit 10 --source-info --data-root <ROOT> --qdrant-url <QDRANT_URL> --daemon <BIN>\eliot-searchd.exe > search.json
Stop-Process -Id $qdrant.Id
Invoke-WebRequest <QDRANT_HTTP>/readyz
<BIN>\eliot-search.exe read <REF> --lines 85 100 --data-root <ROOT> --daemon <BIN>\eliot-searchd.exe
<BIN>\eliot-search.exe read <REF> --range <START> <END> --data-root <ROOT> --daemon <BIN>\eliot-searchd.exe
```

The `.ignore` file is honored by the Index walk (`standard_filters(true)`, `require_git(false)` in
[native_root_command.rs](../../bins/eliot-searchd/src/native_root_command.rs)); at `7ac7bd2e` only `layout.rs` contains
`choose_end`. `<REF>`, `<START>`, `<END>` are the `read_ref` and `excerpt.start`/`excerpt.end` of a `search.json` item
whose `source_info.saved_path_hint` ends with `crates\search-prep\search-unitizer\src\layout.rs`; the Search process
has exited when its command returns. Expected: `readyz` fails (Qdrant is down); each `read` exits 0 with one header
whose `read_ref` is `<REF>` and one `complete` target. The line read's span has `line_start: 85`, `line_end: 100` and
`text` equal to the bytes of `<CORPUS>\crates\search-prep\search-unitizer\src\layout.rs` from the start of line 85
through the end of line 100 including its terminator (compare with `[IO.File]::ReadAllBytes`; the checkout may use
CRLF). The byte read's span text equals that file's bytes `[<START>, <END>)` and the Search item's `excerpt.text`.
Then start `<BIN>\eliot-search-mcp.exe --data-root <ROOT> --qdrant-url <QDRANT_URL>` from an MCP host (before W2 the
flag is required; Read never contacts it) and call `eliot_read` with
`{"targets": [{"read_ref": "<REF>", "line_start": 85, "line_end": 100}, {"read_ref": "<REF>", "start": <START>, "end": <END>}]}`:
both targets are `complete` against one header whose spans hold the same bytes.

<a id="w1-read-cases"></a>
**W1 cases**, on the S12 root with Qdrant stopped, through the CLI unless MCP is named:

| Case | Expected |
|---|---|
| Same-ref targets `[0,2)`, `[4,6)`, `[1,5)` in one call | One header, one span `[0,6)`, three `complete` outcomes with their own ranges; exit 0 |
| `<REF>` with the last digest character changed (valid shape, absent object) beside a valid target | That target `unavailable` with `PREPARED_OBJECT_MISSING`, the other `complete`; exit 3 |
| `--range 5 3`; `--range 0 <length + 1>`; a byte offset inside `—` in `docs/implementation/README.md`; `--lines 0 1`; `--lines 1 <line count + 1>`; `--range 7 7` | `READ_RANGE_REVERSED`; `READ_RANGE_OUT_OF_BOUNDS`; `READ_RANGE_NOT_UTF8_BOUNDARY`; `READ_LINE_OUT_OF_BOUNDS`; `READ_LINE_OUT_OF_BOUNDS`; `complete` with `start = end = 7` and no span; exit 3 when any target is invalid |
| `r2:1:2048:<hex>`; `r1:01:2048:<hex>`; MCP `{"targets": []}`; MCP target with `start` only | `READ_REF_UNSUPPORTED_VERSION`; `READ_REF_MALFORMED`; `READ_TARGET_EMPTY`; `READ_TARGET_FORM`; exit 2 / MCP error reply; no daemon process is started |
| One byte of the Prepared object's file under the root's object directory changed | `Failed` with `OBJECT_INTEGRITY_FAILURE`; exit 2 |
| A copy of a real Prepared object with one saved-text byte changed, stored under the name `object_name` gives for its new BLAKE3 (`b3sum`) and length, read by its new ref | `Failed` with `READ_BINDING_MISMATCH`; exit 2 |
| A directory with two generated 5 MiB UTF-8 files, indexed into a second root; both read whole in one call | First target `complete`, second `partial` with `next = {target_index: 1, start, end}`; exit 3. Resubmitting `{read_ref, start, end}` from `next` completes it, and the concatenated text equals the file's bytes |
| `read` while an `index` holds the root | `Failed` with `ROOT_BUSY`; exit 2 |
| Ctrl-C during the two-file read | Exit 130; no stdout |
| `layout.rs` edited in `<CORPUS>` and indexed again; then `<REF>` read | The old bytes, unchanged |
| Any Read terminal | No `summary`, no `source_info` |

No model-size or aggregate-read quota can omit a target, and no serialized JSON or text is clipped. Exact scanning
keeps its separate coverage contract.

<a id="w3d-procedure"></a>
**W3d procedure**, on the S12 root with Qdrant running (`<S>` = `--data-root <ROOT> --qdrant-url <QDRANT_URL> --daemon <BIN>\eliot-searchd.exe`;
after W2 without `--qdrant-url`):

```powershell
<BIN>\eliot-search.exe index <S>
-join (1..20000 | ForEach-Object { "where is choose_end called " }) | Set-Content big-query.txt
<BIN>\eliot-search.exe search --query-file big-query.txt --limit 100 --timeout-ms 600000 <S>
@'
{"type":"open","request_id":1,"remaining_ms":600000,"page_size":50,"query":{"mode":"search","request":{"query":"fn"}}}
{"type":"continue","request_id":2,"remaining_ms":600000,"window_id":1,"page_size":50}
{"type":"continue","request_id":3,"remaining_ms":600000,"window_id":1,"page_size":50}
{"type":"close","request_id":4}
'@ | <BIN>\eliot-search.exe session <S>
<BIN>\eliot-search.exe exact --decoded-utf8 --literal-file <CORPUS>\crates\search-prep\search-unitizer\src\layout.rs --data-root <ROOT> --daemon <BIN>\eliot-searchd.exe
Get-ChildItem $env:LOCALAPPDATA\eliot\spool\q-*.redb
```

| Step | Expected |
|---|---|
| `index` with the W3d build | Completes; the S12 generation had no `bucket1`, so this run builds a new complete generation whose profile includes it ([rule](../../crates/search-query/search-continuation/FUNCTIONS.md#candidate-filter)); before it, a session on the old generation stops after its root batches with `frontier: "exhausted"` |
| 540 KB query file, `--limit 100`, 600 s deadline | Exit 0; `progress.query.input_eof` true and `windows_nominated` >= 2; contiguous ranks from 1; no `QUERY_FRAME_TOO_LARGE`/`QUERY_DURATION_INVALID` |
| Session Open + two Continue of 50 | Pages with `start_index` 0, 50, 100 and `next_index` 50, 100, 150 while `has_more`; no point id appears twice across pages; `progress.frontier` is `pending` until `has_more` is false |
| Whole `layout.rs` as a DecodedUtf8 literal (more than 4096 bytes) | `found_matches` >= 1 including that file; scan complete |
| Spool listing after the session ended, and after a session killed with `Stop-Process` while open | No `q-*.redb` remains |
| MCP `eliot_search` `{"query": "fn", "limit": 100}` and `eliot_window_open` with `page_size` 100 | 100 items each; no `limit`/`page_size` maximum error |

<a id="w4-procedure"></a>
**W4 procedure.** Before indexing, add `<CORPUS>\empty-probe.txt` (zero bytes) and `<CORPUS>\binary-probe.bin` (the
bytes 0–255), then:

```powershell
<BIN>\eliot-search.exe collection add eliot <CORPUS> --data-root <ROOT> --daemon <BIN>\eliot-searchd.exe
<BIN>\eliot-search.exe collection add docs <CORPUS>\docs --data-root <ROOT> --daemon <BIN>\eliot-searchd.exe
<BIN>\eliot-search.exe index <S>
<BIN>\eliot-search.exe search --query "framed_search.rs" --limit 5 <S>
<BIN>\eliot-search.exe search --query "empty-probe.txt" --limit 5 <S>
<BIN>\eliot-search.exe search --query "binary-probe.bin" --limit 5 <S>
<BIN>\eliot-search.exe search --query "publication" --documents --limit 10 <S>
<BIN>\eliot-search.exe search --query "publication" --collection docs --path-prefix architecture/ --limit 10 <S>
<BIN>\eliot-search.exe search --query "publication" --collection nosuch --limit 10 <S>
```

| Step | Expected |
|---|---|
| `framed_search.rs` (S7) | Rank 1 is a `source_location` with `signals: ["catalogue_path"]` and membership `{collection: "eliot", path: "bins/eliot-searchd/src/framed_search.rs"}`; `framed_search/window.rs` is not before it |
| `empty-probe.txt`, `binary-probe.bin` | A `source_location` with `status` `empty`, respectively `unsupported`; no excerpt or `read_ref` |
| `--documents` | One item per source (no `source_id` repeats) and at least five distinct sources in the first 10 |
| `--collection docs --path-prefix architecture/` | Every item's membership is in `docs` with a path under `architecture/`; a file also in `eliot` reports only its `docs` membership |
| `--collection nosuch` | `Failed` with `SCOPE_COLLECTION_UNKNOWN`; exit 2 |
| MCP `eliot_search` with `"scope": {"collections": []}` | Complete empty result, `progress.frontier` `exhausted`, `nomination` `complete` |
| A session Open with `"scope": {"collections": {"staged": true}}` and 3 `input` chunks naming `docs`, `eliot`, `nosuch` | `Failed` with `SCOPE_COLLECTION_UNKNOWN` before any item (the unknown tail fails admission) |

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
| Code graph built before a file edit that inserts lines above a function; Unicode before a reported line | Imported facts whose anchor moved are `unbound`, facts above the edit stay `graph_resolved`; own syntax relations of the new revision are `name_resolved`; line-to-byte conversion uses the retained text |
| A host killed during an in-process tree-sitter/ONNX run, then the same input crashing the producer twice | The first stale row is one strike and the input runs again; the second makes it `crashed`: text stays searchable (tree-sitter) or vectors stay missing with the cause (ONNX); `prepare-source --retry` runs it again |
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
