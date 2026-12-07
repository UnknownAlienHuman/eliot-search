# CLI — one owned daemon operation

> Bounds on sources, objects, results, queries and time stated below describe current code. They are ceilings
> that [W3](../../docs/implementation/README.md#w3) removes; do not keep or extend them. The 8 MiB frame stays as the transport page size.

The CLI owns local help/version, native argument capture, daemon selection, owned-child completion and safe bounded output. Root, retention, preparation and publication retain their argv operation path; search uses the serviced framed query child.

<a id="capture-and-dispatch"></a>
## Index and refresh

    eliot-search index [PATH] --qdrant-url URL [--data-root ROOT] [--config-file PATH] [--daemon PATH]

Initialize a new root once with initialize-data-root. PATH admits and refreshes only that explicit File/Tree;
bare index reloads all stored admissions in the new process and refreshes the unique union. Explicit File wins
over Tree ignores; overlap is processed once. Admission/kind persist through deletion/re-add. Bare index with
no admissions returns INDEX_SELECTION_REQUIRED; old retain-file rows are not inferred admissions.
The owned child uses one guard/deadline and typed retain/prepare/publication helpers. Only confirmed absence
removes the source from the current selected inventory; an ignored still-present source remains. Link/incomplete
observations currently fail the refresh. Named collection membership and per-source failure publication are
planned in W3/W4; current admissions are one root-wide union.
Unrelated unprepared current rows still cause PUBLICATION_SOURCE_NOT_PREPARED. Success is the closed
index/refreshed result; use search for cards. Unchanged key/ObjectRef preserves logical revisions/collection.

## Foreground watch

### Current behavior (until W8 cutover)

    eliot-search watch [--interval-ms N] --qdrant-url URL [--data-root ROOT] [--config-file PATH] [--daemon PATH]

Admit selections first with index PATH. Watch takes no PATH and starts one owned bare-Index child per iteration.
Default interval is 30000 ms; N must be positive. Each iteration gets one original 120-second budget before
path/process/pipe setup. Sleep begins only after that child, its stdout/stderr and cleanup/report output finish,
so work never overlaps the next watch iteration. Ordinary iteration errors are reported and the loop continues;
fatal signal/cleanup/output failures stop it.

[app/watch.rs](src/app/watch.rs) retains at most 64 KiB per child stream while continuing to drain excess.
Ctrl-C is serviced during active work, output and sleep; native active/sleep stops exited 130. Closing the held
owner stdin asks Index to unwind cooperatively. Failed cleanup cannot be described as observed child exit.
The internal --index-owner-stdio flag is used only by this owner, not a second public query protocol.
Today Qdrant remains operator-owned; watch is a foreground process, not an installed service or root-wide
poller election. This one-bare-Index-child-per-iteration loop remains the current behavior until W8 lands. The
`writer.lock` planned by W3 serializes publication effects; it does not elect a long-lived watch loop.

<a id="root-owned-freshness-worker"></a>
## Root-owned freshness worker (planned W8)

W8 adds one on-demand owner per data root for automatic CLI/MCP freshness. The worker is an internal background
mode of the existing `eliot-searchd` executable, not a new public CLI command, socket, RPC service or supervisor
platform. W8 adds `worker/` to the allowed root layout. The CLI itself never opens the root or spawns the worker:
the `eliot-searchd` child of an Index, Search, window Open or `watch` status call launches it while that child
holds its root guard ([the one launch rule](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#who-launches-the-worker)).
`worker/start.lock` serializes launch; the worker owns exclusive `worker/owner.lock` for its entire lifetime,
including idle periods. A launcher that finds `owner.lock` held returns `Running` without spawning; it never
attaches to or inherits the running worker's pipes. These locks are distinct from W3's `writer.lock` and Qdrant's
`qdrant/start.lock`.

The worker reconciles by running the existing bare-Index path (`index_sources`) over the stored admissions every
`[worker] interval_ms`, using the existing CONTROL desired-state and pending-preparation rows; it adds no queue or
second store. Every interval it runs a has-work check under the shared root without writer.lock. It takes
writer.lock only for a real batch or for one short status write, and holds nothing while idle
([worker loop](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#w5w8-worker-lifetime-and-stopped-root-maintenance)). There is
no active-client registry. The worker remains available after the initiating command exits until explicitly
stopped or stopped by maintenance.
One-shot CLI work stays cold-started; MCP reuses its existing persistent query worker for warm query-model use.
W5 owns model/profile identity and reuse; do not add a separate common model service.

### W8 watch client cutover

After W8, `watch` ensures that the root-owned worker exists, then waits for or observes progress from that same
worker through existing root-owner/CONTROL state. Concretely, every `--interval-ms N` (default 30000) it runs
one owned child, `eliot-searchd --worker-status --data-root ROOT [--config-file PATH] [--qdrant-url URL]`, keeping
today's per-child 120-second budget, stream capture and Ctrl-C handling in app/watch.rs. That child launches the
worker if needed and prints one status line
([format](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#worker-status)). `watch` prints the line
whenever it differs from the previous one. Here `--interval-ms` is only the polling period of this foreground
client; the worker's own reconcile interval is the `[worker] interval_ms` setting. It must not spawn a bare-Index child per interval or run an
independent reconcile loop, even when another CLI/MCP client already started the worker. Ctrl-C stops the
foreground watch client's wait and returns its signal status; it does not terminate the shared worker. The worker
continues under its root-owner lifetime until a supported explicit stop or stopped-root maintenance. Do not add a
worker-specific socket, control transport, or direct process-kill path.

`stop-backend` and every other stopped-root maintenance command stop the worker by the
[one stop sequence](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#maintenance-stop-sequence):
1. pre-signal: write the incarnation-bound stop marker without the root lock, so a worker in a long batch cancels;
2. acquire the exclusive root;
3. re-signal a worker that started in between;
4. wait for verified worker exit and `worker/owner.lock` release;
5. only then touch stores or stop the verified owned Qdrant process.

There is no inverse lock order. A dead/stale owner marker is not proof of process exit; process identity and lock
release are checked before reusing root/backend state. Until W8 lands, there is no client-triggered persistent
worker; the only periodic refresh loop is the manually started foreground `watch` command.

## Syntax

- eliot-search retain-file --file PATH [ROOT] [--data-root ROOT] [--config-file PATH] [--daemon PATH]
- eliot-search prepare-source --source-id UUID [--unit N] [ROOT] [--data-root ROOT] [--config-file PATH] [--daemon PATH]
- eliot-search publish-prepared --qdrant-url URL [ROOT] [--data-root ROOT] [--config-file PATH] [--daemon PATH]
- eliot-search search --query TEXT [--limit N] [--source-info] --qdrant-url URL [ROOT] [--data-root ROOT] [--config-file PATH] [--daemon PATH]
- eliot-search exact --raw|--decoded-utf8 --literal TEXT --data-root ROOT [--source-id UUID] [--limit N] [--source-info] [--config-file PATH] [--daemon PATH]
- Existing root operations remain available.

These lines document current argv, where ranked operations require `--qdrant-url`. W2 allows it to be omitted
for the root-managed packaged endpoint; an explicit URL remains operator-owned connect-or-error with no
managed-server fallback. `stop-backend` is a planned W2 operation, not a current CLI command; its argv, sequence
and output are in the [root owner](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#stop-backend-w2).

The CLI forwards --file as the daemon's native --source-file argument. Root settings keep their existing precedence and native path handling. It does not open the root or source file itself.

<a id="selected-commands"></a>
## Selected commands (W1, W3d, W4, W6, W10, W11)

Common settings (`--data-root`, `--config-file`, `--daemon`, default 120 s deadline until W3d, then `--timeout-ms N`
with no maximum) and the owned-child/Ctrl-C path are those of Search. Each prints the validated terminal as one JSON
document; `--source-info` applies to `search`/`exact` only.

| Command | Slice | Shape |
|---|---|---|
| `eliot-search read REF (--range START END \| --lines FIRST LAST)... [REF ...]` | W1 | [Read contract](../../crates/search-query/README.md#first-public-contract); exit 0 / 3 as defined there |
| `eliot-search search --query TEXT [--limit N] [--documents] [--collection NAME]... [--collection-id UUID]... [--path-prefix DIR]... [--class primary\|documentation\|vendor\|history]... [--query-file PATH\|-] [--source-info]` | W3d/W4 | `--limit` is the first page size (default 10, no maximum after W3d); `--query-file` streams the file as staged input; repeated scope flags add entries and cannot spell an empty list; `--query` and `--query-file` are mutually exclusive |
| `eliot-search exact ... [--literal-file PATH\|-] [--collection NAME]... [--collection-id UUID]...` | W3d/W4 | same staging and scope flags |
| `eliot-search inspect (--path P [--collection NAME] \| --ref REF [--range S E \| --lines A B] \| --scope) [--include TOKEN]... [--view NS:SEQ] [--page-size N] [--after C]` | W6 | [Inspect shape](../../crates/search-query/README.md#inspect); `--scope` takes the same scope flags as `search`; prints `view` as `NS:SEQ` echo input |
| `eliot-search follow (--ref REF --link N \| --ref REF --range S E \| --commit REF) [--relation KIND]... [--direction in\|out] [--view NS:SEQ] [--page-size N] [--after C]` | W6/W10/W11 | [Follow shape](../../crates/search-query/README.md#follow) |
| `eliot-search collection add NAME PATH \| rename OLD NEW \| remove NAME \| list` | W4 | defined by the [source recipe](../../crates/search-source/README.md#catalogue-collections-and-source-outcomes); `search` and `inspect` only reference names |
| `eliot-search history add COLLECTION PATH \| remove COLLECTION PATH \| list` | W11 | defined by the [history recipe](../../crates/search-source/README.md#history-acquisition) |
| `eliot-search prepare-source --source-id UUID [--unit N] [--structural-profile N] [--extraction-profile N] [--relation-profile N] [--retry]` | W6/W7/W9/W10 | profile ids and `--retry` as the [preparation recipe](../../crates/search-prep/README.md#settings-fields) defines; the daemon form `eliot-searchd --prepare-source` takes the same flags |

Exit codes: 0 complete; 2 failure or local rejection (existing); 3 an unfinished page or per-item outcome that is
not complete (`partial`, `unavailable`, `invalid_range`, `next` present, `ambiguous`, `not_found`); 124 deadline
(existing); 130 Ctrl-C. `read` argv parsing is in the [Read contract](../../crates/search-query/README.md#cli-read-parsing).

**Name clash resolved.** The existing root operator command `inspect-data-root` (`RootCommand::Inspect`, argv
`--inspect-data-root`, [app.rs](src/app.rs)) is unrelated to content `inspect`. Rename the enum variant to
`InspectDataRoot` when `inspect` is added; the CLI spellings `inspect-data-root` and `inspect` are distinct
commands, and the help text lists both. Daemon side: content frames use `ClientFrame::Inspect`; the root dispatch
keeps `RootCommand::InspectDataRoot`.

<a id="read-ref-rendering"></a>
**Read refs in output (W1).** The CLI, like MCP, adds `read_ref` next to each emitted `prepared`/range after
validation and before printing; the daemon wire and window caches are unchanged. The value is
`read_ref_of(&evidence.prepared)` (Search hits and gaps, window items and expansions) or of `prepared`
(DecodedUtf8 matches); Raw Exact items have none. `read_ref` plus the printed `excerpt.start/end` (or
`representation_start/end`) is a complete `read` argument pair. The compact projection described below is not
part of W1.

## Raw Exact

    eliot-search exact --raw --literal TEXT --data-root ROOT [--source-id UUID] [--limit N] [--config-file PATH] [--daemon PATH]

This FIRST RAW command uses the existing --search-stdio child with RawExactRequest and no Qdrant endpoint.
The nonempty UTF-8 literal (at most 4096 bytes) is matched literally over undecoded retained Source objects.
Omitted source ID selects all committed published sources, including Empty/PreparationGap inputs; a supplied
UUID must belong to that pinned inventory. An explicit selection must name at least one source: an empty
selection scans nothing, so its completeness and complete-negative answers would be vacuously true over no
bytes, and the request is refused as EXACT_EMPTY_SELECTION. Current unpublished inputs and live files are not
consulted.

Optional --source-info adds each emitted item's saved locator from the same pinned view. Without it the output
identifies sources only by UUID, digest and byte offset, which names no file an operator can open. The locator
is retained registration metadata with live_status not_checked; it is never a claim that the path still exists
or still holds these bytes.

Output carries generation, source/ObjectRef/revision bindings, exact raw byte ranges and bytes_hex. N bounds
whole emitted match/gap items to 1..64; full scan counters continue beyond that prefix. OutputLimit does not
imply incomplete scanning. Missing Source is an explicit Gap; corruption fails. Complete negative requires a non-empty
selection with all its objects verified/scanned, zero matches and no missing input. Scanning an empty
population is never a proven absence. The total frame remains 8 MiB.
This is not arbitrary byte-needle syntax, a decoded/extracted mode or a reusable window/expansion locator.

## Retained DecodedUtf8 Exact

    eliot-search exact --decoded-utf8 --literal TEXT --data-root ROOT [--source-id UUID] [--limit N] [--config-file PATH] [--daemon PATH]

--decoded-utf8 and --raw are mutually exclusive. This command scans the real SAVED Prepared UTF-8 representation
and verified retained Source with an identity byte map; it does not decode/reprepare live or raw input on demand.
Output carries Source/Prepared refs, both byte ranges and exact matching text, including retained BOM/CRLF.
Matching spans the full representation across stored unit boundaries. No Qdrant endpoint is required.

The literal/source selection/output bounds remain 4096 UTF-8 bytes, at most 64 items and 8 MiB total framing.
An explicit selection must name at least one source, exactly as for Raw Exact, and --source-info adds the same
saved locators. PrepGap or missing input/artifact produces an explicit representation gap; corruption fails.
Output cuts do not stop the scan, and gaps prevent complete negative, as does an empty scan population. The connected session command uses the
[window owner](../../crates/search-query/search-continuation/FUNCTIONS.md); its qualification is scoped there.
There is no extracted producer/route or arbitrary non-UTF-8 needle syntax.

## Archive export

    eliot-search archive-export --archive-path OUT [ROOT] [--data-root ROOT] [--config-file PATH] [--daemon PATH]

Use a supported current root with a served generation and a fresh non-overlapping OUT under an existing
non-reparse parent. The owned child creates a plain non-runnable archive, verifies the copied closure and
publishes archive.complete last. It returns the closed archive-export/complete summary with generation,
objects and control_bytes. No backend connection, source re-read from live paths or import is performed.
A partial/missing/forged marker does not make the archive an ordinary root. Import uses the separate command below.

## Archive import

    eliot-search archive-import --archive-path ARCHIVE --data-root DEST --qdrant-url URL [--retry] [--daemon PATH]

The owned daemon verifies the complete archive and whole SERVED baseline before destination effects, initializes
fresh DEST, copies selected retained objects and publishes under fresh backend identity. It preserves portable
Source/preparation facts; no desired-state mixing, live fallback or implicit preparation. The closed complete
response carries generation/collection/source_count/gap_count/point_count/page_count. Normal use refuses an
incomplete import. --retry resumes only the same archive/canonical destination binding; it does not adopt a
populated markerless root. See the [import owner](../../crates/search-runtime/search-retention/FUNCTIONS.md#explicit-restoreimport-into-a-fresh-destination).

## Retained result

The daemon returns one bounded JSON line only after the source object has been read back and the current source row committed. The CLI validates the operation, random namespace/source IDs, nonzero revisions, source ObjectRef version/kind/digest/length, native file-key shape, and the verified-readback marker before printing it.

Source bytes remain in the immutable object store and are available through read_object. Retention alone does not create preparation or search evidence.

## Prepared result

prepare-source selects an already-retained SourceId. The daemon reads verified retained objects without opening the live source path, stores the complete UTF-8 representation and unit ranges, and commits its guarded current outcome. The response reports the stored artifact, input/settings/revisions and one complete selected unit with text, byte and logical-line ranges. N is a zero-based ordinal, default 0. A real empty artifact has zero units; a bound Gap has a reason and no artifact/unit. Missing or corrupt objects remain errors.

The first argument parse preserves source ID and ordinal for response validation. Never infer them again by scanning forwarded raw arguments: native path values may legally equal --source-id or --unit. The prepared response validator checks against that parsed request.

The preparation stdout allowance is 397312 bytes: six-byte worst-case JSON escaping for a full 64 KiB unit plus 4096 bytes of metadata/framing. It does not shrink unit settings or truncate text. Root/retention stdout and child stderr keep their 64 KiB bounds; owned-child deadline, kill and reap behavior remains.

The [native Windows pipe test](src/app/pipe_deadline_tests.rs) uses the same process capture owner with a
three-second deadline and a real descendant holding both pipes. The production CLI supplies its original
120-second command deadline.

This is stored text readback, not a query, Qdrant index or citation. See the [daemon recipe](../eliot-searchd/FUNCTIONS.md), [Source recipe](../../crates/search-source/README.md) and [registry](../../docs/audit/ANALYSIS_REGISTRY.md#evidence-status) for owner boundaries and exact binary/library evidence.

## Publication result

publish-prepared captures all retained sources and matching preparation outcomes, builds or verifies the fixed
physical generation and reports only after current commit and complete publication/recovery snapshot validation.
The closed JSON response contains operation/state, collection/generation and source/Gap/point/page counts.
Publication accepts no --query/--limit and returns no user hits. The independent saved-point canary remains.

Only an explicit same-host loopback gRPC URL is accepted; the ordinary local port is 6334. The operator starts
Qdrant (stable 1.20 or later). An existing optional key comes from ELIOT_QDRANT_API_KEY, never argv/output. The existing 135168-byte
publication stdout cap is a bound, not a requirement to fill it or return nominations.
[Publication](../../crates/search-index-qdrant/search-publication/FUNCTIONS.md#current-q1-consumer) and
[CONTROL](../../crates/search-control-redb/FUNCTIONS.md#publication-state-and-snapshot) own readiness/current/evidence.
Backend/current failures remain errors, not successful empty results.

## Read-only search

The ranked Search route's first parse preserves query/limit and native child settings.
TEXT is 1..4096 UTF-8 bytes without NUL; N defaults to 10 and is 1..64. The CLI constructs QueryClient outside
an async context, enables its Ctrl-C listener before spawn and sends SearchRequest to --search-stdio with
remaining duration sampled at send. It prints only a complete validated correlated terminal after owned-child
exit/reap; untrusted text/diagnostics pass through safe JSON presentation.

Optional --source-info is the only output selector on this route; it adds each hit's saved locator from the
pinned view. It is a client-side request, never forwarded as a daemon setting, and is rejected on any other
command.

Current Search/Raw/DecodedUtf8 QueryClient calls request QuerySummary by default; CLI session Open enables it
too. No --summary flag is added. One-shot Terminal.summary and session WindowSummary.corpus expose published/
selected counts and preparation gaps, with Known CONTROL wanted/lag or typed Unavailable. This is not live-FS
freshness. Metadata-only observation failure preserves valid results; evidence corruption still fails. Session
pages retain the original cached header. Legacy omitted/false wire requests keep their earlier shape.

A hit contains a verified excerpt of at most 512 UTF-8 bytes with its own range, original rank/finite score and
the enclosing stored unit's immutable citation:
generation/point, source namespace/ID, input/prepared ObjectRefs, unit and byte/line ranges/boundary facts.
Missing returned objects are explicit gaps; integrity/routing errors fail. Newer preparation cannot replace
the published binding. Search does not publish, reprepare, scan the source corpus or open live paths.

The [protocol](../../crates/search-provider-protocol/FUNCTIONS.md#framing-and-bounded-output) caps the entire
u32-LE/JSON terminal at 8 MiB and emits only whole cards. OutputLimit reports an omitted tail without truncating
excerpt text or inventing completeness. The [client](../../crates/search-provider-client/FUNCTIONS.md) owns serviced
I/O, cancellation and one observed child wait/reap. Publication's argv output allowance is not this frame budget.

The planned [navigation/read path](../../crates/search-query/README.md#next-slice-direct-retained-read) adds
known-ref reads and useful purpose/structure/link output through the common core. Preserve the current Search
count/window meaning. Compact rendering shares source headers and keeps exact locations, reading cues and real
failures; it must not hide unfinished requested work. Current full Terminal JSON remains implemented.
