# One native owned-child query

## Public consumer

`QueryClient::new()` constructs one Tokio current-thread I/O runtime outside an async context.
`query_owned_child(&mut self, executable: &Path, args: &[OsString], request: SearchRequest,
deadline: Instant, cancelled: &AtomicBool)` returns QueryCompletion or content-free ClientError.
raw_exact_owned_child has the same ownership/deadline arguments with RawExactRequest and returns the same
QueryCompletion. Both methods use the serviced child I/O/reap owner; the raw result is additionally validated
against its literal, published-source selection and output limit. Raw matches stay in bytes_hex form.
decoded_utf8_owned_child takes DecodedUtf8Request with the same executable/args/deadline/cancellation ownership.
It validates the complete decoded terminal against literal, selection, retained references, identity ranges
and item bound before returning QueryCompletion. It performs no materialization or on-the-fly source decoding.
The CLI supplies native invocation settings, starts the original deadline before setup and owns safe rendering.

The three current Search/Raw/DecodedUtf8 owned-child methods send include_summary=true and validate requested summary presence,
selection/counts and Known revision/lag consistency along with the result. A typed Unavailable CONTROL observation
preserves an otherwise valid query result. It does not excuse evidence/transport/cancellation failures. Legacy
omitted/false wire requests retain their old shape; this is not a new CLI switch.
The planned standalone Read branch explicitly omits summary and source-info; do not copy these three methods'
flags into it. Its correlated validation follows the [Read contract](../search-query/README.md#first-public-contract).
The [navigation path](../search-query/README.md#guide-outline-and-link-navigation) adds scoped guide/structure/link
results with their actual view/binding checks. Current one-shot and session Search validation keep their existing
meaning. Location metadata does not assert verified text; any returned quotation uses the common reader.

W3d/W4/W5 replace the relevant validators with the [selected wire cutover](../search-provider-protocol/FUNCTIONS.md#selected-wire-cutover):
independent publication/point identity, paged large requests/results, typed source locations, verified winning
passage ranges, correlated memberships and explicit discovery/coverage state. Preserve complete-output progress
and cancellation while staging request pages. A page-sized response must not preserve the old whole-search 64-hit
or two-hits-per-source refusal. Keep session continuation distinct from an emitted standalone Read reference;
do not claim these future variants exist in the three current methods above.

The CLI explicitly calls enable_ctrl_c() before its query. Other callers leave signal handling disabled.
The maintained Tokio listener is first polled and registered before child spawn, then the same pinned future
remains in the existing I/O loop. A separate child process group routes terminal Ctrl-C through the parent
and its correlated Cancel/cleanup/reap path. Tokio's opt-in signal disposition lasts for the CLI process.

QueryCompletion carries the complete validated Terminal, retained diagnostics and diagnostics_truncated.
No child or pipe escapes. Complete success requires a successful observed child exit. Application Failed and
Cancelled remain typed terminals. A spawn/transport/truncation/deadline/reap failure never becomes an empty result.

## Saved source-info opt-in

QueryClient::set_include_source_info(true) opts subsequent owned-child calls into captured saved-path annotations.
The default is false; existing CLI/SDK calls and omitted/false wire fields keep their earlier shape. There is no
new CLI launcher flag or source_info lookup RPC. The client validates source_info presence against the request
and its typed/bounded shape; it does not verify the live path. NotChecked and Unavailable are annotation state,
not permission to replace invalid evidence with live files or empty success.

The [eliot-search-mcp consumer](../../bins/eliot-search-mcp/FUNCTIONS.md) uses this SDK and defaults its tool
request annotation choice on. [AD1](../../docs/audit/ANALYSIS_REGISTRY.md#agent-delivery) records the accepted
native-client scopes separately from earlier Candidate3 source/SDK checks; configuration alone proves no model workflow.
The planned [standalone Read](../search-query/README.md#next-slice-direct-retained-read) uses the same one-shot
client but explicitly requests no corpus summary or source-info lookup.

<a id="selected-sdk-additions"></a>
## Selected SDK additions (W1, W3d, W5, W6)

Same ownership, deadline and cancellation arguments as the three current methods; each returns `QueryCompletion`
with the new `QueryOutcome` variant validated against its request. No method sets `include_summary` or
`include_source_info` except Search/Exact.

| Method / type | Slice | Contract |
|---|---|---|
| `read_owned_child(exe, args, ReadRequest, deadline, cancelled)` | W1 | [Read contract](../search-query/README.md#first-public-contract); runs `ReadRequest::validate`, splits a request larger than `MAX_CLIENT_FRAME_BYTES` into chunks sent to one owned child each, in order, and merges results with the original target indices ([rule](../search-query/README.md#read-dto)); no summary/source-info |
| `inspect_owned_child(..., InspectRequest, ...)`, `follow_owned_child(..., FollowRequest, ...)` | W6 | [Inspect/Follow](../search-query/README.md#guide-outline-and-link-navigation); validate `view` echo, origin binding and cursor correlation |
| `query_owned_child_staged(exe, args, SearchRequest, StagedInputs, page_size, deadline, cancelled)` | W3d | sends the request frame with `{"staged": true}` descriptors, then `input` frames |
| `StagedInput::{Inline(String), Reader(Box<dyn Read + Send>), Ref(ReadTarget)}` | W3d | `Reader` is chunked at scalar boundaries under the frame size; `Ref` becomes `{"ref": …}` and is staged by the daemon |
| `read_ref_of(&ObjectRefDto) -> String`, `parse_read_ref(&str) -> Result<ObjectRefDto, ProtocolError>` | W1 | Defined once in the protocol's [dto.rs](../search-provider-protocol/src/dto.rs) (the Read validators there need them) and re-exported by the SDK; used by the CLI and MCP renderers ([rules](../search-query/README.md#read-dto)) |

`OwnedQuerySession` becomes reusable for a persistent child: after a `Closed` or `Expired` reply, `open` may be
called again on the same session (one window at a time); `finish` runs only at shutdown. `is_reusable()` is true
while the child is alive, no window is active and no transport error occurred. A child that exited surfaces as
`ClientError::ChildExited` (typed, content-free) so the caller can discard and respawn it; the SDK never replays a
frame on a fresh child. This is what the MCP [persistent query child](../../bins/eliot-search-mcp/FUNCTIONS.md#persistent-query-child)
uses to keep the ONNX model loaded. Validation of `page_size`, `remaining_ms` and `ttl_ms` drops the 64 and
120000 ceilings; the W3d validators otherwise follow the [selected wire](../search-provider-protocol/FUNCTIONS.md#selected-wire-cutover).

## Actual I/O and cleanup

The client owns one Tokio child with piped stdin/stdout/stderr and kill_on_drop as unwind fallback. One select loop
services cancellation-safe reads/writes, explicit outbound byte positions, incremental FrameBuffer state,
child wait, a fixed deadline and cancellation checks. No timeout worker or query worker is spawned here.

Remaining milliseconds are sampled again while no request byte has been written. Once a write advances,
that exact frame/cursor remains. Cancellation during a partial Query closes the connection and reaps its child;
after a complete Query write it sends one correlated Cancel without inserting control into another frame.
At local deadline a finite separate cleanup allowance may send control but never renews query work.
A complete terminal already in flight retains its meaning; one-shot closure ends the input reader.

Stderr is drained alongside stdout and child waiting. At 64 KiB retained bytes the loop keeps draining/discarding
excess, avoiding diagnostic backpressure. Captured bytes are untrusted and must pass the CLI display boundary.

On full terminal validation the client closes its stdin and waits for stdout/stderr EOF and child exit.
Unexpected trailing stdout fails. Every ordinary return path performs an explicit observed wait; failure
requests child termination then awaits reap. A kill request or kill_on_drop alone supplies no exit evidence.
The two-second cleanup allowance bounds graceful servicing; the final OS wait is observed rather than detached
or described as a hard OS timing guarantee. Independent Qdrant/server processes are never managed by this client.

## Session summary binding

OwnedQuerySession records Open's include_summary choice and requires WindowSummary.corpus presence to match it.
Open/Continue pages keep the exact original summary; the client rejects changed page summaries. The CLI enables
summary on Open before submission. Expand uses the original emitted item/representation without refreshing the
summary or scanning current source rows. Open also records include_source_info and validates per-item/expansion
annotations against that choice. Hints stay bound to original captured evidence; output fitting can return typed
Unavailable without asserting a live path change. Existing finish/wait/EOF ownership remains unchanged.

## Removal and checks

The former typed pairing/profile/grant/MAC/replay/TCP/native endpoint client and its exclusive example/fixtures
are physically retired, along with the Windows named-pipe adapter package. Generic local framing remains at
the protocol owner with its real daemon/CLI consumers. Root/S1/P1/Q1 argv operations retain their existing route.

The designated verifier owns one lock resolution and minimal locked protocol/client plus both-binary
check/strict Clippy feedback. Native qualification uses the actual search consumer; no dummy provider is added. The deliberate SDK negative
for a missing requested summary is NOT_RUN; source validation is not relabelled as that native case.
