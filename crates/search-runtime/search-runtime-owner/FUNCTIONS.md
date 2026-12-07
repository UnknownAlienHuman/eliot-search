# Plain root owner

[Local scope](../../../docs/architecture/LOCAL_SCOPE.md) selects plain local files for one OS account.
This owner classifies, initializes, opens and retains the process lock. It owns no keys, source catalogue,
query state or lifecycle ledger.

## Public operations

    inspect_plain(&Path, Instant, &AtomicBool)
        -> Result<PlainRootInspection, PlainRootError>
    initialize_plain(&Path, Instant, &AtomicBool)
        -> Result<PlainRootGuard, PlainRootError>
    open_plain(&Path, Instant, &AtomicBool)
        -> Result<PlainRootGuard, PlainRootError>
    open_plain_with_recovery(&Path, Instant, &Arc<AtomicBool>)
        -> Result<PlainRootGuard, PlainRootError>
    discard_incomplete_plain(&Path, Instant, &AtomicBool)
        -> Result<(), PlainRootError>
    open_plain_writer(&Path, Instant, &AtomicBool)             // W3a, planned
        -> Result<PlainRootGuard, PlainRootError>

Each call receives the caller's original absolute deadline and cancellation flag. The private operation context
passes those same values to every helper and to search-control-redb. There is no public context, deadline reset,
key, profile, settings or external initialization identifier.

