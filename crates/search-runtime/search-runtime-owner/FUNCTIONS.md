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
    open_plain_writer(&Path, Instant, &AtomicBool)                     // W3a
        -> Result<PlainRootGuard, PlainRootError>
    open_plain_writer_with_recovery(&Path, Instant, &Arc<AtomicBool>)  // W3a, Index only
        -> Result<PlainRootGuard, PlainRootError>

Each call receives the caller's original absolute deadline and cancellation flag. The private operation context
passes those same values to every helper and to search-control-redb. There is no public context, deadline reset,
key, profile, settings or external initialization identifier.

<a id="w3a-admission"></a>
### W3a admission (selected, not yet implemented)

Today every open takes the exclusive root lock (`acquire_lock`, plain_root.rs:994-1008, `file.try_lock()`), so a
second operation gets `Busy`. W3a gives each open one of three admissions, held in the guard until it drops:

| Open | root.lock | writer.lock | Repair of a dirty CONTROL | Admission |
|---|---|---|---|---|
| `open_plain` | one `try_lock_shared`; contention → `Busy` at once (only an exclusive holder contends) | none | never: classification reports `NeedsRepair` | `Shared` |
| `open_plain_writer` | shared, one try | `create_new` if absent (`AlreadyExists` → open), then one `try_lock`; contention → `WriterBusy` at once | never (returns `NeedsRepair`) | `Writer` |
| `open_plain_writer_with_recovery` | shared, one try | as above | on `NeedsRepair`, runs the [guarded writable open](#guarded-writable-open) release/exclusive-repair/reacquire sequence | `Writer` |
| `open_plain_with_recovery`, `open_plain_marked`, `initialize_plain`, `discard_incomplete_plain` | one exclusive `try_lock` (today's behavior) | not taken (the exclusive root already excludes writers) | `open_plain_with_recovery` and `open_plain_marked` (guarded) | `Exclusive` |

`PlainRootGuard` gains a private admission field, the writer.lock handle (`Option<File>`) and two methods:

- `admission() -> RootAdmission` (`pub enum RootAdmission { Shared, Writer, Exclusive }`);
- `writer_control_path() -> Result<PathBuf, PlainRootError>`, which returns `control_path()` for `Writer` and
  `Exclusive` and `Err(PlainRootError::WriterRequired)` for `Shared`.

The writer handle is released before the root handle on drop. search-control-redb cannot take a `PlainRootGuard`:
this crate already depends on it, and the reverse would be a cycle. So the writer rule is enforced at the daemon
call sites: every CONTROL mutation obtains its path only through `writer_control_path()`. W3a's Done includes the
check that `rg -n "ControlWriter::open|commit_current_source\(|ensure_preparation_settings\(|commit_preparation\(" bins/eliot-searchd/src`
shows only arguments produced by `writer_control_path()`.

New errors and codes (`PlainRootError::code()` keeps its existing lowercase strings):

- `WriterBusy`, code `writer_busy`: writer.lock is held by another process; immediate, never queued.
- `WriterRequired`, code `writer_required`: a mutation was attempted through a `Shared` guard; this is a defect,
  never a user state.

Root commands print `{"error":"writer_busy"}` on stderr with exit 2 (`emit_error`, native_root_command.rs:68-74).
The query path keeps mapping `Busy` to `ROOT_BUSY` (verified_query.rs:37); readers never take writer.lock.

| Caller | Today | W3a |
|---|---|---|
| framed_search.rs:213 (Search, one-shot), framed_search/window.rs:59 (window), native_root_command.rs:570 (`CheckExistingOwner`), W1 `retained_read.rs`, W8 `--worker-status` | `open_plain`, exclusive | `open_plain`, `Shared` |
| native_root_command.rs:164 (`retain_file_command`), prepared_source.rs:286 (`run`), published_corpus.rs:785 (publish-prepared), W8 worker batch | `open_plain`, exclusive | `open_plain_writer` |
| native_root_command.rs:514 (`index_command`) | `open_plain_with_recovery`, exclusive | `open_plain_writer_with_recovery` |
| collect_objects.rs:91, archive_export.rs:421, W2 `stop-backend` | `open_plain_with_recovery` | unchanged, `Exclusive` |
| archive_import.rs:162 (`open_plain_marked`), :171 (`initialize_plain`) | exclusive | unchanged, `Exclusive`. Its `ControlWriter::open(&root.control_path(), ..)` at :182 switches to `root.writer_control_path()?`, which is `Ok` for an `Exclusive` guard; the `rg` check has no exemption |

<a id="windows-lock-semantics"></a>
**Windows lock semantics.** `File::try_lock_shared` and `File::try_lock` (std, stable) call `LockFileEx` with
`LOCKFILE_FAIL_IMMEDIATELY` (plus `LOCKFILE_EXCLUSIVE_LOCK` for exclusive) over the whole range of that handle.
Contention returns `TryLockError::WouldBlock`. These are mandatory byte-range locks owned by the handle:
- **Never read or written.** Lock files stay empty and are never read or written while locked.
- **Release.** Closing the handle or ending the process releases the lock; the OS may release a dead process's
  locks after a short delay, and pollers simply try again.
- **Opening.** Lock files are opened read+write without truncation in std's default share mode
  (`FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE`), so the file can still be opened while locked.
- **One handle per file.** A process opens each lock file once, holds that one handle and never locks a second
  handle to the same file; std leaves that case unspecified.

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
| writer.lock | empty file | W3a | always lazily: the first `open_plain_writer*` on a Current root creates it with `create_new`, `AlreadyExists` then opens. `initialize_plain` never creates it, so the incomplete-initialization layout (plain_root.rs:817) is unchanged | shared root; creation is idempotent so no exclusive upgrade is needed |
| views/ and views/<PhysicalGenerationId hex16>/<PublicationSeq decimal>.lock | dir, empty files | W3a/W3c | [view lock files](#view-lock-files): the publisher creates each pair file before committing it | shared root + writer.lock |
| qdrant/ | dir: `endpoint`, `config.yaml`, `start.lock`, `server.log`, `server.log.1` | W2 | the first managed start; formats in [Managed Qdrant files](#managed-qdrant-files) | shared root + `qdrant/start.lock` (exclusive root before W3a) |
| worker/ | dir: `start.lock`, `owner.lock`, `incarnation`, `stop` | W8 (W5 introduces) | first worker launch | shared root |

Absent `writer.lock`, `views/`, `qdrant/` and `worker/` are accepted by classification: they are optional
entries added to the committed-layout ALLOWED (plain_root.rs:648, not the incomplete-layout list at :817) in the
same change that first creates them. They appear only on Current roots, so an older binary classifies a root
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

Use one stable root.lock, opened read/write without truncation. Today `acquire_lock` (plain_root.rs:994-1008) takes
an exclusive `File::try_lock` for every open, so any second operation gets `Busy` (`ROOT_BUSY`) at once; W3a adds
`try_lock_shared` for readers and CONTROL writers ([admissions](#w3a-admission)). Keep each guard handle until the operation/view that depends on
it has closed its stores and tasks. A user window keeps its shared root and view guards while it can still perform
old-view candidate lookup or read referenced objects. Initialization, archive/import and stopped-root maintenance
take the exclusive root lock. The lock file is never replaced or unlinked. File existence, PID and lock-file
contents do not establish ownership. This is cooperating-process exclusion in the selected private application
directory, not a sandbox against malicious code running as the same account.

### Lock order and failure codes

Every lock below is a nonblocking `try_lock*`. root.lock, writer.lock and worker/owner.lock are tried once and
report contention at once, as `acquire_lock` does today. The two start locks, which are held only for a short
launch, are polled every 25 ms (default poll; internal constant, not an API) until the caller's deadline.
There is one exception: a maintenance command retries its exclusive open the same way after its worker pre-signal
([stop sequence](#maintenance-stop-sequence)). Because
nothing blocks, an order cannot deadlock; the order is the sequence a holder may acquire, and a holder never
acquires an earlier lock while holding a later one.

| # | Lock file | Mode | Held for | Contended result |
|---|---|---|---|---|
| 1 | root.lock | shared (readers, writers, workers, Qdrant start); exclusive (initialize, import, maintenance, `stop-backend`, repair) | whole operation / window | `ROOT_BUSY` |
| 2 | writer.lock | exclusive, one `try_lock` (not polled) | W3a: the whole guard lifetime of `open_plain_writer*`: Retain, Prepare, publish-prepared, selection/registration, a worker batch; Index holds it for the whole run | `PlainRootError::WriterBusy`, code `writer_busy`, immediate; no queueing |
| 3 | worker/start.lock | exclusive, polled | while a launcher checks `owner.lock` and, if free, spawns the worker and waits for `worker/incarnation`; also while a status probe tests `owner.lock` | the next holder re-checks `owner.lock`; a locked `owner.lock` means a live worker and nothing is spawned |
| 4 | qdrant/start.lock | exclusive | only while a client verifies, ports-allocates, spawns and waits for readiness of the managed server | the client polls until it can lock, then re-reads `qdrant/endpoint` and probes it: a ready, identity-proven server is used and nothing is spawned |
| 5 | views/<p>/<g>.lock | shared (reader pin), exclusive try (publisher cleanup) | a pinned view | cleanup skips it ([view lock files](#view-lock-files)) |
| - | worker/owner.lock | exclusive, process lifetime of the worker only | idle and running worker | a second launcher finds it locked and exits |

`qdrant/start.lock` is never taken without root.lock, and maintenance holds root.lock exclusive before it takes
`qdrant/start.lock` for the stop. Before W3a every operation is root-exclusive, so concurrent clients are already
serialized: the second gets `ROOT_BUSY`, retries when the first exits and reads the saved `qdrant/endpoint`
instead of starting a server (uncontended start.lock). After W3a two clients holding shared root contend only on
`qdrant/start.lock`: the loser waits, re-reads the endpoint the winner wrote and joins the same server.

<a id="view-lock-files"></a>
### View lock files (one rule for W3a and W3c, in either order)

| Part | Rule |
|---|---|
| File | `views/<PhysicalGenerationId as 16 lowercase hex>/<PublicationSeq decimal>.lock`, empty |
| Publisher creates | Before every current-pointer commit, the publisher creates (`create_new`; an existing file is fine) and flushes the file and its directory for the pair it is about to commit: `commit_generation` for `(p, 0)`, the W3c delta commit for `(p, h)`. Whichever of W3a and W3c lands first adds the `(p, 0)` creation; W3c adds the delta one |
| Reader pins | A reader that captured pair `(p, g)` opens that file, takes a shared lock, and rechecks in a fresh CONTROL transaction that `p` is current and `g >= floor_seq[p]` (0 when `p` has no `physical_generations` row); otherwise it releases and retries from the current pointer. If the file is missing (a root whose current pair predates this rule), the reader creates it with `create_new` first; a stray file for an old pair fails the recheck and is removed by the next cleanup. Before W3a the reader may skip the lock: it holds the exclusive root, so no publisher runs concurrently |
| Publisher cleans up | After its commit, the publisher tries an exclusive lock on every older file of the current `p` and every file of a retired `p`, and deletes each one it locks. `floor_seq[p]` becomes the lowest seq whose file stayed locked, or the new current seq when none did. Closed points and rows with `valid_to <= floor_seq` may then be deleted. A retired collection is deleted only after all of its view files are gone |

The rule works without W3a: no reader holds a shared lock, so cleanup locks every older file and the floor equals
the current seq. It works without W3c: every commit is a fresh `(p, 0)`, and cleanup decides when an old
generation's last pin is gone.

After W3c's complete published-row audit and cutover, a window keeps those root/view guards while CONTROL read
transactions are limited to one lookup page and closed before external work. W3a retains its existing long
snapshot until that cutover; follow the
[published-view read lifetime](../../search-control-redb/FUNCTIONS.md#published-view-read-lifetime).

## W5/W8 worker lifetime and stopped-root maintenance

The one background worker is the daemon binary started as
`eliot-searchd --worker --data-root ROOT [--config-file PATH] [--qdrant-url URL]` (new `RootCommand::Worker`,
`"--worker"` in `is_command`, bootstrap.rs:107-124). It reuses the daemon's runtime and is not a second transport.
Its code is the new module `bins/eliot-searchd/src/worker.rs`; process calls go through the
[Win32 boundary](../../../docs/runtime/QDRANT_NATIVE_WINDOWS.md#win32-boundary).

All files are under `worker/` and are created by the launcher or the worker:
- `start.lock` and `owner.lock`: empty, never replaced or unlinked;
- `incarnation`: exactly 32 lowercase hex characters, a fresh 128-bit OS-random token, no newline; written to a
  same-directory stage and replaced;
- `stop`: exactly `stop-v1:` followed by the 32-hex incarnation, no newline, written the same way.

<a id="who-launches-the-worker"></a>
**Who launches, and when (the one rule).** The CLI and MCP processes never open the root and never spawn the
worker themselves. The launcher is always the `eliot-searchd` child of a CLI/MCP operation, while that child holds
its own root guard. It calls

```rust
pub(crate) struct WorkerLaunch { pub config_file: Option<PathBuf>, pub qdrant_url: Option<String> }
pub(crate) enum WorkerState { Running([u8; 16]), Started([u8; 16]), NoSelections, NoEndpoint }
pub(crate) fn ensure_worker(root: &PlainRootGuard, launch: &WorkerLaunch, deadline: Instant,
                            cancelled: &AtomicBool) -> Result<WorkerState, &'static str>
```

at three points:
- Index, after `index_sources` succeeds (native_root_command.rs:514-540, before the guard drops);
- Search and window Open, after the root opens (framed_search.rs:213, framed_search/window.rs:59);
- `--worker-status` ([below](#worker-status)).

`launch` carries the operation's own config file and explicit URL. The config file needs a new field:
`RootInvocation` (bins/eliot-searchd/src/app.rs) gains `config_file: Option<PathBuf>`, set by `resolve`
(bootstrap.rs:463-497) to the already resolved absolute path. The URL comes from:
- Index: `RootInvocation.publication`'s endpoint;
- Search, window and `--worker-status`: `RootInvocation.search_endpoint`.

`native_root_command::run` (native_root_command.rs:542) builds the `WorkerLaunch` once from the invocation. It hands
it to `index_command`, to `crate::framed_search::run` and `run_session` (today called at :607 and :627 with only
`data_root` and `search_endpoint`; each gains a `&WorkerLaunch` parameter) and to the `--worker-status` handler.

A worker that is already running keeps the settings it was started with; a launcher that finds it alive returns
`Running` without spawning and never attaches to or inherits its pipes. `ensure_worker` returns without spawning in
two cases:
- `NoSelections`: `capture_selections` finds no stored admission, so a root that indexes nothing gets no
  background process;
- `NoEndpoint`: before W2, `qdrant_url` is `None`. Every launcher has a URL before W2, because Index requires one
  and CLI Search, MCP and `watch` pass one.

A launch failure never fails the hosting Search or Index. Its code is reported by `--worker-status` as
`launch_failed`.

<a id="worker-request"></a>
**Worker argv, request and endpoint.** `ensure_worker` builds the argv `--worker --data-root <root>`, adds
`--config-file <path>` and `--qdrant-url <url>` only when `launch` has them, and spawns. In the worker,
bootstrap.rs's `PublicationOptions::finish` (bootstrap.rs:195-214) treats `RootCommand::Worker` exactly like
`RootCommand::Index`. The parsed `--qdrant-url` becomes `RootInvocation.publication = Some(PublicationRequest {
endpoint })` (`PublicationRequest`, bins/eliot-searchd/src/app.rs:67-69):

| | `PublicationRequest.endpoint` | `--qdrant-url` for `--worker` |
|---|---|---|
| Before W2 | `String` | required, as for Index (`publication_selection` otherwise) |
| After W2 | `Option<String>`; `None` resolves the managed server through `managed_qdrant::resolve` inside publication ([start algorithm](../../../docs/runtime/QDRANT_NATIVE_WINDOWS.md#managed-start-algorithm)) | optional |

The worker constructs no request of its own. It passes that one `&PublicationRequest` unchanged to every batch's
`index_sources(&root, None, request, batch_deadline)`. `RootCommand::WorkerStatus` is treated like
`RootCommand::Search` by `finish`: its optional `--qdrant-url` becomes `search_endpoint`.

Launch steps:

1. Lock `worker/start.lock` (polled until the deadline). Try-lock `worker/owner.lock`. If it cannot be locked, a
   worker is alive: read `incarnation`, release start.lock and return `Running`. If it can, no worker exists:
   unlock it, delete any `incarnation` file (a file alone is never proof of life) and spawn.
2. Spawn `std::env::current_exe()` with the worker argv:
   - stdin, stdout and stderr `Stdio::null()`;
   - creation flags `DETACHED_PROCESS | CREATE_NEW_PROCESS_GROUP | CREATE_BREAKAWAY_FROM_JOB`, set after
     `win32::clear_std_inheritance()`. If `spawn` fails with OS error 5 because the parent job forbids breakaway,
     retry once without the breakaway flag.

   A host that kills its whole job tree also kills the worker; the OS releases `owner.lock`, and the next launch
   starts a new worker.
3. The worker:
   1. opens the root with `open_plain` (shared);
   2. takes `owner.lock` exclusively and holds it for its process lifetime, idle wait included;
   3. writes `incarnation`;
   4. drops its root guard.

   The launcher polls every 25 ms until `incarnation` exists (within its deadline; past it:
   `WORKER_START_TIMEOUT`), releases start.lock and returns `Started`. A new worker cannot start while maintenance
   owns the root exclusively, because step 3.1 needs shared admission. The worker never installs the
   `--index-owner-stdio` lifeline (native_root_command.rs:32-44): its stdin is NUL.

**Settings.** These are read through the normal layers
([config](../../search-config/FUNCTIONS.md#planned-fields-added-with-their-consumer)). Both are defaults, not limits:
- `[worker] interval_ms` (default 30000, the same default as today's `watch`): the time from the start of one
  has-work check to the start of the next;
- `[worker] full_verify_interval_ms` (default 86400000): how often a reconcile runs even when the cheap check finds
  nothing, which catches the edits that size/time hints miss.

**Worker loop.** The main thread ticks every 1000 ms (internal stop-poll period, not a setting):

1. Read `worker/stop`. If it equals `stop-v1:<own incarnation>`, remove `incarnation` and exit 0. A marker for
   another incarnation is ignored and left for maintenance to clear; unknown bytes are treated the same way.
2. If less than `interval_ms` has passed since the last has-work check started, go to the next tick. No lock is
   taken on such a tick.
3. **Has-work check, under the shared root only.** Open with `open_plain` (one try; `Busy` means retry at the next
   tick) and decide without taking writer.lock and without writing. A real batch is due when any of these holds:
   1. `capture_selections` is non-empty, and the read-only scan half of `index_sources` (`index_selections`,
      `scan_selections`, `verify_index_scan`; native_root_command.rs:359-420, called as in :430-436; they observe
      `CANCELLED` through `check_index`, :197-205) yields a locator set
      that differs from the locators of the current rows read with `current_source_page` (an added or removed
      file);
   2. for a locator present in both, `std::fs::metadata` reports a length other than the row's
      `object_ref.byte_length`, or a last-write time at or after `reconcile_status.last_success_started_unix_ms`
      (0, meaning never, makes every file due);
   3. W5's fill exists in the tree and the published generation's `vector_fill_progress` is incomplete;
   4. `full_verify_interval_ms` has passed since `last_full_unix_ms`.

   Size and time are hints. The batch's acquisition digest is the observed content change
   ([source observations](../../search-source/README.md#identity-and-current-state)). Drop the shared guard.
   - **Nothing due:** take `open_plain_writer` only for one short `put_reconcile_status` transaction (started and
     completed now, no error). `WriterBusy` skips that write; nothing else happens.
   - **Something due:** go to step 4.
4. **Batch.** `open_plain_writer` (one try each for root and writer).
   - `Busy`: maintenance or import holds the root exclusively.
   - `WriterBusy`: an Index or another writer is running; this is the normal case during a foreground Index.

   Either way, retry at the next tick without waiting for the interval. Index is never delayed by the worker.
   `NeedsRepair`, `Unsupported` or `Corrupt` (here or in step 3): record the code as `last_error_code` when a
   writer can be taken, and keep ticking; the worker never repairs. A foreground Index repairs through
   `open_plain_writer_with_recovery`, and the worker resumes. Under the writer guard:
   1. write `reconcile_status.last_started_unix_ms` (short transaction);
   2. run `index_sources(&root, None, request, batch_deadline)` (native_root_command.rs:422-427), where `request` is
      the worker's `RootInvocation.publication` ([above](#worker-request)). This is the same code path as a bare
      `eliot-search index` over the stored admissions. It runs when step 3.1, 3.2 or 3.4 fired;
   3. only when W5's vector fill exists in the tree, run it for the published generation until its
      `vector_fill_progress` is complete or the stop signal arrives. Without W5, the batch has no step 3;
   4. write `last_completed_unix_ms` and `last_error_code`. On success also set `last_success_started_unix_ms` to
      this batch's start time and, when 3.4 fired, `last_full_unix_ms`. `INDEX_SELECTION_REQUIRED` counts as success
      with nothing to do.

   Then drop the guard: CONTROL and backend work close first, then writer.lock, then root.lock.

`batch_deadline` is `Instant::now().checked_add(Duration::from_secs(u64::from(u32::MAX)))`. That represents "no
deadline", not a limit, so a 100,000-file reconcile is never cut off by time. A batch ends only by completion,
failure or the stop signal. A second thread polls `worker/stop` every 1000 ms during a batch and during a step-3
scan; on a match it sets the static `CANCELLED` flag (native_root_command.rs:30), which `index_sources` and the
scan functions already observe through `check_index`, and the work unwinds cooperatively. Each Qdrant RPC keeps the bridge's own
bounded per-call limits.

**Vector fill owner.** Before W8 (or without W8 in the tree), a foreground Index runs W5's fill itself. After W8,
a foreground Index skips the fill only when its `ensure_worker` returned `Running` or `Started`, because a worker
exists that will fill. On `NoSelections`, `NoEndpoint` or a launch failure, that Index runs the fill in the
foreground exactly as before W8, and a later worker resumes from the same `vector_fill_progress`.

Foreground Index, Retain, Prepare and selection/source-registration writers follow the same root-then-writer
order without taking the worker owner lock. No worker waits idle while holding root.lock or writer.lock. There is
no idle exit: the worker ends only by its stop marker, by `stop-backend`/maintenance, or by OS/job termination.

<a id="worker-status"></a>
**Status probe.** `owner.lock` is tested only while holding `worker/start.lock`: lock start.lock, `try_lock`
owner.lock (acquired = not running, then unlock), unlock start.lock. A launch cannot be in progress at that moment,
so a probe never makes a starting worker lose its own lock. Probes:

- `eliot-searchd --worker-status --data-root ROOT [--config-file PATH] [--qdrant-url URL]` (new
  `RootCommand::WorkerStatus`). It opens the root with `open_plain`, calls `ensure_worker`, reads the
  `reconcile_status` row ([CONTROL](../../search-control-redb/FUNCTIONS.md#control-format-version-and-tables-by-program))
  and prints one line on stdout, exit 0:
  `{"worker":"running"|"started"|"no_selections"|"launch_failed","incarnation":"<32hex>"|null,"launch_error":"<CODE>"|null,"last_started_unix_ms":N|null,"last_completed_unix_ms":N|null,"last_error_code":"<code>"|null}`.
  `watch` runs it ([CLI](../../../bins/eliot-search/FUNCTIONS.md#w8-watch-client-cutover)).
- A Search or window terminal with `include_summary` carries the same facts in `QuerySummary.freshness`
  ([protocol](../../search-provider-protocol/FUNCTIONS.md#query-scope-summary)).

Status never stats, hashes or scans the corpus.

<a id="maintenance-stop-sequence"></a>
**Stopped-root maintenance stop sequence (the one sequence).** `stop-backend`, `collect-objects`, `archive-export`
and the exclusive repair stop the worker in this order; every other recipe points here:

1. **Pre-signal, without the root lock.** Run the status probe (under `worker/start.lock`). If a worker is
   running, read `worker/incarnation` and publish `worker/stop` for it. A worker in a long batch sees the marker
   within one stop-poll period, cancels and exits, so the exclusive root becomes free.
2. Acquire the exclusive root: retry the command's exclusive open (`open_plain_with_recovery`) every 25 ms while it
   returns `Busy`, until the caller's deadline. This is the one place where root.lock is polled. Past the deadline,
   return `ROOT_BUSY` and remove the marker written in step 1. Removing it is safe: the worker exits only on an
   exact match and retries nothing.
3. While holding it: if `owner.lock` is still held (a worker started between 1 and 2), publish `worker/stop` for the
   current incarnation. New launches need shared admission, so none can enter now.
4. Wait until `owner.lock` becomes lockable, within the deadline; past it, `WORKER_STOP_TIMEOUT` with nothing
   stopped. Then touch stores (and, for `stop-backend`, stop Qdrant).
5. Clear only the exact stop marker after maintenance completes.

The marker is a stop signal for the existing worker process, not an owner epoch or lease.

### stop-backend (W2)

    eliot-search stop-backend --data-root ROOT [--config-file PATH] [--daemon PATH]
        # owned child: eliot-searchd --stop-backend --data-root ROOT; new RootCommand::StopBackend

Sequence:
1. Open the root with `open_plain_with_recovery` (exclusive) after the worker pre-signal above; `ROOT_BUSY` if an
   operation or window still holds it; nothing is killed.
2. Stop the worker (steps 3-4 above).
3. Drain all request-owner RPC tasks and channels.
4. Take `qdrant/start.lock` and read `qdrant/endpoint`. If the root has no managed-server record, print
   `{"result":"not_managed","server_id":null}`; an explicit `--qdrant-url` server is never stopped. A record already
   `stopped` prints `{"result":"already_stopped","server_id":"<32hex>"}`.
5. Verify the recorded process identity and storage binding
   ([proof](../../../docs/runtime/QDRANT_NATIVE_WINDOWS.md#process-identity-and-ownership-proof)).
6. Run `win32::terminate`, which waits on the process handle and so observes actual exit.
7. Record the controlled stop outcome in the publication obligations
   ([fields](../../search-control-redb/FUNCTIONS.md#managed-server-stop-fields)).
8. Rewrite `qdrant/endpoint` with `"state":"stopped"` and `pid`/`process_creation` null, and release the locks.

Success: one JSON line on stdout, exit 0, `{"result":"stopped","server_id":"<32hex>"}` (or the two results
above). Failure: `{"error":"<CODE>"}` on stderr, exit 2, with these codes:
- `ROOT_BUSY` (mapped from `PlainRootError::Busy`, as verified_query.rs:37 does);
- `WORKER_STOP_TIMEOUT`;
- `BACKEND_STOP_UNCERTAIN`: identity or ownership cannot be proved; nothing is terminated and the endpoint file is
  unchanged;
- `BACKEND_STOP_FAILED`: terminate or wait failed.

Stop does not restart; next-start WAL recovery and exact readback resolve data state. The root owner owns neither
publication state nor a barrier/lease ledger.

Explicit initialization accepts only an absent/empty directory or a recognized empty incomplete layout. It
creates/acquires the stable lock, reclassifies while holding it, publishes the exact init marker, creates the
empty object directory, then calls initialize_plain_control with the original deadline and cancellation flag.
`writer.lock`, `views/`, `qdrant/` and `worker/` are created later by their first users, never by initialization.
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
| storage | absolute path | `<parent>\<id>`, where `<parent>` is the `[qdrant] storage_parent` setting when the store was created, else `%LOCALAPPDATA%\eliot\q`; fixed for the store's life |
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
`qdrant/server.log` receives the child's stdout and stderr; at each spawn, when it is at least 4 MiB (default
diagnostic budget, not a data ceiling) it is renamed over `server.log.1`
([start step 8](../../../docs/runtime/QDRANT_NATIVE_WINDOWS.md#managed-start-algorithm)).

Storage directory `<parent>\<id>` (parent as in the `storage` row; the
[start algorithm](../../../docs/runtime/QDRANT_NATIVE_WINDOWS.md#managed-start-algorithm) step 6 owns the error
codes). `<id>` is five random characters from `[a-z0-9]`, created with `create_dir` (never `create_dir_all` for
the last component), so a collision is `AlreadyExists` and selects another `<id>`, never another root's data. It contains `s\`, `sn\`, `tmp\` (the three paths above) and the owner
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
