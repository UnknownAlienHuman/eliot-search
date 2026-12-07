<a id="qdrant-on-windows"></a>
# Local Qdrant on Windows — status and update route

## Selected implementation baseline

The bridge uses the Rust SDK API from 1.20 and requires a stable Qdrant server 1.20.0 or later.
The [registry](../audit/ANALYSIS_REGISTRY.md#qdrant-update-2026-11-17) records the Windows execution scope.
[Bridge dependency cut](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#dependency-cut) owns the
SDK/server choice and gRPC endpoint; [root Quickstart](../../QUICKSTART.md) owns executed product commands.

## Baseline product mode

**Platform (D6).** Windows x64 MSVC is the product platform and the only one where this page's process,
storage and identity rules are qualified. Linux compiles in CI only; it is not product-qualified, and Linux
API/source inspection is not Windows execution.

ELIOT connects through the [local bridge](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#local-connection).
**Current implementation:** CLI/MCP ranked operations require an explicit same-host `--qdrant-url`; the operator
starts and owns Qdrant. Current package outputs do not include the Qdrant binary.

**Selected W2 extension, not yet implemented:** package a compatible Qdrant binary and have the `eliot-searchd`
daemon start it on demand when no URL is supplied. An explicit `--qdrant-url` stays operator-owned: connect or
report failure, with no managed-server fallback. Which operations start it, the code points that change and the
process/crate owner are in the [bridge local connection](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#local-connection);
the bytes of `qdrant/endpoint`, `config.yaml`, `owner.json` and the lock order are in the
[root owner](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#managed-qdrant-files); the stop
sequence and `stop-backend` are in the [root owner](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#stop-backend-w2).
This page owns the start algorithm, the identity/ownership proofs and the Windows evidence. No remote fallback or
Qdrant Edge mode is selected.

The previous illustrative ELIOT TOML was not an implemented schema. Do not copy it into production settings.
Configuration fields without consumers remain rejected.

<a id="managed-start-algorithm"></a>
## Managed start algorithm (W2)

New daemon module `bins/eliot-searchd/src/managed_qdrant.rs`; its Win32 calls live in `bins/eliot-searchd/src/win32.rs`
([below](#win32-boundary)). Signature:

```rust
pub(crate) struct ResolvedEndpoint {
    pub url: String,                 // "http://127.0.0.1:<grpc_port>", or the explicit URL unchanged
    pub hosted_by: Option<[u8; 16]>, // server_id of the managed server; None for an explicit URL
    pub api_key: Option<String>,     // explicit URL: published_corpus::api_key(); managed: always None
}
pub(crate) fn resolve(
    root: &PlainRootGuard,           // held for the whole call: exclusive before W3a, shared after
    explicit_url: Option<&str>,
    storage_parent: Option<&Path>,   // the [qdrant] storage_parent setting, see the config recipe
    deadline: Instant,
    cancelled: &AtomicBool,
) -> Result<ResolvedEndpoint, &'static str>  // Err = one code from the table below
```

Call sites (each replaces today's required endpoint): `framed_search.rs:96-97` (one-shot Search,
`QUERY_ENDPOINT_REQUIRED` today), `framed_search/window.rs:73` (window Open, same code) and the publication connect at
`published_corpus.rs:750-752`, whose `PublicationRequest.endpoint` becomes `Option<String>`. The result's `url` and
`api_key` go into `Backend::connect` (`verified_query.rs:326`, `published_corpus.rs:752`), so a managed server never
receives `ELIOT_QDRANT_API_KEY`. `hosted_by` is copied into the publication target rows
([stop fields](../../crates/search-control-redb/FUNCTIONS.md#managed-server-stop-fields)).

Steps:

1. `explicit_url` present: return it with `hosted_by: None`. Nothing under `qdrant/` is read or written.
2. Read `qdrant/endpoint` ([format](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#managed-qdrant-files)).
   Absent: go to step 3. Unparsable, unknown field or other `version`: `BACKEND_START_UNCERTAIN`, change nothing. If
   `state = running`, the [identity proof](#process-identity-and-ownership-proof) holds for the recorded
   `(pid, process_creation)` and the [readiness probe](#readiness-probe) succeeds, return
   `http://127.0.0.1:<grpc_port>`. No lock is taken; this is the path of every call after the first.
3. Lock `qdrant/start.lock` (exclusive `try_lock` polled every 25 ms; if the deadline passes while another client
   holds it, return `BACKEND_STARTING`). Re-read `qdrant/endpoint` and repeat the step 2 check; success releases the
   lock and returns.
4. Classify under the lock:
   - (a) A process of ours is alive: the recorded `(pid, process_creation)` passes I1+I2, or the record has a null
     `pid` and exactly one process passes I1-snapshot+I2. Record its `pid`/`process_creation` if they were null,
     then go to step 9 (wait) without spawning.
   - (b) The record names a process that is gone and the [ownership proof](#process-identity-and-ownership-proof)
     holds: reuse the same `server_id` and storage directory, go to step 5.
   - (c) No `qdrant/endpoint`: new 128-bit `server_id` (OS random), go to step 5 with no storage yet.
   - (d) Something answers the readiness probe on the recorded ports but fails I2: it is foreign. Keep it and never
     kill it. Continue as (b) if the ownership proof holds, otherwise (e).
   - (e) Any proof is uncertain: return `BACKEND_START_UNCERTAIN`, change nothing.
5. Verify the package. Read `components.json` beside `std::env::current_exe()` through `components.rs`
   ([format](../../integrations/eliot-search/README.md#package-components)).
   - It is missing or unparsable, has no `qdrant` entry, `qdrant.exe` is missing, or `qdrant.exe --version` fails,
     exceeds 5 s or reports below 1.20.0: `BACKEND_PACKAGE_INVALID`. The version is the last whitespace-separated
     token of its first stdout line, read as `major.minor.patch`; a pre-release suffix is refused, as
     `Backend::connect` refuses one (backend.rs:113).
   - The file's SHA-256 differs from the entry: `COMPONENT_HASH_MISMATCH`.

   The hash runs once per start, never per call.
6. Storage:
   - The recorded directory is reused when its `owner.json` carries the same `server_id`.
   - Otherwise the parent is `storage_parent` or else `%LOCALAPPDATA%\eliot\q`. If `LOCALAPPDATA` is unset or not
     absolute and no setting is given: `BACKEND_STORAGE_UNAVAILABLE`. Create the parent with `create_dir_all`, then
     `create_dir` `<parent>\<id>`; `AlreadyExists` draws another `<id>`. Then `create_new` its `owner.json` and
     create `s`, `sn`, `tmp`; any other I/O failure is `BACKEND_STORAGE_UNAVAILABLE`.
   - A `storage_parent` given while a record exists whose storage has another parent: `BACKEND_STORAGE_MISMATCH`.
     An existing store is never relocated.
7. Ports: bind `std::net::TcpListener` to `127.0.0.1:0` twice (http, grpc), read both port numbers, then drop the
   listeners.
8. Write `qdrant/config.yaml`, then `qdrant/endpoint` with `state = starting` and null `pid`/`process_creation`.
   **Rotate the log:** if `qdrant/server.log` exists and is at least 4 MiB (default diagnostic budget, not a data
   ceiling), `std::fs::rename` it to `qdrant/server.log.1`, which replaces any previous `.1`. Open `server.log` with
   create+append and record its current length as `log_offset` for step 9. Call `win32::clear_std_inheritance()`
   once per process, then spawn with `std::process::Command`:
   - command: `qdrant.exe --config-path <root>\qdrant\config.yaml`;
   - working directory: the storage `<id>` directory;
   - stdin `Stdio::null()`; stdout and stderr to that `server.log` handle (a `try_clone` for stderr);
   - creation flags: `DETACHED_PROCESS | CREATE_NEW_PROCESS_GROUP | CREATE_BREAKAWAY_FROM_JOB`, set with
     `std::os::windows::process::CommandExt::creation_flags`. If `spawn` fails with `raw_os_error() == Some(5)`
     (a job that forbids breakaway), retry once without `CREATE_BREAKAWAY_FROM_JOB`.

   Std creates its own files and sockets non-inheritable. After the daemon's three standard handles are cleared, the
   child therefore inherits only the handles std passes for its stdio. Rewrite `qdrant/endpoint` at once with
   `pid = child.id()` and `process_creation = win32::creation_of(&child)`, state still `starting`.
9. Wait: run the readiness probe every 100 ms while `child.try_wait()` reports it running (in case 4(a), while
   I1 still holds).
   - **Deadline, process still alive:** return `BACKEND_STARTING` and leave the process running with its
     `starting` record. A long WAL replay finishes in the background, and the next call continues at 4(a).
   - **Process exited, port race:** if the bytes of `server.log` after `log_offset` contain `Address already in use`,
     `os error 10048` or `os error 10013`, the ports were taken between step 7 and the bind. Repeat from step 7 with
     new ports (step 8 rotates and records a new offset), at most 8 spawns per call, never past the deadline.
   - **Process exited otherwise, or after the 8th bind failure:** `BACKEND_START_FAILED`.

   Diagnostics stay in `qdrant/server.log`; protocol errors carry only the code.
10. Marker: `Backend::connect(url, None, ..)`, then `Backend::ensure_server_marker(server_id, ..)`
    ([bridge](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#local-connection)). Rewrite
    `qdrant/endpoint` with `state = running`, release `qdrant/start.lock`, return the endpoint.

| Code | Trigger | State left |
|---|---|---|
| `BACKEND_PACKAGE_INVALID` | step 5: components file, entry, binary or version | nothing written |
| `COMPONENT_HASH_MISMATCH` | step 5: SHA-256 differs | nothing written |
| `BACKEND_STORAGE_UNAVAILABLE` | step 6: no storage parent, or a create/write failure | no record for a new server |
| `BACKEND_STORAGE_MISMATCH` | step 6: setting differs from the recorded store | unchanged |
| `BACKEND_START_UNCERTAIN` | step 2 malformed record; step 4(e); more than one candidate process | unchanged, nothing killed |
| `BACKEND_STARTING` | step 3 lock or step 9 wait reached the deadline while our process is alive | `starting` record, process running |
| `BACKEND_START_FAILED` | step 9: process exited before readiness | `starting` record with the dead pid; next call takes 4(b) |

Each code is returned unchanged:
- **Query path:** through `QueryFailure::Code`; the CLI prints the terminal with a `Failed` outcome carrying the
  code, exit 2 (search_command.rs:93-117), and the MCP returns the code as its error text.
- **Root/publication path:** `{"error":"<CODE>"}` on stderr, exit 2 (`emit_source_error`, native_root_command.rs:86).

The CLI that triggered the start exits as soon as its own work finishes; the detached server keeps running. A host
that ends the client's whole job object also ends the server (when breakaway was refused); the next call starts it
again by this algorithm, reusing the same storage and `server_id`. Every collection ELIOT creates, the marker of step
10 included ([bridge](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#local-connection)), pins and reads
back `optimizer_config.prevent_unoptimized=false`, so a restart replays the whole WAL before serving; ELIOT starts
the server with `cluster.enabled=false`.

<a id="readiness-probe"></a>
**Readiness probe.** It uses `std::net::TcpStream` only; no HTTP client dependency is added.
1. `connect_timeout` to `127.0.0.1:<http_port>` with min(1 s, time left).
2. Set read and write timeouts to the same value.
3. Write exactly `GET /readyz HTTP/1.1\r\nHost: 127.0.0.1\r\nConnection: close\r\n\r\n`.
4. Read until EOF or 4096 bytes.

The server is ready when the response starts with `HTTP/1.1 200` or `HTTP/1.0 200`. A failed probe proves nothing
about ownership.

<a id="process-identity-and-ownership-proof"></a>
## Process identity and ownership proof

**Identity: "this server is ELIOT's for this root."** True when all hold:

| # | Proof | Call (`win32.rs`) |
|---|---|---|
| I1 | A live process matches the record: `inspect(ProcessId { pid, creation })` returns `Alive`. When the record is `starting` with a null `pid` (a crash between spawn and the pid rewrite), use I1-snapshot instead: exactly one process from `processes_named("qdrant.exe")` passes I2 | `OpenProcess`, `GetProcessTimes`, `GetExitCodeProcess`, `CreateToolhelp32Snapshot` |
| I2 | Its full image path equals the recorded `qdrant_exe` (case-insensitive), and its command line contains `--config-path` followed by this root's `qdrant\config.yaml` path (case-insensitive, quotes ignored) | `QueryFullProcessImageNameW`, `NtQueryInformationProcess(ProcessCommandLineInformation)` |
| I3 | Collection `eliot-server-<server_id>` exists. It is checked, and created if missing, when a server is started or adopted (step 10). Afterwards I1 and I2 identify the recorded process, so step 2 does not repeat I3 on every call | bridge `ensure_server_marker` |

I1 and I2 hold from the moment of spawn. A crash between spawn and marker creation therefore does not make ELIOT's
own server look foreign: the next client adopts it through I1 and I2, records its `pid`/`process_creation`, then
creates the missing marker (I3). A process that answers on the recorded port but fails I2 is foreign.

**Ownership: "no process still owns this storage."** Required before reusing a recorded server's storage with new
ports, before declaring a stop complete, and before any retirement:

| # | Proof |
|---|---|
| O1 | `inspect` of the recorded `(pid, process_creation)` returns `Gone`. A null record pid counts as gone only if O2 also holds |
| O2 | `processes_named("qdrant.exe")` contains no process whose command line names this root's `config.yaml` or the storage directory. An `Err(SnapshotUncertain)` (a same-named process that cannot be opened) makes the result uncertain |
| O3 | `std::fs::rename(<id>\s, <id>\s.probe)` and back both succeed. The first rename failing with OS error 5 or 32 means a process holds a file inside: uncertain. If the rename back fails: `BACKEND_START_UNCERTAIN`, and `s.probe` is left in place. A later start that finds `s` absent and `s.probe` present renames it back first. Probe P3 below decides whether O3 stays |

Any uncertainty returns `BACKEND_START_UNCERTAIN`: report, retain, never overlap and never kill by port or PID
alone. A failed readiness probe alone proves nothing.

<a id="win32-boundary"></a>
## Win32 boundary (W2, W8)

Std offers no stable safe API for the following: clearing the inherit flag of the process's own standard handles,
reading another process's creation time, image path or command line, enumerating processes, and terminating a
process by identity. `CommandExt::inherit_handles` and `raw_attribute` are unstable. The workspace denies
`unsafe_code` (Cargo.toml `[workspace.lints.rust]`), and `bins/eliot-searchd/src/entry.rs:3` forbids it. The selected
boundary is exactly one module, nothing else:

- **Lint scope.** `bins/eliot-searchd/src/entry.rs:3` changes from `#![forbid(unsafe_code)]` to
  `#![deny(unsafe_code)]`. `bins/eliot-searchd/src/win32.rs` is `#[cfg(windows)]` and starts with
  `#![expect(unsafe_code, reason = "Win32 process identity and handle inheritance have no stable safe std API")]`.
  Every `unsafe` block carries a `// SAFETY:` comment. No other module or crate gains `unsafe`.
- **Dependency.** In `bins/eliot-searchd/Cargo.toml`, `[target."cfg(windows)".dependencies]`:
  `windows-sys` with the version requirement search-safe-reader's Cargo.toml already declares and `features = ["Win32_Foundation", "Win32_System_Threading",
  "Win32_System_Console", "Win32_System_Diagnostics_ToolHelp", "Wdk_System_Threading"]`. Copy that requirement; never
  write a version here. Every function and constant below exists in the current release.

Its whole safe surface, used by `managed_qdrant.rs` and the W8 `worker.rs`:

```rust
pub(crate) struct ProcessId { pub pid: u32, pub creation: u64 }   // creation: FILETIME as u64, 100 ns since 1601
pub(crate) enum Liveness { Alive { image: PathBuf, command_line: String }, Gone, Uncertain }
pub(crate) fn inspect(id: ProcessId) -> Liveness;
pub(crate) fn creation_of(child: &std::process::Child) -> std::io::Result<u64>;
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) struct SnapshotUncertain;  // the error of processes_named: some same-named process could not be read
pub(crate) fn processes_named(file_name: &str)
    -> Result<Vec<(ProcessId, PathBuf, String)>, SnapshotUncertain>;  // (id, image, command line) of Alive ones
pub(crate) fn clear_std_inheritance() -> std::io::Result<()>;
pub(crate) fn terminate(id: ProcessId, deadline: Instant) -> Result<(), &'static str>;
```

| Function | Exact calls |
|---|---|
| `inspect` | `OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, 0, pid)`. Null with `ERROR_INVALID_PARAMETER` (87): `Gone`; null otherwise (for example `ERROR_ACCESS_DENIED`): `Uncertain`. Then `GetProcessTimes`: a creation time other than `id.creation` means `Gone`. `GetExitCodeProcess` other than `STILL_ACTIVE` (259): `Gone`. Then `QueryFullProcessImageNameW(h, 0, ..)` and the command line through `NtQueryInformationProcess(h, ProcessCommandLineInformation /* 60 */, ..)`. Call it first with length 0: it returns `STATUS_INFO_LENGTH_MISMATCH` (0xC0000004) and the needed length. Call it again with a buffer of that length, which starts with a `UNICODE_STRING` whose `Buffer` points inside it. Any failure here is `Uncertain`. `CloseHandle` on every path |
| `creation_of` | `GetProcessTimes` on `child.as_raw_handle()`; the `Child` handle keeps the pid from being reused |
| `processes_named` | `CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0)`, `Process32FirstW`/`Process32NextW`. For each entry whose `szExeFile` equals `file_name` case-insensitively: open it, read its creation time with `GetProcessTimes`, then `inspect`. `Alive` entries are returned. A `Gone` entry (it exited after the snapshot) is skipped. Any entry that is `Uncertain`, any open that fails with something other than `ERROR_INVALID_PARAMETER`, or a failed snapshot call makes the whole result `Err(SnapshotUncertain)` |
| `clear_std_inheritance` | For `STD_INPUT_HANDLE`, `STD_OUTPUT_HANDLE` and `STD_ERROR_HANDLE`: `GetStdHandle`, skip a null handle or `INVALID_HANDLE_VALUE`, then `SetHandleInformation(h, HANDLE_FLAG_INHERIT, 0)` |
| `terminate` | `OpenProcess(PROCESS_TERMINATE \| PROCESS_SYNCHRONIZE \| PROCESS_QUERY_LIMITED_INFORMATION, 0, pid)`; recheck the creation time (a mismatch means already gone: `Ok`); `TerminateProcess(h, 1)`; `WaitForSingleObject(h, ms until deadline)`. `WAIT_OBJECT_0` is `Ok`; anything else is `BACKEND_STOP_FAILED` |

## Windows evidence required for Qdrant 1.20

For current bridge use, record exact server origin/version/bytes, Rust client version, platform and commands. The
[registry](../audit/ANALYSIS_REGISTRY.md#qdrant-update-2026-11-17) records the executed scope. Before W2's
managed path is merged, run these probes on Windows x64 with the packaged `qdrant.exe` and record each result in the
registry. Each states what its result changes:

| Probe | Exact procedure | Result that changes the design |
|---|---|---|
| P1 spawn and inheritance | Build the daemon. From PowerShell run `eliot-search search --query x --data-root R --daemon D` on a root whose server is stopped, timing it with `Measure-Command`. Then repeat inside `Start-Job { ... }` followed by `Stop-Job`/`Remove-Job` | CLI wall time includes the 120 s budget or any wait for Qdrant: the handle clearing is incomplete, so fix `clear_std_inheritance` before merging. Qdrant dying with the job is recorded as host behavior, with no design change |
| P2 command-line read | Start `qdrant.exe --config-path C:\t\x\config.yaml` as the same non-elevated user; `win32::inspect` must return that exact command line | If `ProcessCommandLineInformation` fails for a same-user process: I2 and O2 drop the command-line part; I2 becomes image path plus storage-held (O3 failing while the process runs); the record must then always carry a pid (no I1-snapshot adoption: a null-pid `starting` record becomes `BACKEND_START_UNCERTAIN`) |
| P3 rename probe | With the server running, run O3 on its `s` directory; stop it with `stop-backend` and run O3 again | Running must fail and stopped must succeed. If the rename succeeds while it runs, delete O3: O1+O2 alone decide ownership |
| P4 config keys | Start the packaged 1.20 binary with a written `config.yaml`; `GET /readyz` on `http_port` returns 200; `Backend::connect` on `grpc_port` succeeds; `server.log` shows no config error | A rejected key is changed in the [config.yaml format](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#managed-qdrant-files), not worked around in code |
| P5 path lengths | A 150-character data root; `LOCALAPPDATA` set to a 100-character directory for a fresh root; then `[qdrant] storage_parent = "C:\q"` | A long-path failure must surface as `BACKEND_START_FAILED` with the OS error in `server.log`, and the setting must then work. Silent success under a broken path is a defect |

The behavioral checks (two clients, foreign server, first build and query, `stop-backend`) are the
[W2 runbook](../implementation/TEST_CUTOVER.md#w2-server-start). Restart/old-view/cleanup/resource cases join their
delivery stages; do not run a broad qualification platform as a prerequisite for writing the first path.

<a id="optional-managed-child-mode"></a>
## On-demand server start

Specified above and selected in [W2](../implementation/README.md#w2); not yet connected. The
[supervisor removal map](../../crates/search-index-qdrant/search-qdrant-supervisor/FUNCTIONS.md) records the old
source boundary; W2 must not revive its leases, receipts or state machines.

## Qdrant Edge

Not selected. The plan keeps the Qdrant server process.

## Updating Qdrant

| Change | Update and check together |
|---|---|
| Server update | Verify the actual server version, schema, publication and a retained search on real data. |
| Rust SDK update | Update the lockfile within the supported SDK range and compile the bridge and its consumers. |
| Schema or retrieval meaning | Physical profile and fresh-generation publication; never relabel old data. |
| Request-only scoring | Query-profile consumer; do not rebuild for k/b alone. |
| Working Windows command | Root Quickstart plus registry revision/platform/limits, after executing it. |

Do not auto-upgrade or reuse an incompatible data directory. Preserve old objects and installed data during
side-by-side evaluation; only the publisher may retire ELIOT's eligible collections.

## Historical 1.19 development artifact

[The recorded September smoke and exact artifact identifiers](https://github.com/UnknownAlienHuman/eliot-search/blob/7ed46f79f07a23f01f75f5e85a96248dc42e280b/docs/runtime/QDRANT_NATIVE_WINDOWS.md#historical-119-development-artifact)
remain historical evidence. They do not establish present 1.20 availability, current-main integration or support.