Today `open_plain` takes the exclusive root lock. W3a changes it to shared root admission (readers: Search, Exact,
Read, windows, Retain/Prepare captures) and adds `open_plain_writer`: shared root.lock, then a nonblocking
exclusive `writer.lock`, failing with `WRITER_BUSY`; the returned guard keeps both handles until dropped and is the
only value `ControlWriter::open` and the standalone CONTROL writers accept. Callers that must switch from
`open_plain` to `open_plain_writer`: native_root_command.rs:164 (`retain_file_command`) and :514 (`index_command`, via
`open_plain_with_recovery`), prepared_source.rs:286, published_corpus.rs:785 (publish-prepared), archive_import.rs:162
and :182 (the import destination is exclusive and keeps its marked open; its `ControlWriter::open` at :182 takes
the guard's writer slot), collect_objects.rs:91 and archive_export.rs:421 (stay exclusive). Readers that stay on
shared `open_plain`: framed_search.rs:213, framed_search/window.rs:59, native_root_command.rs:570 (`CheckExistingOwner`).

PlainRootInspection exposes its path and status, with is_current() and is_incomplete().
PlainRootGuard retains the selected path and the open lock file; it exposes path(), object_dir(),
control_path() and is_current(). The error codes are bounded static strings. Errors distinguish
cancellation, deadline, filesystem I/O, unavailable control storage, bounded probe limit, lock contention,
unsupported format and corrupt committed state.

## Layout and classification

The committed manifest bytes are `format = "eliot-plain-root"` LF `version = 1` LF; the owned init marker is
`eliot-plain-root-initializing-v1` LF. The only owned temporary basenames are `root.initializing.stage` and
`root.toml.stage`, in the root.

Root entries (`classify_committed_root_layout` ALLOWED, plain_root.rs:648, is today the 7 names marked "now"):

| Entry | Kind | Program | Created by / when | Lock held while creating or using |
|---|---|---|---|---|
| root.lock | file | now | initialize_plain, before the init marker | the lock itself |
| root.initializing, root.toml, root.*.stage | files | now | initialize_plain | exclusive root |
| objects/ | dir | now | initialize_plain | exclusive root |
| control/control.redb | dir + file | now | initialize_plain (via search-control-redb) | exclusive root |
| writer.lock | empty file | W3a | initialize_plain for new roots; for an existing root the first writer (Index, Retain, Prepare, worker batch) creates it with `create_new`, `AlreadyExists` then opens | shared root; creation is idempotent so no exclusive upgrade is needed |
| views/ and views/<PhysicalGenerationId hex16>/<PublicationSeq decimal>.lock | dir, empty files | W3a/W3c | the publisher creates each pair file before committing that `(p,g)`; readers never create | shared root + writer.lock |
| qdrant/ | dir: `endpoint`, `config.yaml`, `start.lock`, `server.log`, `server.log.1` | W2 | the first managed start; formats in [Managed Qdrant files](#managed-qdrant-files) | shared root + `qdrant/start.lock` (exclusive root before W3a) |
| worker/ | dir: `start.lock`, `owner.lock`, `incarnation`, `stop` | W8 (W5 introduces) | first worker launch | shared root |

Absent `writer.lock`, `views/`, `qdrant/` and `worker/` are accepted by classification: they are optional
entries added to ALLOWED in the same change that first creates them, so an older binary classifies a root
containing an unknown entry as Unsupported (the intended refusal). Unknown entries stay Unsupported. A present
optional entry must be the expected kind (regular file or directory) or the root is Unsupported. Open uses
`create_if_missing=false` for root.lock (open_lock_file, plain_root.rs ~960); only initialization creates it.

| Observation | Status |
|---|---|
| Missing or empty selected directory | Absent or Empty |
| Only a regular root.lock, its recognized partial marker stage, or exact marker plus recognized empty stores/stages and no manifest | IncompleteInitialization |
| Exact manifest, required layout, stable lock file, readonly control format and any exact completed metadata stages | Current |
| Missing committed files, damaged recognized metadata, or nonempty stores before manifest publication | Corrupt |
| Unknown entries, invalid marker, symlinks or unsupported/legacy/encrypted format | Unsupported |
| Another process holds the root or control lock | Busy |
| Reserved archive.complete entry | Archive |
| root.importing or root.importing.stage entry on ordinary open | IncompleteImport |

Unknown or unsupported roots are classified before initialization creates a lock or other file. Existing roots
are never repaired by inspect_plain or ordinary open_plain. The separate writable-open capability is described
below. Current validates the manifest and calls inspect_plain_control; it does
not infer a valid database from file presence and does not require an active control database to be
semantically empty.

Root and control-directory enumeration (`MAX_ROOT_ENTRIES=32`, `MAX_CONTROL_ENTRIES=16`, plain_root.rs:26-27;
passed to `read_directory_names` at 605, 720, 771, 899) is a count ceiling and is replaced by a streamed allowlist
check: iterate the directory and classify each name against ALLOWED; an unknown name returns Unsupported at once,
no entry count applies. Current-root validation checks that objects/ is a directory but does not enumerate its
retained contents. During incomplete-state validation, it reads at most one object-directory entry to establish
emptiness. There is no second-level corpus or symlink scan.

The root owner uses search-control-redb for control initialization and readonly validation. Fresh control
metadata uses its redb 4.5.0 dependency at the same control/control.redb path that the control owner later
opens. inspect_plain_control checks only format metadata and version; Current does not enumerate tables, probe
emptiness or impose a database-size ceiling. For unfinished initialization, the root first holds root.lock
and then calls plain_control_is_empty directly, without first requiring the ordinary format marker. That bounded
probe uses the same opened file for its 64 MiB byte ceiling and accepts both vendor preformat emptiness
(zero regular tables and zero multimap tables) and the initialized format's sole metadata row. Extra tables or
metadata report nonempty; hitting the ceiling returns the distinct ProbeLimit error. Zero-length staging is
accepted as empty. Only explicit initialization under the lock and exact init marker may complete the control
format on a proven empty preformat database. Current still requires the format metadata. This module never
parses or copies database bytes; the control owner owns the guarded recovery copy and maintained redb operations.

## Stable lock and initialization

Use one stable root.lock, opened read/write without truncation. Today `acquire_lock` (plain_root.rs:~998) takes
an exclusive `File::try_lock` for every open, so any second operation gets `Busy` (`ROOT_BUSY`) at once; W3a adds
`try_lock_shared` for readers and CONTROL writers. Keep each guard handle until the operation/view that depends on
it has closed its stores and tasks. A user window keeps its shared root and view guards while it can still perform
old-view candidate lookup or read referenced objects. Initialization, archive/import and stopped-root maintenance
take the exclusive root lock. The lock file is never replaced or unlinked. File existence, PID and lock-file
contents do not establish ownership. This is cooperating-process exclusion in the selected private application
directory, not a sandbox against malicious code running as the same account.

### Lock order and failure codes

Every lock below is a nonblocking `try_lock*` polled every 25 ms until the caller's deadline (default poll;
internal constant, not an API). Because nothing blocks, an order cannot deadlock; the order is the sequence a
holder may acquire, and a holder never acquires an earlier lock while holding a later one.

| # | Lock file | Mode | Held for | Contended result |
|---|---|---|---|---|
| 1 | root.lock | shared (readers, writers, workers, Qdrant start); exclusive (initialize, import, maintenance, `stop-backend`, repair) | whole operation / window | `ROOT_BUSY` |
| 2 | writer.lock | exclusive | W3a: from the first guard-sensitive CONTROL read to the last CONTROL commit of Retain, Prepare, selection/registration, worker batch; Index holds it for the whole run | `WRITER_BUSY` (new `PlainRootError::WriterBusy`, code `WRITER_BUSY`, immediate; no queueing) |
| 3 | worker/start.lock | exclusive | only while a launcher spawns the worker and sees `worker/incarnation` appear | the launcher re-reads `worker/incarnation`; if a live incarnation exists it returns without spawning |
| 4 | qdrant/start.lock | exclusive | only while a client verifies, ports-allocates, spawns and waits for readiness of the managed server | the client polls until it can lock, then re-reads `qdrant/endpoint` and probes it: a ready, identity-proven server is used and nothing is spawned |
| 5 | views/<p>/<g>.lock | shared (reader pin), exclusive try (publisher cleanup) | a pinned view | cleanup skips it; a reader never creates the file |
| - | worker/owner.lock | exclusive, process lifetime of the worker only | idle and running worker | a second launcher finds it locked and exits |

`qdrant/start.lock` is never taken without root.lock, and maintenance holds root.lock exclusive before it takes
`qdrant/start.lock` for the stop. Before W3a every operation is root-exclusive, so concurrent clients are already
serialized: the second gets `ROOT_BUSY`, retries when the first exits and reads the saved `qdrant/endpoint`
instead of starting a server (uncontended start.lock). After W3a two clients holding shared root contend only on
`qdrant/start.lock`: the loser waits, re-reads the endpoint the winner wrote and joins the same server.

After W3c's complete published-row audit and cutover, a window keeps those root/view guards while CONTROL read
transactions are limited to one lookup page and closed before external work. W3a retains its existing long
snapshot until that cutover; follow the
[published-view read lifetime](../../search-control-redb/FUNCTIONS.md#published-view-read-lifetime).

## W5/W8 worker lifetime and stopped-root maintenance

The one background worker is the daemon binary started as `eliot-searchd --worker --data-root ROOT`; it reuses
the daemon's runtime and is not a second transport. Files, all under `worker/` and all created by the launcher
or worker: `start.lock` and `owner.lock` (empty, never replaced or unlinked), `incarnation` (exactly 32
lowercase hex characters, a fresh 128-bit OS-random token, no newline; written to a same-directory stage and
replaced) and `stop` (exactly `stop-v1:` followed by the 32-hex incarnation, no newline).

Launch (any client with shared root.lock, normally after Index or on the first W5/W8 call):

1. Lock `worker/start.lock` exclusively. Try-lock `worker/owner.lock`: if it cannot be locked a worker is alive;
   release start.lock and return. If it can, no worker exists: release it, delete any `incarnation` file (a file
   alone is never proof of life) and spawn.
2. Spawn on Windows with `DETACHED_PROCESS | CREATE_NEW_PROCESS_GROUP | CREATE_BREAKAWAY_FROM_JOB`, stdin/stdout/
   stderr NUL, no inherited ELIOT handles. If CreateProcess fails with `ERROR_ACCESS_DENIED` because the parent
   job forbids breakaway, retry once without the breakaway flag. A host that kills its whole job tree also kills
   the worker; `owner.lock` is released by the OS and the next launch finds it free and starts a new worker.
3. The worker passes shared-root admission (`try_lock_shared`), takes `owner.lock` exclusively for its process
   lifetime (idle wait included), writes `incarnation`, then drops its root guard. The launcher waits until the
   file exists (within its deadline), releases start.lock and returns. A new worker cannot start while
   maintenance owns the root exclusively, because step 3 needs shared admission.

Worker loop; one tick every 1000 ms by default (configurable with the worker's `--interval-ms N`, the same name
as `watch`), which is also the stop-marker poll interval:

1. Read `worker/stop`; if it equals `stop-v1:<own incarnation>` remove `incarnation` and exit. A stale marker
   for another incarnation is ignored and left for maintenance to clear.
2. `try_lock_shared` root.lock. `ROOT_BUSY` (maintenance, import) -> next tick; never block.
3. `try_lock` `writer.lock`. `WRITER_BUSY` (an Index or a standalone writer is running; the normal case during a
   foreground Index) -> release root, next tick. Index is never delayed by the worker.
4. Inspect CONTROL without repair. `NeedsRepair`, `Unsupported` or `Corrupt` -> release both locks, write
   nothing, expose the code in the daemon status and keep ticking; the worker never repairs. A foreground Index
   performs the exclusive repair path (see Guarded writable open) and the worker resumes on its next tick.
5. Otherwise open CONTROL as SingleWriter, run one bounded batch, close CONTROL and object/backend work, release
   writer.lock then root.lock in reverse order.

Foreground Index, Retain, Prepare and selection/source-registration writers follow the same root-then-writer
order without taking the worker owner lock. No worker waits idle while holding root.lock or writer.lock.

Stopped-root maintenance acquires exclusive root.lock, which drains active batches. While holding it, read the
active `worker/incarnation` and publish `worker/stop` as above. Maintenance waits for verified worker exit
(`owner.lock` becomes lockable) before touching stores (and, for `stop-backend`, before stopping Qdrant); the wait is bounded by the caller's
deadline and ends in `WORKER_STOP_TIMEOUT` with nothing stopped. Because new launches require shared root
admission, none can enter during this interval. The marker is a stop signal for the existing worker process, not
an owner epoch or lease. Clear only the exact stop marker after the worker has exited and maintenance completes.
Unknown marker bytes fail closed.

### stop-backend (W2)

    eliot-search stop-backend --data-root ROOT [--daemon PATH]      # owned child: eliot-searchd --stop-backend

Sequence: exclusive root.lock (`ROOT_BUSY` if another operation or window holds it; nothing is killed) -> stop the
worker as above -> drain all request-owner RPC tasks/channels -> take `qdrant/start.lock` -> read
`qdrant/endpoint` -> if the root has no managed-server record print `{"result":"not_managed"}` (an explicit
`--qdrant-url` server is never stopped) -> verify the recorded process identity and storage binding
([proof](../../../docs/runtime/QDRANT_NATIVE_WINDOWS.md#process-identity-and-ownership-proof)) -> terminate that
process, wait for its handle, observe actual exit -> record the controlled stop outcome in the publication
obligations ([fields](../../search-control-redb/FUNCTIONS.md#managed-server-stop-fields)) -> rewrite
`qdrant/endpoint` with `"state":"stopped"` and `pid:null` -> release locks. Result JSON on stdout, exit 0:
`{"result":"stopped"|"already_stopped"|"not_managed","server_id":"<32hex>|null"}`. Failure codes (exit nonzero):
`ROOT_BUSY`, `WORKER_STOP_TIMEOUT`, `BACKEND_STOP_UNCERTAIN` (identity or ownership cannot be proved: nothing is
terminated and the endpoint file is unchanged), `BACKEND_STOP_FAILED` (terminate/wait failed). Stop does not
restart; next-start WAL recovery and exact readback resolve data state. The root owner owns neither publication
state nor a barrier/lease ledger.

Explicit initialization accepts only an absent/empty directory or a recognized empty incomplete layout. It
creates/acquires the stable lock, reclassifies while holding it, publishes the exact init marker, creates the
empty object directory and, as their selected stages land, empty writer.lock and an empty views/ directory (W3a),
then calls
initialize_plain_control with the original deadline and cancellation flag.
The control owner closes and reads back its format metadata. Before the manifest, the root rechecks unfinished
state under root.lock and uses the bounded emptiness probe. Only then does it publish root.toml last.

## Owned metadata stages

The no-clobber helper uses the tempfile crate's Builder with the full fixed basename as prefix, an empty suffix and
rand_bytes(0), then tempfile_in in the destination's parent. The inspected Windows and Unix backends use
create_new(true), so an existing stage is never truncated by the library. The helper bounds and reads back
staged bytes, syncs the file, and calls persist_noclobber. Existing final destinations require exact readback
and are never overwritten.

The fixed name alone is insufficient ownership. A stage must be a regular file containing the exact complete
metadata bytes or, only in the states below, an exact byte prefix of that finite metadata. This includes an
empty create-before-write stage. Unknown bytes, symlinks, extra files and arbitrary random/prefix-matching
temporary names are preserved and refuse initialization or discard.

| State | Recognized stages and explicit handling |
|---|---|
| Before exact init marker | Only root.lock and root.initializing.stage may exist. The stage is a byte prefix of the exact init marker. Explicit init takes the existing lock, reclassifies, removes that known stage and recreates it no-clobber. Discard refuses without the exact final marker. |
| Exact init marker, no manifest | The init stage, if present, must equal the complete marker. The manifest stage may be a byte prefix of the exact manifest. Retry or discard first proves empty stores under root.lock; only then can it remove these known metadata stages. |
| Exact final manifest and exact init marker | Both stages, if present, must contain their complete corresponding metadata. Inspection and ordinary open accept this Current layout without cleanup or an emptiness probe. Explicit init may remove these redundant stages under root.lock and still returns AlreadyExists. |

After successful publication the helper checks/removes the exact completed stage, including tempfile's
documented leftover hard link. A crash before cleanup leaves a recognized state above, rather than an unknown
root entry. A failed or uncertain publication is resolved by exact final readback; it never overwrites or
blindly replays. The init marker remains after final manifest publication. Directory sync is attempted on Unix;
Supported Windows paths use the maintained directory handle with BACKUP_SEMANTICS/OPEN_REPARSE_POINT and write
access before sync_all; Unix opens/syncs the directory. These steps do not establish universal power-loss durability:
damaged bytes outside the exact metadata-prefix rules remain unsupported.

## Shared directory flush API

sync_directory(&Path, Instant, &AtomicBool) is the actual archive-export caller's directory flush primitive.
It keeps existing absolute/non-reparse/directory checks and the original deadline/cancellation, propagating I/O
and unsupported-platform failures. File/directory flush success is not a universal power-loss or install guarantee.
No command-specific root wrapper or new ownership ledger is introduced.

## Explicit discard

Discard requires an exact init marker, no final manifest, a recognized layout and no stored user data. It
checks object-directory emptiness without walking a corpus and accepts a control database only when absent,
zero length, or recognized as semantically empty by plain_control_is_empty while holding root.lock. ProbeLimit
and every other probe error abort without deletion. Unknown files, populated objects, unknown control tables,
corrupt control state and unsupported formats are preserved.

Discard validates every stage and the empty control/object state before deletion. It removes only the recognized
metadata stages, control file, empty store directories and init marker. It removes the marker last and never
removes root.lock. A lock-only or premarker-stage crash remnant may be retried by explicit initialization, but
does not authorize discard. No recursive deletion, store repair or import cleanup is performed.

## Archive and import boundary

[Maintenance](../search-retention/FUNCTIONS.md#explicit-restoreimport-into-a-fresh-destination) owns archive/import
policy and validates the archive/canonical-destination binding. Ordinary open still refuses archive/import markers.
The connected import caller uses these existing-guard APIs, not an ordinary-open bypass:

- open_plain_marked opens only an exactly bound import with the stable root lock and shared guarded CONTROL
  recovery. Markerless retry requires proven empty initialized stores; only an exact-prefix fixed stage is
  completed. Populated unmarked roots and wrong bytes/layouts refuse.
- PlainRootGuard::publish_import_marker checks the expected nonempty binding (at most 256 bytes), marks the
  guard non-current before publication can leave partial state and publishes through root.importing.stage.
- PlainRootGuard::clear_import_marker requires stores/views closed and verified destination current. Exact
  marker/stage checks, removal, directory flush, absent readback and normal-root validation precede current state.

The actual import binding is currently 111 bytes; canonical native path hashing is lossless. The root format
still contains format/version, not a new RootId or import status database. These APIs do not authorize generic
reset, populated-root adoption or original-backend cleanup.

## Open and shutdown

Open accepts only Current, acquires the required shared or exclusive lock without creating lock files, and
reclassifies under that lock before returning the guard. Stores open afterward and must close before the guard
drops. There is no root-directory file handle, custom NT path, ancestor lock graph or silent legacy fallback.

## Guarded writable open

open_plain_with_recovery expresses repair permission, not an Index-specific constructor or routing wrapper.
Its current consumer is Index, including watch's owned Index children. redb's `Database::open` replays or repairs a
dirty file, so every writable open is safe only while `writer.lock` (or the exclusive root) excludes every other
writer; shared-mode inspection therefore uses `ReadOnlyDatabase`, which never repairs and reports `NeedsRepair`.
W3 healthy Index first takes shared
root.lock and exclusive writer.lock, then uses non-repairing CONTROL inspection and SingleWriter open. Ordinary
read-only search/window opens stay under shared root.lock and never repair. Initialization and stopped-root
savepoint/incomplete-state probes remain exclusive because those CONTROL operations are not supported by a
multi-process SingleWriter handle.

If the healthy shared Index path observes NeedsRepair, it closes CONTROL and every store handle, releases
writer.lock and then shared root.lock; it never attempts an in-place lock upgrade. It next takes exclusive
root.lock, revalidates the root and CONTROL state, and only then calls the guarded repair path. The root owner
supplies an owned anonymous temporary file outside the root to
[recover_plain_control](../../search-control-redb/FUNCTIONS.md#guarded-engine-recovery). CONTROL validates
recovery/integrity and application format on that copy, rechecks the original, then recovers/clean-closes/
inspects the original through maintained redb. No candidate bytes are copied back, no root is reset and no
unknown/corrupt/unsupported format is initialized. Close CONTROL and drop exclusive root ownership after
successful revalidation. Reacquire shared root.lock then writer.lock in normal order, revalidate again, and
reopen CONTROL as SingleWriter before Index proceeds. If the root/format changed or NeedsRepair remains,
fail closed; keep the caller's original deadline/cancellation across every release/reacquire. This is not
incomplete-initialization repair, source reconciliation or an alternate root lifecycle.

## Crate surface and physical removal

Only src/lib.rs and src/plain_root.rs remain. The public plain_root module and crate-root reexports expose
the operations above, including guarded writable opening, PlainRootStatus, PlainRootInspection, PlainRootGuard, PlainRootError,
PlainRootResult, and the existing layout constants LOCK_FILE, MANIFEST_FILE, INIT_MARKER,
INCOMPLETE_IMPORT_MARKER, OBJECT_DIR, CONTROL_DIR and CONTROL_DB_FILE.

The following legacy source files and their inline unit fixtures are physically deleted:

    src/admission.rs
    src/error.rs
    src/identity.rs
    src/lease.rs
    src/state.rs
    src/supervisor.rs
    src/transition.rs
    src/transition/acquire.rs
    src/transition/health.rs
    src/transition/release.rs

There was no separate crate tests directory. No legacy module or reexport is retained behind cfg(test).
The unused search-contracts, search-domain, search-ports and search-config dependency edges are removed;
the root crate depends directly only on search-control-redb and tempfile. Binary source removal is owned
separately and is not implemented inside this crate.

Root qualification and later S1/P1/Q1 exact-source scopes live in the existing
[registry](../../../docs/audit/ANALYSIS_REGISTRY.md#evidence-status); this recipe is not a second acceptance ledger.

<a id="operator-qdrant-storage"></a>
<a id="managed-qdrant-files"></a>
## Managed Qdrant files (W2) and operator storage

The application data root and the Qdrant storage directory are different owners/locations. This crate never
starts or stops a server. **Spawner:** the `eliot-searchd` daemon (new `bins/eliot-searchd/src/managed_qdrant.rs`,
called before each `Backend::connect` at published_corpus.rs:752 and verified_query.rs:326), because that process
already holds the root guard and the connection; CLI and MCP only start the daemon, and the bridge stays
endpoint-only. The algorithm is in the [Windows runtime page](../../../docs/runtime/QDRANT_NATIVE_WINDOWS.md#managed-start-algorithm);
this section owns the bytes on disk.

`qdrant/endpoint` (UTF-8 JSON, one object; replaced atomically under `qdrant/start.lock` through a same-directory
stage and replace; unknown fields or a different `version` are refused):

```json
{
  "format": "eliot-qdrant-endpoint",
  "version": 1,
  "state": "running",
  "server_id": "9f3ac1d27be44c0e8a51d6f0b3c7e912",
  "http_port": 51234,
  "grpc_port": 51235,
  "storage": "C:\Users\u\AppData\Local\eliot\q\k7p3x",
  "qdrant_exe": "C:\pkg\plugin\bin\qdrant.exe",
  "qdrant_sha256": "<64 lowercase hex>",
  "qdrant_version": "1.20.0",
  "pid": 12345,
  "process_creation": 134100000000000000,
  "started_unix_ms": 1765000000000
}
```

| Field | Type | Rule |
|---|---|---|
| state | "starting", "running" or "stopped" | "starting" is written before spawn with `pid` and `process_creation` null; "running" once the spawned process is identified; "stopped" by `stop-backend` |
| server_id | 32 lowercase hex, 128-bit OS-random | an identifier, not a credential; names the marker collection `eliot-server-<server_id>` |
| http_port, grpc_port | u16 | loopback ports chosen at start; ELIOT connects `http://127.0.0.1:<grpc_port>` and probes `GET http://127.0.0.1:<http_port>/readyz` |
| storage | absolute path | the per-user storage directory `%LOCALAPPDATA%\eliot\q\<id>` |
| qdrant_exe, qdrant_sha256, qdrant_version | string | the packaged binary used, its SHA-256 and its `--version` result |
| pid, process_creation | u32, u64 (Windows FILETIME, 100 ns since 1601-01-01 UTC) or null | OS process identity; both are required to treat a process as the recorded one |

`qdrant/config.yaml` is rewritten under start.lock before each spawn (Qdrant 1.20 configuration keys):

```yaml
log_level: INFO
telemetry_disabled: true
service:
  host: 127.0.0.1
  http_port: 51234
  grpc_port: 51235
  enable_cors: false
cluster:
  enabled: false
storage:
  storage_path: C:\Users\u\AppData\Local\eliot\q\k7p3x\s
  snapshots_path: C:\Users\u\AppData\Local\eliot\q\k7p3x\sn
  temp_path: C:\Users\u\AppData\Local\eliot\q\k7p3x\tmp
```

No `api_key`, TLS, remote bind or other key is written. The process starts as
`qdrant.exe --config-path <root>\qdrant\config.yaml`; that exact path in its command line is part of the
[identity proof](../../../docs/runtime/QDRANT_NATIVE_WINDOWS.md#process-identity-and-ownership-proof).
`qdrant/server.log` receives the child's stdout and stderr; at each start, when it is at least 4 MiB (default
diagnostic budget, not a data ceiling) it is renamed over `server.log.1`.

Storage directory `%LOCALAPPDATA%\eliot\q\<id>`: `<id>` is five random characters from `[a-z0-9]`, created with
`create_dir` (never `create_dir_all` for the last component), so a collision is `AlreadyExists` and selects
another `<id>`, never another root's data. It contains `s\`, `sn\`, `tmp\` (the three paths above) and the owner
marker `owner.json`, written with `create_new` **before** the first spawn:

```json
{ "format": "eliot-qdrant-storage", "version": 1,
  "server_id": "9f3ac1d27be44c0e8a51d6f0b3c7e912",
  "root_binding": "<64 hex: BLAKE3 of the canonical root path bytes>" }
```

The daemon creates `owner.json`; nothing deletes it (`stop-backend` never deletes data). The `server_id` match
between `qdrant/endpoint` and `owner.json` is the binding; `root_binding` is advisory, so a moved root keeps
working. Existing storage whose `owner.json` is missing or carries another `server_id` is foreign and is never
used or deleted.

The inspected observation behind the short per-user path: a 76-character storage root failed Qdrant's Gridstore
index creation with OS error 3 while a 49-character root worked, with the same server/profile/corpus (Windows
debug qualification). These are measured paths, not a MAX_PATH threshold or a diagnosis; no profile, index-memory
or generation-name workaround was introduced. The failed original root remains intact with no committed current
and an unresolved Create obligation; do not reset or adopt its target to hide the failure. Runtime cause and
remaining recovery work belong to the registry and publisher; incomplete-root discard does not clear user data.
