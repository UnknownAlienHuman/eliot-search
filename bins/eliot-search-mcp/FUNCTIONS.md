# MCP stdio adapter

> Bounds on sources, objects, results, queries and time stated below describe current code. They are ceilings
> that [W3](../../docs/implementation/README.md#w3) removes; do not keep or extend them. The 8 MiB frame stays as the transport page size.

This binary is the MCP boundary, consuming search-provider-client directly. Current code does not execute the
CLI, open CONTROL, initialize roots, publish, or start Qdrant; it does not reinterpret the daemon's private
u32-length protocol as MCP. W2 adds on-demand start of the packaged Qdrant through the existing daemon owner.

    eliot-search-mcp --data-root ROOT [--daemon PATH] [--qdrant-url URL]

ROOT must be absolute. The default daemon is the sibling eliot-searchd executable.
Today ranked operations require the configured loopback Qdrant URL. W2 adds the packaged root-owned Qdrant
when no URL override is supplied; an explicit `--qdrant-url` remains operator-owned connect-or-error and never
falls back to a managed server. Native paths remain native arguments. Startup, initialize/discovery and
tools/list open no root.

## Actual transport and tools

rmcp with server/macros/transport-io; its reexported schemars
generates closed typed input schemas. Stdout is MCP JSON-RPC only; diagnostics
and explicit --help/--version output use stderr. No custom MCP parser, HTTP
listener, negotiation layer or host configuration writer is installed.

- eliot_search: query, optional limit (default 5, legal 1..64 until W3d), timeout_ms
  (default/max 120000 until W3d), include_source_info (default true).
- eliot_exact: mode raw/decoded_utf8, literal, optional source_ids, limit,
  timeout_ms and include_source_info. Omitted/null source_ids selects all
  published sources before optional `scope` narrowing. Scope accepts an absolute saved `path_prefix`
  and/or `source_class` (primary, documentation, vendor). UUIDs are canonical and unique, and an explicit list
  must name at least one source: [] scans nothing, so it is refused as
  EXACT_EMPTY_SELECTION by the published minItems schema, by the adapter
  preflight and by the core request validator. The same bound applies to
  the nested window Raw/DecodedUtf8 selections.
- eliot_window_open: query in the existing WindowQuery mode/request shape,
  page_size (default 16, 1..64 until W3d), ttl_ms (default/max 120000 until W3d), timeout_ms and
  include_source_info.
- eliot_window_continue: window_handle, page_size and timeout_ms.
- eliot_window_expand: window_handle, item_index, explicit before_bytes and
  after_bytes, timeout_ms. Returns the two new verified ranges beside the original
  item. The total span including the anchor is at most 65536 bytes.
- eliot_window_cancel: window_handle and timeout_ms. Cancels correlated active
  work without closing a healthy emitted prefix. If no request is active, it
  reports cancel_requested=false; a race reports the actual observed outcome.
- eliot_window_close: window_handle and timeout_ms. Closes all context and
  observes SDK finish/reap before a successful response.

WindowOpen publishes the complete nested query object inline through the schema generator with rmcp's JSON Schema 2020-12 deserialize settings. Its tool description
includes this valid call:

```json
{"query":{"mode":"search","request":{"query":"TEXT","limit":1}},"page_size":1}
```

`query` is an object with `mode` and `request`; `limit` belongs inside `request`.
The generated branches retain the same required fields, closed objects, bounds,
defaults and nullable source selection. The DTO, parser and handler are unchanged;
a string containing JSON is still invalid. This metadata clarity change does not
establish that any host dropped schema definitions.

Query/literal UTF-8 byte bounds, source selection, framing and evidence validation
remain at the existing protocol/SDK boundary. The small UUID-count preflight is
derived from the existing core request-frame byte ceiling, not a new corpus quota.
The nested query limit also defaults to 5. Unsupported selectors are not added to
ranked Search.

Current Exact `scope` is path/class metadata over the pinned root-wide source inventory. W4 adds stable
CollectionId selection and membership-aware catalogue/Exact behavior; do not treat a collection display name,
path or class as its identity, nor widen an unknown/empty membership filter. Current code has no named collection
registry.

<a id="selected-tools"></a>
## Selected tools and inputs (W1, W3d, W4, W6)

Names are fixed; schemas are closed objects. `timeout_ms` is the caller's deadline (default 120000, no maximum
after W3d; today at most 120000). Search/Exact bounds above stay current until their slice lands.

