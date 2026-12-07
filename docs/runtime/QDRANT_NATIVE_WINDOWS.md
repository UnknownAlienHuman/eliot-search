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

`managed_qdrant::resolve(root_guard, explicit_url, deadline, cancel)` in the daemon, called with the root lock
held (exclusive before W3a, shared after) and before every `Backend::connect`:

1. `explicit_url` present: return it; no managed file is read or written.
2. Read `qdrant/endpoint`. If `state = running` and the [identity proof](#process-identity-and-ownership-proof)
   plus `GET /readyz` on `http_port` succeed, return `http://127.0.0.1:<grpc_port>` (no lock taken; this is the
   normal path for every call after the first).
3. Take `qdrant/start.lock` (nonblocking, polled until the deadline); re-read `qdrant/endpoint` and repeat step 2.
   A concurrent client that won the lock has usually finished, and this client joins its server.
4. Classify under the lock. (a) A recorded or command-line-identified process of ours is alive: wait for
   `readyz` up to the deadline, then continue at step 9. (b) The record names a process that is gone and the
   [ownership proof](#process-identity-and-ownership-proof) shows no process owns the storage: reuse the same
   `server_id` and storage, choose new ports. (c) No record: new `server_id` and new storage directory. (d) Anything
   answers on the recorded ports without passing the identity proof: it is foreign; keep it, never kill it, choose
   new ports. (e) The ownership proof is uncertain: stop with `BACKEND_START_UNCERTAIN`, change nothing.
5. Verify the package: `components.json` beside `eliot-searchd.exe` lists `qdrant.exe` with its SHA-256 and
   version; hash the file (once per start, not per call), run `qdrant.exe --version` with a 5 s bound and require
   version 1.20.0 or later. Mismatch: `BACKEND_PACKAGE_INVALID`.
6. Storage: reuse the recorded directory when its `owner.json` carries the same `server_id`; otherwise
   `create_dir` a new `%LOCALAPPDATA%\eliot\q\<id>` (collision: another `<id>`) and `create_new` its `owner.json`.
7. Ports: bind `127.0.0.1:0` twice (http, grpc), read the two numbers, close the sockets. The ports are in
   `config.yaml` and the `starting` record before the spawn, so a crash after spawn always leaves them on disk.
8. Write `config.yaml`, write `qdrant/endpoint` with `state = starting` (`pid`/`process_creation` null), spawn,
   then rewrite it at once with the child's `pid` and `process_creation` (`GetProcessTimes`), still `starting`.
   Spawn: `qdrant.exe --config-path <root>\qdrant\config.yaml`, working directory the storage `<id>` directory,
   creation flags `DETACHED_PROCESS | CREATE_NEW_PROCESS_GROUP | CREATE_BREAKAWAY_FROM_JOB` (retry once without the
   breakaway flag on `ERROR_ACCESS_DENIED` from a restrictive job), stdin NUL, stdout and stderr to
   `qdrant/server.log`, exactly those three inheritable handles. Before spawning, the daemon clears the inherit flag
   on its own standard handles so the server never holds the client's pipes (the
   [descendant-pipe test](../../bins/eliot-search/src/app/pipe_deadline_tests.rs) shows a surviving descendant holds the
   CLI until its deadline; the MCP host's stdio pipes behave the same).
9. Wait: poll `readyz` every 100 ms while the child handle is alive, up to the deadline. If the child exits or the
   deadline passes, read at most the last 4 KiB of `server.log` and fail `BACKEND_START_FAILED` with that
   excerpt; no silent fallback location. **Port race:** the ports were released before Qdrant bound them, so another
   program can take one. When the child exits and the log contains a bind failure (`Address already in use`, OS
   error 10048 or 10013), repeat from step 7 with new ports, at most 8 attempts and never past the deadline.
10. Marker: create the vectorless collection `eliot-server-<server_id>` if absent and verify it exists. Rewrite
    `qdrant/endpoint` with `state = running`, release `qdrant/start.lock`, return the endpoint.

The CLI that triggered the start exits as soon as its own work finishes; the detached server keeps running. A host
that ends the client's whole job object also ends the server (when breakaway was refused); the next call starts it
again by this algorithm, reusing the same storage and `server_id`. Every created physical collection pins and reads
back `optimizer_config.prevent_unoptimized=false`, so a restart replays the whole WAL before serving; ELIOT starts
the server with `cluster.enabled=false`.

<a id="process-identity-and-ownership-proof"></a>
## Process identity and ownership proof

**Identity: "this server is ELIOT's for this root."** True when all hold:

| # | Proof | Windows API |
|---|---|---|
| I1 | A live process matches the record (`pid` + `process_creation` equal), or, when the record is `starting` with null pid after a crash, the process that listens on the recorded `grpc_port` on 127.0.0.1 | `OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION)`, `GetProcessTimes`, `GetExtendedTcpTable(TCP_TABLE_OWNER_PID_LISTENER)` |
| I2 | Its image path equals the recorded `qdrant_exe` (case-insensitive, full path) and its command line contains the exact `--config-path` of this root's `qdrant/config.yaml` | `QueryFullProcessImageNameW`, `NtQueryInformationProcess(ProcessCommandLineInformation)` |
| I3 | For a `running` server: collection `eliot-server-<server_id>` exists (created after readiness) | gRPC |

I1+I2 hold the moment the process is spawned, so a crash **between spawn and marker-collection creation** does not
make ELIOT's own server look foreign: the next client adopts it through I1(listener)+I2, records its `pid`/
`process_creation`, then creates the missing marker (I3). A process that answers on the recorded port but fails I2
is foreign.

**Ownership: "no process still owns this storage."** Required before reusing a recorded server's storage with new
ports, before declaring a stop complete, and before any retirement:

| # | Proof |
|---|---|
| O1 | The recorded `(pid, process_creation)` is gone: `OpenProcess` fails with `ERROR_INVALID_PARAMETER`, or `GetProcessTimes` returns a different creation time (pid reuse guard) |
| O2 | A process snapshot contains no process whose image path equals `qdrant_exe` and whose command line contains this root's config path or the storage directory; any process that cannot be opened to read these (access denied) makes the result uncertain |
| O3 | Renaming `<id>\s` to `<id>\s.probe` and back succeeds, which fails while any process holds a file inside it open (assumption, see evidence) |

Any uncertainty returns `BACKEND_START_UNCERTAIN`: report, retain, never overlap and never kill by port or PID
alone. A failed readiness probe alone proves nothing.

## Windows evidence required for Qdrant 1.20

For current bridge use, record exact server origin/version/bytes, Rust client version, platform and commands. The
[registry](../audit/ANALYSIS_REGISTRY.md#qdrant-update-2026-11-17) records the executed scope. Before W2 lands,
execute and record on Windows (each is an unexecuted assumption above):

- spawn with the flags above: the CLI exits at once, no inherited pipe, `qdrant/server.log` filled, host job-kill
  behavior with and without breakaway;
- command-line read (`ProcessCommandLineInformation`) for a same-user child, and `GetExtendedTcpTable` listener
  mapping;
- the rename probe O3 with a running and a stopped server (does a held file inside block the rename?);
- config keys (`service.host/http_port/grpc_port`, `telemetry_disabled`, `cluster.enabled`, `storage.*`) accepted by
  the packaged 1.20 binary;
- two clients started together end on one server, a 150-character data root, an expanded long profile path and a
  foreign server on the saved port;
- first managed build and query, then `stop-backend` with verified process death.

Restart/old-view/cleanup/resource cases join their delivery stages; do not run a broad qualification platform as
a prerequisite for writing the first path.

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
