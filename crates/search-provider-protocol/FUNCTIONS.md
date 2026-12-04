# One child query wire

> Bounds on sources, objects, results, queries and time stated below describe current code. They are ceilings
> that [W3](../../docs/implementation/README.md#w3) removes; do not keep or extend them. The 8 MiB frame stays as the transport page size.

<a id="selected-wire-cutover"></a>
## Selected wire cutover — W1, W3d and W4/W5

The actual shapes below remain current until their connected replacement lands. Move DTO/codec/client/daemon/
CLI/MCP/schema consumers together; do not introduce a hidden old-width validator behind the new request.

- Separate physical generation, logical publication sequence and immutable point identity. W3 points can
  survive later publications; validation must not require point birth to equal the terminal publication.
- Counts, page size and per-page diversity replace the current `u8`/64 and whole-window per-source ceilings.
  Checked conversion and allocation failure are not permission to clip a valid larger request. A page carries
  exact delivered progress, remaining work and the continuation owner's order/exhaustion semantics.
- Large literals, selection lists or batches use staged request pages on the same framed connection before
  execution; each page keeps the request correlation and original deadline. Cancellation/EOF discards uncommitted
  staging. Do not turn the 8 MiB page into a maximum semantic query or source set, nor add a second transport or
  generic upload service. Model-sized query pieces retain their coverage; Exact preserves the full literal.
  CLI file/stream inputs and MCP `query_ref`/`literal_ref` or a retained batch-manifest reference feed this same
  staged request path through the retained reader. Outer RPC framing stays finite without limiting the user
  payload; references are exact retained inputs, not permission for arbitrary live-path reads.
- Add a `SearchItem` variant `source_location` for metadata-only name/path/processing results. It carries source
  identity and matched membership/location/status, without `EvidenceMetadata`, body ObjectRefs or a fabricated
  range/excerpt. A document with an actual nominated verified passage may use the evidence `hit` variant. Result
  mode still counts source identities in document mode and unit identities in passage mode.
  Passage hits bind their selected verified range; W5 records signal provenance and semantic coverage/profile.
  Names, paths and classes remain correlated to the same collection membership.
  A source may have many bounded `name_unit` nominations; its document card is a projection of that source,
  counted once, with no second card identity. The tagged Name location binds the original catalogue metadata or
  exact Prepared field/structure range, with a separate genuine body mapping when available. A semantic
  name match does not turn metadata into a body excerpt or make Expand accept invented Source/Prepared refs.
- Preserve a contiguous display ordinal separately from an optional score and its order provenance. Exact
  catalogue matches and ID-keyset Scroll exploration are unscored; do not invent a finite `f32` to satisfy the
  current hit DTO. RRF scores describe their one nomination batch, not a globally comparable rank across pages.
  A location identifies the selected membership and whether it matched a scoped catalogue path or global name
  field; a membership from another collection cannot supply its claimed path match.
- Use the existing complete-terminal-before-cursor-commit rule for disk-backed result/frontier state. No partial
  frame can advance discovery or hide a deferred passage. `has_more` means pending work or stored output, not a
  promise that unseen matches exist. Approximate frontier exhaustion is distinct from complete Exact coverage.
  Carry query-window and selector-page progress plus joint nomination coverage: all input pairs must receive a
  root nomination before that coverage is complete. Expose unfinished scope when a large union is still being
  explored. Keep this distinct from body/name vector coverage, and identify lexical statistics as the physical
  generation's visible lane-kind population rather than selected-collection IDF. Internal cursors stay opaque;
  ordinary output explains what remains without exposing spool tables or backend filters.
- Standalone W1 Read references remain usable outside a session; query continuation remains session-owned.
  Caller deadlines/lifetimes have no artificial fixed maximum. Expired/cancelled/unfinished state is explicit;
  direct retained reads never silently substitute a current revision.

See the [query continuation owner](../search-query/search-continuation/FUNCTIONS.md) for the candidate algorithm
and [Read contract](../search-query/README.md#first-public-contract) for retained targets. These are selected
future consumers, not claims that the current wire already implements them.

## Actual API

`SearchRequest { query, limit }` is shared by CLI and daemon. `ClientFrame` has JSON tag `type`:
Query, RawExact and DecodedUtf8 carry `request_id = 1`, `remaining_ms`, `request` and optional include_summary /
include_source_info. Cancel carries that same ID. Both flags default false and are omitted when false;
include_source_info=false/omitted preserves the legacy result shape without source_info fields.
Query UTF-8 is nonempty, at most 4096 bytes, without NUL; limit is 1..=64. Remaining duration is
1..=120000 milliseconds. The parent samples it at send and independently enforces its original deadline.
The receiver charges observed partial-frame time to the duration; processes never exchange Instant values.

`Terminal { request_id, outcome, summary? }` has one `QueryOutcome` tagged `status`: Complete contains
generation, ordered items and stop (complete/output_limit); RawExact/DecodedUtf8 contain their separately validated results;
Cancelled contains no result; Failed carries
a validated 1..=64 byte uppercase/digit/underscore FailureCode. Unknown and duplicate DTO fields fail.

`SearchItem` is tagged `kind = hit|gap`. Both carry original contiguous one-based rank, finite f32 score
(any sign) after any source-class weighting and EvidenceMetadata. Hit adds `excerpt` with `start`, `end`
and exact UTF-8 `text` of at most 512 bytes. The excerpt range is contained in the cited unit's absolute
source byte range. Expand returns the separately verified `before` and `after` ranges. The daemon
rechecks the original anchor, and the client checks that each returned side exactly adjoins the anchor.
Gap adds only SOURCE_OBJECT_MISSING or PREPARED_OBJECT_MISSING. Corruption/routing/range failures
are Failed outcomes, never missing-object gaps or fabricated empty results.

EvidenceMetadata contains generation, lowercase point_id (32 hex), canonical source_namespace_id/source_id
UUIDs, input/prepared ObjectRefDto, unit, start/end, line_start/line_end and both line-boundary flags.
ObjectRefDto is version/kind/digest/bytes, with version 1 and kinds source/prepared. Source bytes are at
most 8 MiB; a prepared object is nonempty and at most 64 MiB. The point ID binds the terminal generation.
Rank and score remain outside the immutable retained citation; no live-path claim or revision ledger is sent.

The daemon resolves evidence and its captured source/preparation from the same published read snapshot,
verifies both retained objects and decoder/range/line bindings, and supplies the excerpt. The wire's
structural checks do not perform those storage/backend checks.

## Saved captured-source annotations

include_source_info opts into optional source_info on Search/Raw/Decoded items and session evidence. Available
contains saved_path_hint and live_status: not_checked. The hint is decoded from that pinned CapturedSource's
saved native locator, not latest current-source state; it makes no live stat/open, existence, content or freshness
claim. SourceId/ObjectRefs/ranges remain the evidence identity. There is no public source_info RPC.

Unavailable also has live_status: not_checked and a closed reason: invalid_locator, unsupported_platform,
non_unicode_locator, allocation_failed or output_limit. Annotation unavailability does not turn valid evidence
into a gap; actual retained evidence corruption still fails. Requested presence and bounded string shape are
validated; false requests omit the field rather than serializing null. Session Open uses the same default false.

Annotation bytes are charged within the unchanged 8 MiB TOTAL owned-child frame cap. Exact fitting may replace
optional path hints with typed Unavailable/output_limit while preserving match items/ranges and scan accounting;
ranked/window output retains whole-card/page bounds. These are private SDK frame rules, not a blanket size or
allocation guarantee for the [MCP transport](../../bins/eliot-search-mcp/FUNCTIONS.md), nor a product rule for
how many requested documents to return. [AD1](../../docs/audit/ANALYSIS_REGISTRY.md#agent-delivery) records accepted native-client scopes separately
from earlier Candidate3 checks. The planned [Read contract](../search-query/README.md#next-slice-direct-retained-read)
defines the planned request/ref and failure semantics; those branches are not implemented yet. Direct Read
validates exact targets/bindings and its stateless remainder. Guide/path/Follow operations also validate their
selected view and origin binding. Preserve the existing Search/window result unit and actual completion meaning;
location metadata and verified text remain distinguishable. Do not add an independent model-output quota.

## Query scope summary

A successful opted-in terminal carries QuerySummary; old-wire/false requests omit summary. It contains
published_wanted_revision, published_sources, published_preparation_gaps, selected_sources and
selected_preparation_gaps. ControlObservation is Known { wanted_revision, known_control_lag } or Unavailable
with the closed reason Unavailable, UnsupportedSchema or Corrupt. Known lag is exactly current wanted > published
wanted; neither branch claims filesystem freshness. Counts describe published preparation outcomes, not emitted
cards or Raw scan completeness. A preparation gap alone does not invalidate a complete Raw negative.

Validation enforces the existing 4096-source bound, subset/gap counts and selected non-gap <= published non-gap,
plus request selection and revision/lag consistency. Requested successful summary presence is checked; metadata-
only Unavailable is a valid header, not an empty result or suppressed evidence failure. Cancelled/Failed omit it.
Session Open has the same default-false include_summary; WindowSummary.corpus caches the original header for
every page. Existing total frame limits include the encoded summary; no quota is raised.

## Raw Exact request and result

RawExactRequest { literal, source_ids, scope, limit } uses a nonempty UTF-8 String of at most 4096 bytes as a literal
byte needle over undecoded retained input. Arbitrary non-UTF-8 needle encoding is not implemented. The CLI
supports one optional --source-id. The DTO uses canonical unique UUIDs and an optional intersection
with an absolute native path prefix of at most 4096 bytes or captured source class. An explicit empty
selection gives EXACT_EMPTY_SELECTION. Limit is 1..=64 whole match/gap items, independent of scan completeness.

RawSourceRef binds namespace/source UUIDs, row/registration revisions and the Source ObjectRef. A raw Match
contains source/start/end, the one-based retained LF line, exact bytes_hex and a printable ASCII column.
Raw Expand uses the same pair of columns for each side. Raw gaps report SOURCE_OBJECT_MISSING.
Corruption fails the query.
RawExactResult carries generation, selected_sources/scanned_sources/missing_sources, scanned_bytes, total
matches, items, scan_complete, complete_negative and stop. Complete negative requires every selected source
verified/scanned and zero matches/missing input. OutputLimit describes an emitted prefix, not incomplete input.
The client validates literal bytes, selection and limit against the complete correlated result.

prepare_raw_exact encodes the producer's already bounded whole-item prefix under the same 8 MiB total frame
cap, including its optional summary; it clips no match/range and rejects an oversized frame. Ranked prepare_complete below retains its own
whole-card sizing behavior. Both operation variants use the existing Cancel/terminal/EOF/reap path.

## Retained DecodedUtf8 request and result

DecodedUtf8Request has the same literal, selection and limit bounds as RawExactRequest and a distinct operation tag.
DecodedUtf8Match carries RawSourceRef/input, Prepared ObjectRef, representation_start/end, source_start/end,
a one-based retained LF line, a verified line excerpt of at most 512 bytes, and
exact text. The source and representation ranges must match the verified retained UTF-8 identity map; text byte
length equals the range and request literal. The wire validates structure/request binding; the daemon verifies
the actual stored objects, saved representation and source equality before producing the match.

DecodedUtf8Gap has prepared=None only for PREPARATION_GAP; SOURCE_OBJECT_MISSING and PREPARED_OBJECT_MISSING
retain Some(selected Ready ObjectRef). Integrity failure is a Failed terminal. Result counters include
selected_sources/scanned_sources/gap_sources/scanned_bytes/matches plus items, scan_complete/complete_negative
and stop. A presentation prefix is separate from full representation scanning. Any representation gap prevents
complete negative. prepare_decoded_utf8 encodes the bounded result under the unchanged 8 MiB total cap.
The production codec's correlated Cancel and remaining-duration/QUERY_DEADLINE path is shared with other queries.

## Framing and bounded output

`encode_client_frame` / `decode_client_frame` and `encode_terminal_frame` / `decode_terminal_frame`
use complete u32-LE length-prefixed Serde JSON. MAX_FRAME_BYTES is the shared 8388608-byte total cap;
MAX_BODY_BYTES is four fewer. The [current request ceiling](src/lib.rs) is
MAX_CLIENT_FRAME_BYTES = 6 * (MAX_QUERY_BYTES + MAX_SCOPE_PATH_BYTES) + 4096 = 53248 bytes, including the prefix.

`FrameBuffer` retains partial prefix/body positions and checks declared length before allocation. A push
consumes only the current frame, preserving visibility of extra/trailing bytes. Callers use cancellation-safe
read/write operations with explicit cursors; Cancel bytes never enter a partial data frame.

`prepare_complete(request_id, generation, items, summary)` validates all supplied items/header, then uses capped real-Serde
counting passes to select the largest whole rank prefix. It serializes the final fitting terminal before any
output byte. Omitted tail items produce OutputLimit. No 25 MiB body is allocated and no unit/frame is clipped.
For planned navigation/Read operations, preserve the producer's actual delivery stop and exact remainder; a
fitting partial page is not Complete. Keep transport completion separate from task fulfillment and exhaustive
coverage. Reuse the existing codec, without a second output planner or framing owner.
A terminal is exposed only after complete decode, correlation, count, rank, finite-score, citation and text-byte
validation. One handled query emits at most one terminal; damaged/truncated/alignment-unknown streams close.

## Lifetime and verification

The client owns its child and all pipes through observed OS exit/reap. The daemon owns one joinable synchronous
Backend worker outside its I/O runtime and retains root/view through terminal flush. Existing argv root,
retention, preparation and publication operations remain separate consumers.

Native Rust tests cover split/oversized/truncated/extra frames, closed schema, UTF-8 byte binding, ranks,
correlation, gaps and real worst-case whole-unit OutputLimit. Compiler/Clippy and actual binary/native
qualification are recorded by the designated verifier; source readiness alone is not a passing gate.
