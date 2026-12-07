# One child query wire

> Bounds on sources, objects, results, queries and time stated in the "Actual API" part below describe current
> code. They are ceilings that [W3](../../docs/implementation/README.md#w3) removes; do not keep or extend them.
> The 8 MiB frame stays as the transport page size. The "Selected wire cutover" below is the target shape.

<a id="selected-wire-cutover"></a>
## Selected wire cutover — W1, W3d, W4/W5 and W6

Style (unchanged): serde snake_case, frames tagged `type`, outcomes tagged `status`, `deny_unknown_fields`,
u32-LE length-prefixed JSON. Move DTO/codec/client/daemon/CLI/MCP/schema consumers together; no hidden old-width
validator behind a new request. Separate physical generation, logical publication sequence and immutable point
identity: validation must not require point birth to equal the terminal publication.

### Operations on the wire

| Frame (`ClientFrame`) | Outcome (`QueryOutcome`) | Defined in | Slice |
|---|---|---|---|
| `Query`, `RawExact`, `DecodedUtf8`, `Cancel` | `Complete`, `RawExact`, `DecodedUtf8`, `Cancelled`, `Failed` | this file, "Actual API" | existing |
| `Read {request_id, remaining_ms, request: ReadRequest}` | `Read {result: ReadResult}` | [Read contract](../search-query/README.md#first-public-contract) (do not redefine here) | W1 |
| `Input` | none (precedes execution) | below | W3d |
| `Inspect`, `Follow` | `Inspect {result}`, `Follow {result}` | [Inspect/Follow](../search-query/README.md#guide-outline-and-link-navigation) | W6, W10, W11 |

`SessionClientFrame` (Open/Continue/Expand/Cancel/Close) gains the same `Input` variant. Read/Inspect/Follow are
one-shot frames; they do not use a window. Each handler validates its request before body I/O, follows the
Read-style admission and returns one terminal. `Terminal::validate_request` and `ClientFrame::validate` gain one
arm per variant; the manual `QueryOutcome` deserializer gains the same variants.

### W3d: staged request input

Large queries, Exact literals and selection lists travel as `input` frames on the same connection before
execution; no second transport or upload service. The request names a staged field with `{"staged": true}`; the
frames follow the request frame under its `request_id`:

```json
{"type": "query", "request_id": 1, "remaining_ms": 600000, "page_size": 10,
 "request": {"query": {"staged": true}, "mode": "passages",
             "scope": {"collections": {"staged": true}}}}
{"type": "input", "request_id": 1, "field": "query", "seq": 0, "text": "first chunk…", "last": false}
{"type": "input", "request_id": 1, "field": "query", "seq": 1, "text": "last chunk", "last": true}
{"type": "input", "request_id": 1, "field": "scope.collections", "seq": 0, "items": ["docs", "eliot"], "last": true}
```

| Field of `input` | Values |
|---|---|
| `field` | `query`, `literal` (Exact), `scope.collections`, `scope.collection_ids`, `scope.path_prefixes`, `scope.source_ids` (Exact) |
| `seq` | u64 from 0, contiguous per field; fields may interleave |
| `text` | UTF-8 string, for `query` and `literal`; chunk boundaries are scalar boundaries chosen by the sender, any size whose frame fits `MAX_FRAME_BYTES`; the SDK and CLI send 1 MiB of text per chunk (worst-case JSON escaping stays under 8 MiB) |
| `items` | string array, for the list fields |
| `last` | true on a field's final chunk; an empty list is one chunk `items: []`, `last: true` |

**Inbound frame size (W3d).** Every client-to-daemon frame, one-shot or session, is read and decoded against
`MAX_FRAME_BYTES`: the daemon's inbound buffers (`FrameBuffer::new` in [framed_search.rs](../../bins/eliot-searchd/src/framed_search.rs)
and [session.rs](../../bins/eliot-searchd/src/framed_search/session.rs)), `encode_client_frame`/`decode_client_frame` and
`encode_session_frame`/`decode_session_frame` switch from `MAX_CLIENT_FRAME_BYTES` to `MAX_FRAME_BYTES`, and
`MAX_CLIENT_FRAME_BYTES` is deleted with `MAX_QUERY_BYTES`/`MAX_SCOPE_PATH_BYTES`. W1's client-side Read split then
uses `MAX_FRAME_BYTES`; MCP `preflight_ids` loses its frame-size check.

Execution starts when every staged field has delivered `last`. Cancel, EOF or deadline discards uncommitted
staging. The request deadline `remaining_ms` is chosen by the caller (u64 >= 1, no maximum) and keeps counting
through staging. Failures: `INPUT_FIELD_UNKNOWN`, `INPUT_ORDER` (sequence gap/repeat, text for a list field or
the reverse), `INPUT_INCOMPLETE` (execution frame arrives or stream ends before `last`).

A field can instead reference retained text: `"query": {"ref": {"read_ref": "r1:…", "start": 0, "end": 90210}}`
(MCP `query_ref`, `literal_ref`; a [Read target](../search-query/README.md#first-public-contract)). The daemon reads
the range through the retained reader, never from a live path, and stages it exactly as if received. CLI file
input (`--query-file PATH|-`, `--literal-file PATH|-`) is read by the CLI and sent as `input` frames; the SDK
exposes `StagedInput::{Inline(String), Reader(impl Read), Ref(ReadTarget)}`.

### W3d: result pages and continuation

Page size is the frame field `page_size` (u32 >= 1, no maximum, default 16) on `Query`, `Open` and `Continue`;
`MAX_ITEMS` (64), `MAX_REMAINING_MS`, `MAX_WINDOW_TTL_MS` and `MAX_QUERY_BYTES` are deleted from the request
validators (`ttl_ms` is the window lifetime from accepted Open: default 120000, no maximum, never renewed).
`MAX_EXPANSION_BYTES` is deleted ([Expansion](../search-query/search-continuation/FUNCTIONS.md#expansion): one reply
frame is the only bound). `MAX_UNIT_TEXT_BYTES` is deleted: `EvidenceMetadata::validate` drops its unit-length check
(units are coordinates, no unit text travels), and the saved-path-hint checks (dto.rs `SourceInfo` validation and
`source_info` in exact_literal.rs) keep only nonempty, an oversized hint becoming `Unavailable/output_limit` through
the existing frame fitting. `rank`, `item_index`, `start_index` and
`next_index` widen from u8 to u64. A one-shot `Query` returns its first page; further pages use a window (the
existing session frames). The window owns the cursor: a page carries `start_index`, `next_index`, `has_more` and,
new, `progress`; `Continue {window_id, page_size}` takes the next page. Cursors are committed only after a complete
flush of the page; no partial frame advances discovery. `has_more` means stored undelivered output or pending
discovery work, not that unseen matches exist.

```json
{"request_id": 3, "outcome": {"status": "page", "page": {
  "window_id": 1, "start_index": 16, "next_index": 32, "has_more": true, "page_stop": "complete",
  "summary": {"generation": 7, "retained_items": 32, "result_stop": "complete"},
  "progress": {
    "frontier": "pending",
    "query": {"windows_nominated": 3, "input_eof": true},
    "scope": {"selector_pages_nominated": 12, "input_eof": false},
    "nomination": "partial",
    "semantic": {"state": "partial_hybrid", "profile": "…",
                 "body": {"covered": 120, "total": 400}, "name": {"covered": 90, "total": 90}}},
  "items": [{"item_index": 16, "item": {"mode": "search", "item": {"kind": "hit", "…": "…"}}}]}}}
```

| `progress` field | Values |
|---|---|
| `frontier` | `pending` (stored output or pending nomination work) or `exhausted` (approximate nomination ended; never "no more relevant results exist") |
| `query`, `scope` | windows / selector pages that received a root nomination, and whether that input reached EOF |
| `nomination` | `complete` only after both inputs reached EOF and every window x selector pair received its root nomination, else `partial` |
| `semantic` | `state` `lexical_only` \| `partial_hybrid` \| `full_hybrid` \| `unknown`, the profile id, and per-kind `{covered, total}` or `"unknown"`; counting rule in [Search semantic coverage](../search-query/README.md#semantic-coverage). Absent before W5 |

Lexical statistics are the physical generation's visible lane-kind population, not selected-collection IDF; report
it as generation-wide. Internal cursors, spool tables and backend filters are never exposed. `SessionOutcome`
`Page` keeps its name; `progress` is an additive field of `WindowPage` and of the one-shot `Complete` terminal
(`has_more` is absent there). Standalone Read references stay usable outside a session; query continuation stays
session-owned. Expired/cancelled/unfinished state is explicit; reads never substitute a current revision.

### W3d, W4, W5: whoever lands first creates the shared frames

| Piece | Created by | Notes |
|---|---|---|
| `input` frame, `page_size`, widened integers, deadlines without maximum, `progress` (without `semantic`), disk frontier over the body lane (`QueryBatchPoints`) | W3d | No frontier/seen/spool code exists today: new code, not reuse of the 64-item window |
| `SearchRequest.mode`, `scope`, `SearchItem::SourceLocation`, `signals`, catalogue lane, name lane, `QueryPointGroups` document mode | W4 | If W4 lands first it adds `mode`/`scope` beside the existing `limit`; W3d then replaces `limit` with the frame `page_size` and adds the rest |
| `progress.semantic`, `signals` semantic tags, semantic lanes | W5 | Additive; never changes an earlier field |

Neither program redefines a field the other created. The DTO is edited once per field; the loser rebases onto it.

<a id="w3d-w4-rust-shapes"></a>
### Rust shapes for W3d and W4

In [dto.rs](src/dto.rs), with the file's serde style (`deny_unknown_fields` on every struct). Slice tags in comments
say who adds a field. Integers are not range-checked beyond what is stated; there is no maximum count or length.

```rust
pub struct SearchRequest {
    pub query: QueryInput,                                   // W3d replaces `query: String`
    #[serde(default)] pub mode: SearchMode,                  // W4
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub scope: Option<SearchScope>,                          // W4
}                                                            // `limit` is removed by W3d (frame `page_size`)

#[serde(untagged)]
pub enum QueryInput { Inline(String), Staged(Staged), Ref(RefInput) } // also used for Exact `literal` (W3d)
pub struct Staged { pub staged: bool }                       // must be true, else QUERY_MESSAGE_INVALID
pub struct RefInput { #[serde(rename = "ref")] pub target: ReadTarget } // the Read target (W1 shape)

#[serde(untagged)]
pub enum ListInput { Items(Vec<String>), Staged(Staged) }   // staged list axes (W3d frames, W4 fields)

#[derive(Default)] #[serde(rename_all = "snake_case")]
pub enum SearchMode { #[default] Passages, Documents }       // W4

pub struct SearchScope {                                     // W4; every field optional
    #[serde(default, skip_serializing_if = "Option::is_none")] pub collections: Option<ListInput>,
    #[serde(default, skip_serializing_if = "Option::is_none")] pub collection_ids: Option<ListInput>,
    #[serde(default, skip_serializing_if = "Option::is_none")] pub path_prefixes: Option<ListInput>,
    #[serde(default, skip_serializing_if = "Option::is_none")] pub classes: Option<Vec<SourceClassDto>>,
}
#[serde(rename_all = "snake_case")]
pub enum SourceClassDto { Primary, Documentation, Vendor }   // W11 adds History

// ClientFrame (W3d)
Query { request_id: u64, remaining_ms: u64, request: SearchRequest,
        #[serde(default = "default_page_size")] page_size: u32, // default 16, >= 1
        include_summary: bool, include_source_info: bool }      // flags unchanged
Input { request_id: u64, field: String, seq: u64,          // request_id of the frame it stages for
        #[serde(default, skip_serializing_if = "Option::is_none")] text: Option<String>,
        #[serde(default, skip_serializing_if = "Option::is_none")] items: Option<Vec<String>>,
        last: bool }                                            // exactly one of text/items, else INPUT_ORDER
// `field` is one of "query", "literal", "scope.collections", "scope.collection_ids", "scope.path_prefixes",
// "scope.source_ids" (Exact), naming a field the request marked {"staged": true}; another value, or a field
// the request did not stage, fails INPUT_FIELD_UNKNOWN (a Failed terminal, not a decode error).

// SessionClientFrame (W3d): Open/Continue `page_size: u32` (default 16); Open `ttl_ms: u64` (default 120000);
// Expand `item_index: u64`; the same `Input` variant. Open accepted again after Close or expiry.

pub struct Progress {                                           // W3d: on WindowPage and one-shot Complete
    pub frontier: Frontier,                                     // "pending" | "exhausted"
    pub query: InputProgress,                                   // {"windows_nominated": u64, "input_eof": bool}
    pub scope: ScopeProgress,                                   // {"selector_pages_nominated": u64, "input_eof": bool}
    pub nomination: Nomination,                                 // "complete" | "partial"
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub semantic: Option<SemanticProgress>,                     // W5
}
// Width changes (W3d): SearchItem rank, WindowEntry item_index, WindowPage start_index/next_index and
// WindowSummary retained_items become u64. QueryOutcome::Complete gains `progress: Progress` (required after W3d).
// Terminal::validate and decode_terminal_frame take the request's `page_size: u32` in place of `requested_limit: u8`.
```

`SearchItem` gains `SourceLocation` (W4), tagged `kind: "source_location"` beside `hit`/`gap`, every item gains
optional `score` and `signals`, as in [Items](#items):

```rust
SourceLocation {
    rank: u64,
    #[serde(default, skip_serializing_if = "Vec::is_empty")] signals: Vec<Signal>,
    source: LocatedSource,          // {source_namespace_id, source_id: canonical UUID text, status: SourceStatus}
    memberships: Vec<MatchedMembership>,
    #[serde(default, skip_serializing_if = "Option::is_none")] read: Option<ReadTarget>,
}
pub struct MatchedMembership {
    pub collection: String, pub collection_id: String,           // registered name; canonical UUID text
    pub path: String, pub class: SourceClassDto,                 // collection-relative, `/`-separated
    pub matched: MatchKind,                                      // "catalogue_path" | "name_text"
    #[serde(default, skip_serializing_if = "Option::is_none")] pub name: Option<NameMatch>,
}
pub struct NameMatch { pub label: String, pub origin: NameOriginKind } // "catalogue_field" | "prepared_metadata" | "prepared_structure"
#[serde(rename_all = "snake_case")]
pub enum Signal { CataloguePath, LexicalBody, LexicalName, SemanticBody, SemanticName }
#[serde(rename_all = "snake_case")]
pub enum SourceStatus { Ready, Empty, Unsupported, PreparationGap, AcquisitionFailed }
```

`collection_id` and every source/namespace identity on this wire are canonical lowercase hyphenated UUID text, the
same text `collection list` prints.

<a id="items"></a>
### Items

`SearchItem` is tagged `kind = hit | gap | source_location`. Common: `rank` (u64, contiguous one-based display
ordinal), optional `score` (omitted for unscored catalogue/Scroll results; never an invented number), `signals`
(subset of `catalogue_path`, `lexical_body`, `lexical_name`, `semantic_body`, `semantic_name`, in batch order).
RRF scores describe their nomination batch only.

```json
{"kind": "hit", "rank": 4, "score": 0.0312, "signals": ["lexical_body", "semantic_body"],
 "evidence": {"generation": 7, "point_id": "…32 hex…", "source_namespace_id": "…", "source_id": "…",
              "input": {"version": 1, "kind": "source", "digest": "…", "bytes": 1900},
              "prepared": {"version": 1, "kind": "prepared", "digest": "…", "bytes": 2048},
              "unit": 3, "start": 100, "end": 900, "line_start": 7, "line_end": 31,
              "starts_at_line_boundary": true, "ends_at_line_boundary": false},
 "excerpt": {"start": 120, "end": 480, "text": "…"}}
{"kind": "source_location", "rank": 1, "signals": ["catalogue_path"],
 "source": {"source_namespace_id": "…", "source_id": "…", "status": "ready"},
 "memberships": [{"collection": "docs", "collection_id": "…", "path": "architecture/README.md", "class": "primary",
                  "matched": "catalogue_path"}]}
```

| `source_location` field | Values |
|---|---|
| `source.status` | `ready`, `empty`, `unsupported`, `preparation_gap`, `acquisition_failed`, as the [source recipe](../search-source/README.md#source-status) derives them from the published source row. No body ObjectRef, range or excerpt, so no `read_ref` |
| `memberships[]` | only the memberships that matched the request; `matched` is `catalogue_path` (exact path/basename/prefix) or `name_text` (global name field; then also `name` with the matched label and its origin kind `catalogue_field`/`prepared_metadata`/`prepared_structure`) |
| `read` (optional) | a [Read target](../search-query/README.md#first-public-contract) only when a genuine retained body/container mapping exists (a structure record's body extent); the canonical name-field range never serves |

A `hit` for a document in `documents` mode is the same shape; `evidence` carries only the verified nominated
passage. The daemon wire adds no `read_ref`: adapters render `r1:{version}:{bytes}:{digest}` from `evidence.prepared`
(see the [CLI](../../bins/eliot-search/FUNCTIONS.md#read-ref-rendering)). The `evidence` key set above is the
current one; W4 sources it from the bridge's `kind` + `source_key` + point id and the `generation_evidence` row,
and the wire fields stay the canonical UUID pair derived from `source_key`.

### Result order, unscored items, errors

Preserve a contiguous display ordinal separately from the optional score. Exact catalogue matches and ID-keyset
Scroll exploration are unscored. A location identifies the selected membership and whether it matched a catalogue
path or a global name field; a membership from another collection cannot supply its claimed path match. Passage
and document counting, name/catalogue placement and the "a file asked for by name comes back first" rule are in
[Lanes and placement](../search-query/README.md#placement).

| Failure `code` | When |
|---|---|
| `SCOPE_COLLECTION_UNKNOWN`, `SCOPE_PATH_INVALID` | invalid `scope` ([Search request](../search-query/README.md#search-request)) |
| `INPUT_FIELD_UNKNOWN`, `INPUT_ORDER`, `INPUT_INCOMPLETE` | staged input |
| `QUERY_REF_UNAVAILABLE` | `{ref}` names a missing Prepared object; it is read and verified exactly as a [Read target](../search-query/README.md#read-verification) (`PREPARED_OBJECT_MISSING` stays the per-target Read gap) |
| `VIEW_CHANGED`, `CURSOR_INVALID` | Inspect/Follow ([codes](../search-query/README.md#view-identity)) |
| `QUERY_DEADLINE`, `QUERY_CANCELLED`, transport codes | unchanged |

Explicit empty scope is a complete empty `Complete`/`Page` with `frontier: "exhausted"`, `nomination: "complete"`
and no backend call. Temporary staging and spool state are private to the daemon child; see the
[continuation owner](../search-query/search-continuation/FUNCTIONS.md#spool-location-and-cleanup) for location and cleanup.

See the [query continuation owner](../search-query/search-continuation/FUNCTIONS.md) for the candidate algorithm.
Everything in this selected section describes the target; current code implements only "Actual API" below.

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

W8 adds one optional field, `freshness: Option<Freshness>`, to QuerySummary. It is absent from older daemons and
when the root has no stored admission:

```rust
pub struct Freshness {
    pub worker_running: bool,                 // owner.lock probe under worker/start.lock
    pub last_started_unix_ms: Option<u64>,    // reconcile_status row (key 0 before W4)
    pub last_completed_unix_ms: Option<u64>,
    pub last_error_code: Option<String>,      // ASCII code, at most the row's u16 length
}
```

JSON spelling: `"freshness":{"worker_running":true,"last_started_unix_ms":N,"last_completed_unix_ms":N,"last_error_code":null}`.
The facts come from the [worker status probe](../search-runtime/search-runtime-owner/FUNCTIONS.md#worker-status) and
claim nothing about live filesystem state; staleness is `now - last_completed_unix_ms`, plus the existing
`known_control_lag`.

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