**W3d widening in [server.rs](src/server.rs).** `SearchArgs.limit`, `ExactArgs.limit`, `OpenArgs.page_size` and
`ContinueArgs.page_size` become `u32` with `#[schemars(range(min = 1))]` (no maximum); `default_limit() -> u32` stays
5 and `default_page() -> u32` stays 16. `ExpandArgs.item_index` becomes `u64`. `ttl_ms` and every `timeout_ms` keep
`u64` and lose `max = 120_000`; `budget` drops its `MAX_REMAINING_MS` check and `default_ttl()` returns 120000
directly. The MCP `limit` maps to the frame `page_size` of the first page.

| Tool | Slice | Input |
|---|---|---|
| `eliot_search` | W3d/W4 | `{"query": string \| "query_ref": Target, "mode"?: "passages"\|"documents", "scope"?: {"collections"?: [name], "collection_ids"?: [uuid], "path_prefixes"?: [dir], "classes"?: [class]}, "limit"?: u32 (default 5, no maximum), "timeout_ms"?, "include_source_info"?}`. Exactly one of `query`/`query_ref`; an empty list inside `scope` means Empty. `limit` is the first page size; further pages use `eliot_window_*` |
| `eliot_exact` | W3d/W4 | existing fields, plus `literal_ref`, `collections`, `collection_ids` |
| `eliot_read` | W1 | `{"targets": [{"read_ref", "start", "end"} \| {"read_ref", "line_start", "line_end"}], "timeout_ms"?}` ([contract](../../crates/search-query/README.md#first-public-contract)) |
| `eliot_inspect` | W6 | `{"origin": {"kind": "scope"\|"path"\|"ref", …}, "include"?: [token], "view"?, "page_size"?, "after"?, "timeout_ms"?}` ([shape](../../crates/search-query/README.md#inspect)) |
| `eliot_follow` | W6/W10/W11 | `{"origin": {"kind": "record"\|"range"\|"commit", …}, "relations"?: [kind], "direction"?, "scope"?, "view"?, "page_size"?, "after"?, "timeout_ms"?}` ([shape](../../crates/search-query/README.md#follow)) |

Example `eliot_inspect` call and `eliot_follow` call:

```json
{"origin": {"kind": "ref", "read_ref": "r1:1:2048:9f3c…", "start": 120, "end": 480}, "include": ["container"]}
{"origin": {"kind": "record", "read_ref": "r1:1:2048:9f3c…", "record": {"kind": "link", "index": 3}}}
```

`query_ref`/`literal_ref` are Read targets resolved by the daemon through the retained reader and staged into the
request pages; the outer 16 MiB RPC cap is unchanged and does not limit them. Results carry `read_ref` fields
that go straight into `eliot_read`/`eliot_inspect`/`eliot_follow`.

<a id="read-ref-rendering"></a>
## Read refs in output (W1)

W1 adds `read_ref` next to each emitted `prepared`/range, in the MCP adapter only; the daemon wire is unchanged.
The adapter serializes the validated Terminal and inserts the field before the text block is built, so the one
text block stays the single result copy:

```json
{"kind": "hit", "rank": 1, "evidence": {"…": "…", "prepared": {"version": 1, "kind": "prepared", "digest": "9f3c…", "bytes": 2048}, "start": 100, "end": 900},
 "excerpt": {"start": 120, "end": 480, "text": "…"}, "read_ref": "r1:1:2048:9f3c…"}
```

`read_ref` = `read_ref_of(&evidence.prepared)` from the SDK (one implementation shared with the CLI); the range to
read is `excerpt.start/end` (Search), `representation_start/end` (DecodedUtf8 match) or the unit `start/end`.
Raw Exact items and gaps have no `read_ref`. Window items and expansions get it the same way. The compact
model-facing projection below is **not** part of W1: it is a separate, optional item and the full Terminal
JSON stays the default until it lands.

<a id="persistent-query-child"></a>
## Persistent query child (W5)

Today every Search/Exact/window call spawns its own `eliot-searchd` and the SDK reaps it before the tool result is
returned, so an embedding model would be cold-loaded per call. W5 keeps one child for Search:

| Aspect | Rule |
|---|---|
| What persists | One `eliot-searchd --session-stdio` child owned through an `OwnedQuerySession`; it holds only the loaded model/tokenizer and reusable query encodings, never a root guard or view between windows |
| Start | Lazily at the first `eliot_search`/`eliot_window_open` of the MCP process (startup, initialize and tools/list still open no root and spawn nothing). `eliot_search` is `Open` → first page → `Close` on that child; `eliot_window_*` keep the window open between calls |
| Reuse | After `Closed`/`Expired` the session is idle and reusable ([SDK](../../crates/search-provider-client/FUNCTIONS.md#selected-sdk-additions)); the model stays loaded |
| Exit / restart | If the child exits while idle, the next call discovers it (`ChildExited`) before sending and spawns a new one. If it exits during a request the call returns a typed failure (`MCP_QUERY_CHILD_EXITED`) with the SDK's normal cleanup; the request is not replayed, an open window's handle becomes invalid, and the next call starts a fresh child |
| Shutdown | stdin EOF, `shutdown` or RPC teardown run the existing cancel → finish → reap path; an idle child ends with the MCP process. No idle timer, no maximum lifetime |
| Concurrency until W3a | The single `Semaphore(1)` admission permit (`MCP_ROOT_BUSY`) is unchanged: it is held for the whole call, so at most one child is ever in use and one child suffices. One-shot Exact/Read/Inspect/Follow keep short-lived children (no model) under the same permit |
| After W3a | Admission becomes shared for reads. W3a deletes the `admission` `Semaphore::new(1)` (server.rs:500) and its permits. It replaces the single `eliot-mcp-query` thread and its `sync_channel(1)` (server.rs:502-516) with one joinable `std::thread` per one-shot call, which builds its own QueryClient/child exactly as a job does today and is joined before the tool result. Windows keep their own owner. Once W5 lands, keep a free list of idle persistent children for Search: a call takes one or spawns another, and returns it afterwards; each extra child loads the model once. A daemon `ROOT_BUSY` (exclusive maintenance holds the root) is returned as `MCP_ROOT_BUSY` |

Touchpoints: the query worker loop and `one_shot` in [server.rs](src/server.rs) (replace the per-job
`QueryClient::new()` for Search with the free list), `OwnedQuerySession` in the client, daemon `--session-stdio`
accepting `Open` after `Close`. One-shot CLI work stays cold.


## Evidence, summary and saved source hints

One-shot results include the entire actual validated Terminal: evidence items,
short ranked excerpts or literal Exact results, immutable citations, scan/gap/completeness facts
and the pinned corpus summary. No statistics-only replacement, lossy byte decode,
live-path fallback or unverified text truncation is used.

The MCP result contains one text ContentBlock holding the FULL validated SDK JSON (W1 adds `read_ref` fields, see [Read refs in output](#read-ref-rendering)).
There is no second full structuredContent copy. All supported clients can consume
this text-compatible result. Core Failed is a tool error with its typed terminal;
metadata Unavailable inside a valid summary is still a valid evidence result.
Core Cancelled remains a typed outcome, not a CLI exit 130 or fabricated absence.

The MCP sets QueryClient::set_include_source_info(true) by default and forwards
the corresponding flag on Open. SourceInfo is preserved from the core's same-view
captured-source projection. saved_path_hint is retained location metadata;
live_status=not_checked is not a claim that the file still exists or is unchanged.
Annotation unavailability does not replace valid evidence. There is no second
source-info RPC or CONTROL helper in this adapter.

## Next model-facing projection

The full Terminal JSON above is current behavior, and W1 keeps it (only adding `read_ref`); this compact projection is a separate item that no program requires. The planned
[navigation/read path](../../crates/search-query/README.md#next-slice-direct-retained-read) supplies project purpose
and reading cues from ordinary sources, scoped outlines/links and direct retained text. The core owns selection,
structure and verification; MCP does not add its own reasoning loop or project map.

Present enough source-backed meaning to choose the next read: a relevant authored cue or verified excerpt can be
more useful than a list of paths. Share source headers, expose copyable exact read refs, preserve actual result
units and gaps, and omit irrelevant internals. A named section/definition or use site carries the core's complete
Read arguments; line-to-byte conversion is not agent work. Do not duplicate text and structured copies of a result.
Current Search excerpts/counts and window anchors retain their meaning; a Read addition does not require their
replacement with document cards. Metadata-only locations never pretend to be verified quotations.

Expose the core's composed Inspect outcome rather than a tool for each path/outline/cue helper. Tool descriptions
state when to choose Inspect, Search, Read or Follow without imposing a fixed sequence. Returning a wrapper hit
should make inspecting its enclosing part or siblings possible without loading every sibling body.

Ship the ref emitter and actual reader together. Keep real transport paging/remainders visible, with no silent
loss of requested work. Count actual host/schema overhead and every follow-up read in the task comparison.
Update schemas/examples and the packaged Skill when handlers exist. This page does not deliver the new tools or
prove context savings.

## Ownership, cancellation and shutdown

One ordinary joinable thread runs synchronous QueryClient calls outside Tokio's entered context. Today that
worker is persistent as a thread only: each job creates a fresh QueryClient/runtime and a fresh owned
`eliot-searchd` child, the SDK validates the full reply, drains both output EOFs and observes child wait/reap
before the tool result is produced. Tokio spawn_blocking is not used to construct QueryClient. The idle thread
holds no root or child. The selected [persistent query child](#persistent-query-child) changes this for Search only.

One joined asynchronous window owner holds OwnedQuerySession only after explicit
Open, services data and separate bounded Cancel control, and polls next_reply
during idle expiry. Current code admits one process-local window per configured root;
other local rooted work refuses Busy rather than queuing unbounded work. W3 removes the single-operation
admission permit for concurrent read calls while preserving one writer/maintenance gate. Handles
are opaque epoch-plus-sequence strings: w followed by 32 lowercase OS-random hex
digits, a hyphen and the nonzero sequence. A new process/stdio connection obtains
a fresh epoch before workers start. Handles have no durable/replay or RootId meaning.

The original SDK window TTL is not renewed. Only an explicit window retains the
root between tools today. Close bypasses the data queue; Cancel does not impersonate
Close. MCP RPC cancellation/deadline/abandonment closes its window and awaits
settled cleanup, whereas the explicit window_cancel tool preserves healthy
context when the correlated core cancellation does so. SDK local command
rejection preserves a healthy window.

The window owner submits data, Cancel and Close through the same SDK session.
It settles normal data replies during the loop. On exit it finishes and reaps
the session, settles remaining replies, clears the matching slot and publishes
completion before releasing admission.

A bounded raw stdin pump observes EOF independently of rmcp's writer/close mutex.
It does not parse MCP. Exhausting its existing-16MiB-derived byte queue fails the
connection instead of silently dropping input and continuing. EOF/output failure
signals cancellation, then the actual query-thread join and SDK window finish/reap
run without awaiting blocked MCP output. Only after successful product cleanup may
standard-stream transport tasks and Tokio blocking-stdio teardown be time-bounded.
A timeout/drop is never evidence that product children exited. Cleanup failure
remains failure and supplies no positive bounded-teardown claim.

Every outgoing SDK JSON-RPC message is measured with the same Serde serializer as
rmcp's codec, including the real ID, result/error, repeated text escaping and final
newline. The existing 16MiB RPC ceiling is not raised. A valid full tool response
that cannot fit returns isError=true with text JSON {"error":"MCP_RESPONSE_TOO_LARGE"}
after the affected window has closed and SDK cleanup settled. No item/page clipping,
completeness downgrade or fake partial success is produced. If even that error with
the same ID cannot fit, the connection fails after product cleanup rather than
emitting an oversized or malformed line.

Current query and Exact literals arrive inline in one MCP JSON-RPC call and remain
subject to that outer 16MiB cap. Planned W3d removes the semantic 4096-byte
query/literal limit without raising the RPC cap: callers can use `query_ref`,
`literal_ref` or a batch-manifest reference to already-retained text, which the
common retained reader verifies and streams into staged provider request pages.
The CLI accepts file/stream input for large payloads. These reference/input-page
routes are not implemented tools or commands; they add no generic upload service
and preserve the exact referenced ranges and request remainder.

One ephemeral pending window-data delivery slot holds the real request ID and
cleanup binding through the actual SDK send/flush. Further window data refuses
MCP_WINDOW_DELIVERY_IN_FLIGHT while that response is outstanding; Cancel and Close
remain independently serviceable. A real cancellation notification after private
window advance closes that exact window. If rmcp suppresses the response before
transport send starts, the notification callback itself awaits actual window
cleanup and then releases delivery admission. The send-start transition and
cancellation use the same mutex; once send has started, only the transport releases
admission after settlement or connection fail-stop. A potentially partial outer write fails
this connection; no error is appended to an uncertain JSON line. Local flush is
not peer acknowledgement. An uncertain delivery offers no replay or skipping of
an unseen page. Qdrant and foreign processes are never terminated.

## Checks

After CORE_HINTS_READY and a common source freeze, the integration owner runs the
smallest locked check/strict Clippy for this bin, protocol/client and actual
CLI/daemon consumers. Native MCP handshake/tool/evidence, Cancel/Close/TTL/EOF
and client-registration qualification are separate execution evidence. This
recipe does not claim those gates or installed client configurations passed.

## Automatic freshness (planned W8)

On a rooted MCP operation (Search or window Open), the operation's `eliot-searchd` child ensures one internal
background mode of the same executable is running, while that child holds its root guard. The MCP process itself
never opens the root or spawns the worker ([the one launch rule](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#who-launches-the-worker)).
`worker/start.lock` serializes launch; the worker owns exclusive `worker/owner.lock` for its full lifetime,
including idle periods. A launcher that finds it held returns without spawning and never attaches to or inherits
its pipes. This is distinct from W3's `writer.lock` and W2's `qdrant/start.lock`, and adds no MCP tool, public
daemon command, socket or supervisor platform.

The worker runs the existing bare-Index path over the stored admissions on its interval, holding the shared root
and writer lock only for a real batch (a has-work check runs under the shared root alone);
`worker/owner.lock` prevents a second poller. No active-client registry is
required. It stays available after the initiating MCP call or connection exits until explicit stop or stopped-root
maintenance, which follows the [one stop sequence](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md#maintenance-stop-sequence):
pre-signal without the root lock, exclusive root, re-signal, verified exit and lock release, then stores or the
verified owned Qdrant process. See the [central W8 contract](../../docs/implementation/README.md#w8) and
[CLI owner recipe](../eliot-search/FUNCTIONS.md#root-owned-freshness-worker).

W5 reuses the loaded embedding runtime in the root worker for corpus work and in the
[persistent query child](#persistent-query-child) for warm queries. One-shot CLI work stays cold-loaded.
Model/profile compatibility and cached input identity belong to W5; there is no separate shared-model service.
Today no child persists: the query worker is a thread, and it builds a fresh QueryClient/runtime and a new
`eliot-searchd` child for every call (server.rs `QueryClient::new()` inside the job loop).

W3/W4 results retain source failure distinctions. A path with no safely acquired body is a metadata-only
catalogue item, never an empty text body or fabricated citation. If bytes were retained but representation is
unsupported or preparation failed, the source card binds only that real Source ObjectRef and processing status;
it still has no text excerpt or Read range. Acquisition failure, unsupported representation and preparation Gap
remain separate. Partial inventory cannot prove absence or return a complete negative; current Index may abort
on incomplete observation, while per-source status/publication is planned W3 behavior.
