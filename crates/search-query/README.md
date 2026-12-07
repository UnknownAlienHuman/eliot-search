# Query and source-backed results

Current one-shot search pins the committed published snapshot, queries its exact Qdrant collection and verifies
only returned retained evidence/objects before emitting short excerpts and citations. It does not scan the corpus,
prepare, publish or reopen live paths. The actual consumers are
[framed_search](../../bins/eliot-searchd/src/framed_search.rs) and
[verified_query](../../bins/eliot-searchd/src/verified_query.rs); there is no validator/projector Rust crate.

FIRST RAW Exact now scans selected committed retained Source inventory through
[raw_exact.rs](../../bins/eliot-searchd/src/raw_exact.rs), including Empty/PreparationGap inputs without points.
It matches UTF-8 literal bytes over undecoded input without Qdrant or latest/live fallback, returning verified
raw ranges/hex and separate scan/presentation accounting. Retained DecodedUtf8 also works through
[decoded_exact.rs](../../bins/eliot-searchd/src/decoded_exact.rs): saved Prepared UTF-8 plus verified Source,
identity byte map, both refs/ranges and exact text. It neither decodes/materializes input on demand nor
normalizes/reprepares it. The connected [session/window consumer](search-continuation/FUNCTIONS.md) retains
that original view for Continue/Expand; its fixed top-64/TTL behavior is the legacy implementation replaced by
the selected [W3d/W4 disk frontier](search-continuation/FUNCTIONS.md#selected-w3w4-continuation-contract).
Qualification scope is recorded in the registry.
Extracted has no real producer/implemented route, and arbitrary non-UTF-8 needles remain unsupported.
There is no authentication/grant/revocation system in
[the local product](../../docs/architecture/LOCAL_SCOPE.md).

<a id="direct-operations-not-a-recipe-operating-system"></a>
## Direct flow

```text
request → pinned view + selected sources + finite execution budget
→ Search: Qdrant nominations; Exact: retained-inventory scan; Read: exact retained ref
→ exact retained evidence verification → bounded complete terminal output
→ local window update only after complete transport output
```

Operations and their owners (one wire frame each; names are fixed for CLI, MCP, SDK and daemon):

| Operation | Frame / outcome | MCP tool | CLI | Needs |
|---|---|---|---|---|
| Search | `Query` / `Complete`; session `Open`/`Continue` | `eliot_search`, `eliot_window_*` | `search`, `session` | view + Qdrant |
| Exact | `RawExact`, `DecodedUtf8` | `eliot_exact` | `exact` | view |
| Read (W1) | `Read` / `QueryOutcome::Read` | `eliot_read` | `read` | nothing (exact retained ref) |
| Inspect (W6) | `Inspect` / `QueryOutcome::Inspect` | `eliot_inspect` | `inspect` | view for paths/scope; none for a bare ref |
| Follow (W6, W10, W11) | `Follow` / `QueryOutcome::Follow` | `eliot_follow` | `follow` | view; Qdrant for relation/history points |

Content Inspect is a different operation from the existing root operator command `inspect-data-root`
(`RootCommand::Inspect` in [app.rs](../../bins/eliot-search/src/app.rs)). The content operation owns the names
`inspect`/`eliot_inspect`/`ClientFrame::Inspect`; rename the root enum variant to `InspectDataRoot` in the change
that adds `inspect`, leaving the CLI spelling `inspect-data-root` unchanged.

Current one-shot search returns a standalone citation, but no reusable window locator or direct-read handler.
A live session may retain windows for Continue/Expand; a later process cannot reuse them. The
[direct-read contract](#next-slice-direct-retained-read) is separate from these session locators. A citation
establishes provenance, not relevance, uniqueness or exhaustive coverage.

<a id="search--physical-versus-query-profile"></a>
<a id="text-and-filter-semantics"></a>
## Search meaning

[Lexical](../search-lexical/FUNCTIONS.md) owns text and physical/query profiles;
[bridge](../search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md) owns exact SDK mapping and readback.
Do not copy schema/default tables here. Changing request scoring alone does not rebuild the physical index.
Free-text ranking is not a hidden Boolean/phrase/exact-identifier grammar; byte spelling uses retained-source Exact.

<a id="search-request"></a>
### Search request

Today `SearchRequest` is `{query, limit}` ([dto.rs](../search-provider-protocol/src/dto.rs)); `CollectionId` and every
scope field below do not exist yet. W3d and W4 change the shared DTO once, whichever lands first (the
[slice table](search-continuation/FUNCTIONS.md#w3d-w4-w5-slices) says who adds what); the other consumes it.

```json
{"query": "where are collection names resolved", "mode": "passages",
 "scope": {"collections": ["docs", "eliot"], "path_prefixes": ["architecture/"], "classes": ["primary", "documentation"]}}
```

| Field | Type | Default | Meaning |
|---|---|---|---|
| `query` | string, or `{"staged": true}`, or `{"ref": ReadTarget}` | required | Inline UTF-8, text staged by `input` frames (W3d), or an exact retained range (a [Read target](#read-dto), W3d) read through the retained reader and staged for the caller; no live path is ever read. The daemon/JSON spelling is this field; MCP spells the ref form as the top-level `query_ref` (exactly one of `query`/`query_ref`); the CLI has `--query-file` and no ref flag |
| `mode` | `"passages"` \| `"documents"` | `"passages"` | Result unit counted by the page: unit identity or source identity |
| `scope` | object | absent | Candidate selection, below |
| (frame) `page_size` | u32 >= 1, no maximum | 16 | Items per page on `Query`, `Open`, `Continue`; a delivery choice, never a result ceiling. The old `limit` field is removed from the DTO; CLI `--limit N` and MCP `limit` keep their spelling and map to it (CLI default 10, MCP default 5) |

`scope` fields, each optional; absent means "no restriction on that axis":

| Field | Type | Meaning |
|---|---|---|
| `collections` | string[] (registered names, `eliot-search collection add NAME PATH`) | Union of these collections' memberships |
| `collection_ids` | string[] (canonical `CollectionId` UUIDs) | Same, by stable identity; added to `collections` |
| `path_prefixes` | string[] | Collection-relative directory prefixes on component boundaries, applied inside each selected membership; correlated with that membership, never across collections |
| `classes` | `"primary"\|"documentation"\|"vendor"\|"history"`[] (`history` from W11) | Source class of the matching membership |

Rules: an absent `scope` is the default selection, which is every registered collection and compiles to `All` when
the [scope compiler](search-access/FUNCTIONS.md#bounded-scope-compilation) proves that equality, otherwise `Pages`.
A present but empty list on any axis (`"collections": []`) is `Empty`: complete empty result, no backend call, no
query-window work. An unknown collection name or id fails the request with `SCOPE_COLLECTION_UNKNOWN` (never
widened, never dropped); a malformed prefix fails with `SCOPE_PATH_INVALID`. Exact keeps its own absolute
`path_prefix`/`source_class` scope and gains the same `collections`/`collection_ids` fields.

| Surface | Spelling |
|---|---|
| CLI | `eliot-search search --query TEXT [--limit N] [--documents] [--collection NAME]... [--collection-id UUID]... [--path-prefix DIR]... [--class primary\|documentation\|vendor\|history]... [--query-file PATH\|-] [--source-info]`; repeated flags add entries; a flag cannot spell an empty list (use MCP/JSON for `Empty`) |
| MCP `eliot_search` | `{"query" \| "query_ref", "mode"?, "scope"?: {...as above}, "limit"? (default 5, no maximum), "timeout_ms"?, "include_source_info"?}`; `eliot_window_open.query.request` takes the same request object |
| Daemon | `ClientFrame::Query {request_id, remaining_ms, request, page_size?, include_summary?, include_source_info?}` |

<a id="placement"></a>
### Lanes and where name and catalogue hits sit

Four lanes feed one discovery: lexical body, lexical name, semantic body, semantic name (W5 adds the semantic
pair; before it the first two exist). A fifth, non-ranked source is the pinned catalogue: exact full path, exact
basename and path-prefix lookups resolve there before ranking (see [scope](search-access/FUNCTIONS.md)).

| | `passages` | `documents` |
|---|---|---|
| Result item | A body unit's verified passage (`hit`), or a `source_location` for a source nominated only by name/catalogue | One entry per source: `hit` when a body lane nominated a verified passage for it, otherwise `source_location` |
| Fusion key | Body lanes: body point id. Name lanes: `source_key`. A source that already has a passage in the batch absorbs its name signal (extra `signals` entry, no second item) | `source_key` for all four lanes (group-first nominations) |
| Counted unit | Unit identity | Source identity; several units or name points of one source are one document |
| Order inside one batch | Catalogue matches, then fused score, ties by stable identity | Same |

**Rule: a file asked for by name comes back first.** A catalogue match for an exact full path, exact basename or
path-prefix inside the selected scope is emitted before every fused entry of the first batch, in both modes, as a
`source_location` with `signals:["catalogue_path"]`, one item per matching membership of that source (all ambiguous
matches are listed; none is chosen). It is deduplicated against later batches by `(source_key, membership)`. Name
lane nominations without an exact catalogue match take the ordinary fused position; they never outrank an exact
catalogue match. Catalogue and name results carry only the matched membership paths and source processing status,
no excerpt, body range or Read ref (the [source_location shape](../search-provider-protocol/FUNCTIONS.md#items)).

<a id="catalogue-lookup-input"></a>
**Catalogue lookup input.** Each query window is split on Unicode whitespace; each token, with leading/trailing
`` ` `` `"` `'` `(` `)` `[` `]` `,` `;` `:` removed and `\` replaced by `/`, is one lookup. A token ending in `/` is a
directory prefix: every selected membership whose collection-relative path starts with it on a component boundary
matches. A token containing `/` otherwise is a full path: a membership path equal to it matches. A token without `/`
is a basename: a membership whose last path component equals it matches. Comparison is the catalogue's exact
component bytes (case-sensitive); a case or spelling variant reaches the source only through the name lane's fused
position. Lookups read `generation_member_paths`/`generation_member_components` of the pinned view inside the compiled
scope ([CONTROL](../search-control-redb/FUNCTIONS.md)) as lane 3 of the [spool](search-continuation/FUNCTIONS.md#spool-tables);
a window's matches precede the fused entries of that window's first batch, in token order, then path order.

W4 projects each versioned `generation_sources` row as the logical SourceCard; the row is the source authority, not
a second card table, card ID or card count. It carries source status and membership bindings. Bounded `name_unit`
points are rebuildable search projections with one shared point-ID/evidence row carrying a tagged Body or Name
location. `NameOrigin` binds a name point either to a catalogue metadata revision/field/range or to an exact
Prepared metadata/structure field/record/range. Prepared headings, symbols and content-extracted title/author
labels stay in the immutable Prepared artifact; CONTROL binds the exact Prepared source/profile and does not copy
those strings into metadata pages. Qdrant `name_text` is derived from the origin for search and is not body
evidence. A normalized label is not a body quotation; only a separately verified genuine retained body/container
mapping can supply a body Read location. The canonical name-field range is not that mapping.

Body units remain separate. W5 vectorizes both unit kinds, but a name-unit hit returns its NameOrigin location and
never a fabricated body excerpt. Catalogue rows and name-only results still exist for empty, binary, unsupported
and failed-extraction inputs. Name-text nominations are lexical evidence from source-global fields; they do not
absorb membership paths or claim typo tolerance. Keep provenance distinct between a direct catalogue path/membership
match (`catalogue_path`) and a `name_text` lane nomination (`lexical_name`). For unknown names/keywords, a caller
can start from collection orientation (Inspect) and authored guide cues or ask a natural-language meaning query;
purpose/why passages are ordinary verified source text, not inferred intent metadata.

Ranked body responses carry an excerpt of up to 512 verified UTF-8 bytes with an absolute range inside the cited
body unit. For semantic body nominations, the unit-level multivector score is not itself an excerpt location: use
the cached full-precision passage vectors and their exact saved byte ranges to choose the local best passage, then
verify and emit that same passage range. A no-literal-overlap semantic hit may not fall back to the unit start.
Name-unit nominations resolve their tagged NameOrigin and do not run body-passage excerpt selection. A semantic
name range is relative to that origin; it never becomes a body range because the point uses a common ID or vector
slot. The bridge preserves lane memberships/ranks for the emitted `signals`; a fused score alone does not
establish which lane matched.

<a id="semantic-coverage"></a>
### Semantic coverage state

One query/window selects exactly one compatible vector model profile; model A and B vectors never share one
semantic lane merely because dimensions match. State (`progress.semantic.state`):

| State | Condition |
|---|---|
| `lexical_only` | the profile has no eligible vector in the selected scope |
| `partial_hybrid` | some selected points have vectors, some do not |
| `full_hybrid` | every selected body point and every selected name point of that profile has its vector |
| `unknown` | the selected scope cannot be counted from the maintained counters |

Counting mechanism: CONTROL keeps, per `(physical generation, profile, point kind, scope_set_id)`, a `total` and a
`with_vectors` counter. Publication adds to `total` in the same commit that registers the points; the W8/W5 fill
batch increments `with_vectors` in the same commit as its `update_vectors` effect (a deleted point's counts are
removed with its validity close). A compiled `All` sums the profile's rows; a `Pages` scope sums the rows of the
`scope_set_id` clauses it selected. A scope narrowed by a path-prefix or source-key page cannot be summed from set
counters and reports `unknown` for the narrowed part unless its pages enumerate their points. The query returns
`{"body": {"covered": n, "total": m}, "name": {...}}`, or `"unknown"` per kind, never a ratio derived from returned
hits. Body and name are separate: complete name vectors of a binary source do not cover its absent body. New
background vectors can affect nominations in later batches, but do not reorder the emitted prefix. The counter
rows are specified by the [CONTROL](../search-control-redb/FUNCTIONS.md) owner; until they exist the state is
`unknown`, not guessed.

Long input queries use bounded UTF-8 windows and retain each window's exact query-byte range. For E5, tokenize
each query window with the selected profile and include `query: ` plus special tokens in its 512-token budget;
split at token-safe boundaries and continue through the remaining query tail instead of truncating. Each window
gets bounded lane nominations paired with bounded selector pages. Query/scope progress records actual root
nominations, and joint nomination coverage becomes complete only after both inputs reach EOF and every
window/selector pair has run. These are separate from vector coverage and approximate candidate-frontier
exhaustion. Results retain the window range that nominated them, and scores across windows are not comparable or
globally sorted.

## Scope and IDF

The request fields are defined [above](#search-request); source IDs and saved path/class scope are implemented for
Exact. W4 adds stable CollectionId membership selection to ranked Search. Compile it with exact path/class
selectors through [bounded scope compilation](search-access/FUNCTIONS.md#bounded-scope-compilation), whose paged
membership catalogue is authoritative and whose backend scope predicate is the scalar `scope_set_id`. Translate a
precise path prefix into a backend path predicate only when the filesystem-root plus collection-relative locator
equality is proven; otherwise use bounded source selectors. This selection contract also applies to the current
scoped Exact path.

[Selection](search-access/FUNCTIONS.md) owns base population versus request-only candidate narrowing.
Default is not explicit empty. Unknown/incomplete selection never widens. Collection selection narrows candidate
sources but never changes the fixed generation-wide IDF population; request-only filters remain. Incompatible
score populations are not sorted together.

## Evidence and coordinates

[Evidence](search-candidate-validator/FUNCTIONS.md) resolves backend hints in the pinned metadata snapshot, verifies
actual retained bytes and keeps raw/decoded/extracted coordinate domains distinct. The backend hint is exactly the
bridge's payload set: point `kind` (`unit` | `name_unit` | `relation`), `source_key` and the point id. The point id
selects the `generation_evidence` row, which carries the Prepared ref and range; there are no separate namespace or
source-id payload fields. A missing or corrupt object is not a fallback live pathname. A location-only response
makes no claim about body verification; any operation returning quoted text uses the retained reader. Measure
actual integrity/read cost, not just returned bytes.

## Ranking and completeness

Preserve each bounded lane batch's RRF order and lane ranks. Scores from different continuation intervals or
different vector-coverage states are not globally comparable; continuation appends newly discovered batches and
never reorders an emitted prefix. Bounded top-k/ANN nominations are not an exhaustive denominator or complete
negative. Do not add exact-count/refill/proof machinery to make them look complete. [Exact](search-exact/FUNCTIONS.md)
scans its declared retained inventory independently and names representation, coverage and gaps.

## Required navigation and later producers

Purpose-aware orientation (Inspect), scoped discovery, structure, relations (Follow) and direct source-range reads
(Read) are required outcomes. Read lands first (W1); Inspect/Follow land with W6 and gain relation and history
producers with W10/W11. Connect them through the same selection and retained-reader owners; do not create a second
evidence path or result store. Comparison consumes actual facts; syntax/name/literal observations are not
compiler-resolved semantics. Select concrete parser/indexer producers for the supported formats/languages; their
absence is a visible gap in the response, not a reason to call the whole navigation product delivered. No public
planning framework is needed.

## Next slice: direct retained read

Planned, not implemented. This is the first foundation for the connected
[guide/structure/read outcome](../../docs/implementation/README.md#next-product-work), not its completion.
Use the existing retained reader, protocol/client and CLI/MCP. Existing Search citations already contain Prepared
refs and ranges, so direct reading needs no search-engine or ranking change.

<a id="one-shot-search-cutover"></a>
### Existing Search as an entry point

Keep the current passage Search and its verified excerpts, count meaning and window anchors. Encode a reusable
read ref from its actual Prepared ObjectRef; ship the emitter and reader together. A caller can then read a known
range after session exit, without rerunning Search or keeping a window alive. Exact/outline/location producers can
emit the same ref when they have an actual supported Prepared artifact. Raw-only/gap results cannot invent one.

A future location-only projection may avoid body I/O when a task only needs locations; a useful verified excerpt
may save another call. Choose by the complete task, not a universal metadata-only rule. Document grouping is an
engine option for an actual document-selection task, not a prerequisite to orientation or Read. Any later change
in result unit or shape must move its protocol/window consumers together and keep selected work visible.

### First public contract

Add Read to the existing one-shot request/outcome, SDK and worker. Validate the nonempty request, refs and
targets before body I/O. The existing timeout/cancellation covers the whole request. No `max_output_bytes`
parameter is selected. The names below are fixed: the MCP input schema, the Skill, the CLI and the daemon use them
unchanged.

| Surface | Shape |
|---|---|
| MCP | Tool `eliot_read`, input `{"targets": [Target, ...], "timeout_ms"?: u64}`; `timeout_ms` default 120000 and, until W3d, at most 120000 (the existing `budget`) |
| CLI | `eliot-search read REF (--range START END \| --lines FIRST LAST)... [REF (--range ... \| --lines ...)...]...` with `--data-root`, `--config-file`, `--daemon` as for `exact` ([parsing](#cli-read-parsing)) |
| Target | `{"read_ref": "r1:1:2048:<hex64>", "start": 120, "end": 480}` (bytes, half-open) or `{"read_ref": ..., "line_start": 10, "line_end": 24}` (1-based, inclusive; [line rules](#read-lines)); exactly one complete form |
| Daemon frame | `ClientFrame::Read {request_id, remaining_ms, request: ReadRequest}` (JSON `"type": "read"`) next to `Query`/`RawExact`; outcome `QueryOutcome::Read {result: ReadResult}` (JSON `"status": "read"`) next to `RawExact` |

W1 does not add `query_ref`/`literal_ref` or `{"ref": Target}` request inputs; [W3d](#search-request) adds them
and reuses this Target shape.

<a id="read-dto"></a>
**Rust shapes.** New in [dto.rs](../search-provider-protocol/src/dto.rs) and re-exported from its `lib.rs`, with the
file's serde style; `Debug` redacts `text` the way `SearchExcerpt` does:

```rust
#[derive(Clone, Debug, PartialEq, Eq, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct ReadRequest {
    pub targets: Vec<ReadTarget>,
}

#[derive(Clone, Debug, PartialEq, Eq, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct ReadTarget {
    pub read_ref: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub start: Option<u64>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub end: Option<u64>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub line_start: Option<u64>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub line_end: Option<u64>,
}

#[derive(Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct ReadResult {
    pub headers: Vec<ReadHeader>,
    pub targets: Vec<ReadTargetOutcome>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub next: Option<ReadNext>,
}

#[derive(Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct ReadHeader {
    pub read_ref: String,            // the requesting targets' canonical read_ref
    pub source_namespace_id: String, // canonical UUID text of PreparedBinding.source_namespace_id
    pub source_id: String,           // canonical UUID text of PreparedBinding.source_id
    pub registration_revision: u64,  // PreparedBinding.registration_revision, >= 1
    pub input: ObjectRefDto,         // PreparedBinding.input, kind "source"
    pub spans: Vec<ReadSpan>,
}

#[derive(Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct ReadSpan {
    pub start: u64,
    pub end: u64,
    pub line_start: u64,
    pub line_end: u64,
    pub text: String,
}

#[derive(Clone, Debug, PartialEq, Eq, Serialize, Deserialize)]
#[serde(tag = "status", rename_all = "snake_case", deny_unknown_fields)]
pub enum ReadTargetOutcome {
    Complete { index: u64, header: u64, start: u64, end: u64 },
    Partial { index: u64, header: u64, start: u64, end: u64 },
    Unavailable { index: u64, missing: FailureCode },
    InvalidRange { index: u64, code: FailureCode },
}

#[derive(Clone, Debug, PartialEq, Eq, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct ReadNext {
    pub target_index: u64,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub start: Option<u64>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub end: Option<u64>,
}
```

Functions in the same file, used by the SDK, CLI, MCP and daemon (one implementation):

| Function | Rule |
|---|---|
| `read_ref_of(&ObjectRefDto) -> String` | `format!("r1:{}:{}:{}", version, bytes, digest)` of a validated Prepared ObjectRef |
| `parse_read_ref(&str) -> Result<ObjectRefDto, ProtocolError>` | Split on `:` into exactly four fields. Field 0 `r1`, else `READ_REF_UNSUPPORTED_VERSION` when it is `r` plus canonical decimal digits, otherwise `READ_REF_MALFORMED`. Fields 1 and 2 canonical decimal (no sign, no leading zero), field 3 exactly 64 lowercase hex, else `READ_REF_MALFORMED`. The result `{version, kind: prepared, digest, bytes}` must pass the existing private `ObjectRefDto::validate(&self, ObjectKindDto::Prepared)` (same file; today version 1, nonempty and at most 64 MiB: the 8/64 MiB Source/Prepared caps in that method are inherited until W3b removes them). If it fails and the same value with `version: 1` passes, the code is `READ_REF_UNSUPPORTED_VERSION`, otherwise `READ_REF_MALFORMED`; so W3b's acceptance of format 2 needs no parser change |
| `ReadRequest::validate(&self) -> Result<(), ProtocolError>` | No targets: `READ_TARGET_EMPTY`. Per target in order: `parse_read_ref`, then exactly one of {`start` and `end` both present} / {`line_start` and `line_end` both present} with no field of the other form, else `READ_TARGET_FORM`. Nothing else: reversed or out-of-bounds ranges are per-target outcomes |
| `ReadResult::validate_request(&self, &ReadRequest) -> Result<(), ProtocolError>` | The [result rules](#read-result-rules); any violation is `QUERY_MESSAGE_INVALID` (`ProtocolError::InvalidMessage`) |

[error.rs](../search-provider-protocol/src/error.rs) gains `ProtocolError::{ReadRefMalformed, ReadRefUnsupportedVersion,
ReadTargetEmpty, ReadTargetForm}` with codes `READ_REF_MALFORMED`, `READ_REF_UNSUPPORTED_VERSION`, `READ_TARGET_EMPTY`,
`READ_TARGET_FORM`. These are local rejections: the SDK, CLI and MCP run `ReadRequest::validate` before starting a
child (CLI: stderr `{"error":"<code>"}`, exit 2; MCP: the existing `error_reply`). The daemon runs the same check in
`ClientFrame::validate`; a frame failing it is the existing invalid-frame protocol failure, which the shipped
client never produces.

The daemon wire carries no new field on Search or Exact results: their `prepared` ObjectRef plus unit
`start/end` already identify a readable range. The SDK, CLI and MCP adapters render `read_ref` from that
`prepared` value next to each emitted range, so window caches and existing DTO validation stay unchanged. A
RawExact result has no Prepared artifact and gets no `read_ref`. Line targets are converted in the daemon over
the verified saved text; the caller never computes byte offsets. Every delivered span reports both its byte
range and its first/last line. Reuse this target shape for a fragment, section, definition or use site; no
separate node handle or reference registry is needed. A Search hit's `evidence.line_start`/`line_end` are
zero-based and end-exclusive, so the same lines as a Read target are `line_start + 1` through `line_end`.

A request whose `ClientFrame::Read` does not fit `MAX_CLIENT_FRAME_BYTES` is not refused. `read_owned_child`
sends consecutive chunks, each the longest prefix of the remaining targets whose frame fits, one owned child per
chunk in order, and merges the results: target indices are offset back to the caller's, headers with the same
`read_ref` merge their spans by the [span rule](#read-spans) and `header` indices are renumbered. The next chunk is
sent only after the previous one returned `Read` without `next`; a chunk result with `next` ends the call with that
`next` mapped to caller indices. A `Failed`/`Cancelled` terminal or client error of any chunk is the whole call's
outcome and earlier chunks are discarded (unfinished work is never presented as a smaller success). After W3d
deletes `MAX_CLIENT_FRAME_BYTES`, the same split uses `MAX_FRAME_BYTES`; the public shapes do not change.

The reference spelling is `r1:<object-format>:<byte-length>:<blake3>`: Prepared kind is implied, numeric fields
are canonical decimal without leading zeroes, and the digest is 64 lowercase hexadecimal characters. Validate
against existing Prepared ObjectRef limits through the private `ObjectRefDto::validate(&self, ObjectKindDto::Prepared)`,
which `parse_read_ref` can call because both live in dto.rs (currently object-format 1 and the inherited 64 MiB cap;
W3b makes it accept format 2 and removes the cap, which then needs no Read change). Reject unknown versions/malformed refs
before storage I/O. A reference emitter uses the actual Prepared ObjectRef from its checked source binding;
Read verifies the addressed artifact and its embedded PreparedBinding. The ref is a locator, not a claim that the body was just
verified. The binding supplies source namespace/ID, registration revision, input ObjectRef and settings.
No generation, session, current-state lookup or new reference registry is needed to read it.

<a id="read-verification"></a>
**Verification.** The daemon turns each target's validated `ObjectRefDto` (from `parse_read_ref`) into the store's
`ObjectRef` with `retained_object_ref(&ObjectRefDto) -> Result<ObjectRef, QueryFailure>`, added to
[exact_literal.rs](../../bins/eliot-searchd/src/exact_literal.rs) beside its inverse `object_ref`: `format_version =
version`, kind mapped, `byte_length = bytes`, and the digest decoded by the new
`Blake3Digest32::from_hex(&str) -> Option<Blake3Digest32>` in [ids.rs](../search-contracts/src/ids.rs) (exactly 64 lowercase
hex characters, else `None`; the workspace's only hex-to-digest decoder). A `None` there is `QUERY_MESSAGE_INVALID`,
unreachable after `parse_read_ref`. Read then reads the Prepared object with
[`read_object(root, reference, maximum_bytes, deadline, cancel)`](../search-source/search-revision-store/src/lib.rs),
passing `maximum_bytes = reference.byte_length` (Read adds no ceiling; the 64 MiB Prepared cap applies only through
`parse_read_ref` until W3b), then calls
[`inspect_prepared_utf8(&bytes, limits, deadline, cancel)`](../search-prep/search-unitizer/src/prepared.rs) with every
`PreparationLimits` field equal to `bytes.len()` (an artifact cannot exceed its own length, so these are no
ceiling). `inspect_prepared_utf8` checks the header binding (registration revision >= 1, supported settings), the
saved text length against `binding.input.byte_length` and the saved text's BLAKE3 against `binding.input`'s digest
(`content` in [prepared/decode.rs](../search-prep/search-unitizer/src/prepared/decode.rs)). For Prepared codec 1 the
saved text is the Source bytes, so this proves text equals Source without opening the Source object: Read does not
read it and has no `SOURCE_OBJECT_MISSING` status. `decode_prepared_utf8` is not used (it needs a
`CurrentSourceRecord` from CONTROL). The program that lands Prepared codec 2 extends `inspect_prepared_utf8` for
representation kind 2 as the [preparation recipe](../search-prep/README.md#prepared-codec-2) defines; Read keeps the
same call and uses the returned view.

| Owner error | Read result |
|---|---|
| `ObjectStoreError::Missing` | that target `unavailable`, `missing: "PREPARED_OBJECT_MISSING"`; other targets continue |
| `ObjectStoreError::Deadline` / `Cancelled`, `PreparationError::Deadline` / `Cancelled` | existing deadline/cancel terminal |
| other `ObjectStoreError` (integrity, not regular file, I/O, allocation) | `Failed {code: error.code()}`, e.g. `OBJECT_INTEGRITY_FAILURE` |
| `PreparationError::BindingMismatch` or `IntegrityFailure` | `Failed {code: "READ_BINDING_MISMATCH"}`: the artifact verified, but its saved text is not the bound Source content or its binding is invalid |
| other `PreparationError` (e.g. `InvalidArtifact`, `InvalidSettings`) | `Failed {code: error.code()}`, e.g. `PREPARATION_ARTIFACT_INVALID` |

<a id="read-lines"></a>
**Lines.** Lines are the Prepared logical lines of the materializer's
[`scan_lines`](../search-prep/search-materializer/src/utf8/scan.rs): a line ends after `\r\n` (one 2-byte terminator),
a lone `\n` or a lone `\r`; text after the last terminator is a final line; empty text has no lines; a text ending in a
terminator has no extra empty line. Read numbers them from 1. A line target `[line_start, line_end]` (inclusive)
reads bytes from the start of line `line_start` to the end of line `line_end` including its terminator. For a
delivered span or byte target, `line(b)` is 1 plus the number of terminators that end at or before byte `b` (the byte
between `\r` and `\n` of one `\r\n` belongs to that line); a nonempty range `[start, end)` reports
`line_start = line(start)` and `line_end = line(end - 1)`, an empty range reports `line(start)` for both. These are
the same lines as Search's unit coordinates; Exact's `line` counts `\n` only and differs for lone `\r`.

| target `status` | Values |
|---|---|
| `complete` | the whole requested range is covered by `headers[header].spans` |
| `partial` | only the last target of a page that filled; `[start, end)` is the delivered prefix |
| `unavailable` | `missing: "PREPARED_OBJECT_MISSING"` (the Prepared object is absent from this root) |
| `invalid_range` | `code`, checked in this order: `READ_RANGE_REVERSED` (`start > end` or `line_start > line_end`), `READ_LINE_OUT_OF_BOUNDS` (`line_start == 0` or `line_end` greater than the line count), `READ_RANGE_OUT_OF_BOUNDS` (`end` greater than the text length), `READ_RANGE_NOT_UTF8_BOUNDARY` (`start` or `end` not a scalar boundary) |

| Other results | Values |
|---|---|
| request rejections | `READ_REF_MALFORMED`, `READ_REF_UNSUPPORTED_VERSION`, `READ_TARGET_EMPTY`, `READ_TARGET_FORM`, local before any child ([above](#read-dto)) |
| terminal failures | the [verification table](#read-verification); `READ_PAGE_EMPTY` when not even the first target's outcome fits one terminal frame; existing deadline/cancel/transport codes unchanged |
| CLI exit | 0 when every target is `complete` and `next` is absent; 3 when any target is `partial`, `unavailable` or `invalid_range` or `next` is present; 2 for a rejection or `Failed`; 124 deadline; 130 Ctrl-C/`Cancelled` (the existing `failure`/`render` codes in [search_command.rs](../../bins/eliot-search/src/search_command.rs)) |

`Terminal.outcome` of a Read:

```json
{"status": "read", "result": {
  "headers": [{"read_ref": "r1:1:2048:9f3c…", "source_namespace_id": "…", "source_id": "…",
               "registration_revision": 3, "input": {"version": 1, "kind": "source", "digest": "…", "bytes": 1900},
               "spans": [{"start": 100, "end": 1200, "line_start": 7, "line_end": 41, "text": "…"}]}],
  "targets": [
    {"status": "complete", "index": 0, "header": 0, "start": 120, "end": 480},
    {"status": "unavailable", "index": 1, "missing": "PREPARED_OBJECT_MISSING"},
    {"status": "invalid_range", "index": 2, "code": "READ_RANGE_OUT_OF_BOUNDS"},
    {"status": "partial", "index": 3, "header": 0, "start": 480, "end": 1200}],
  "next": {"target_index": 3, "start": 1200, "end": 1900}}}
```

A ref from another data root or a collected object both report `PREPARED_OBJECT_MISSING`: the ref carries no
root identity by design.

Raw-only/gap results have no invented Prepared ref. Standalone Read omits QuerySummary and source_info lookup,
even if the reusable client enables those options. Saved path hints belong to catalogue-backed operations;
the artifact has no path locator to recover. Read proves its stored registration/content binding, not a historical CONTROL row_revision
or live filesystem state. Do not open a published view or a backend just to read an explicit retained reference.

### Batch and failure behavior

Half-open byte ranges address saved UTF-8 text. Validate bounds and UTF-8 boundaries, including a valid empty
range. Process targets in input order and keep one verified body at a time: adjacent targets with the same ref
reuse it, a later target with an earlier ref verifies that object again. No reordering or whole-batch buffering.
Today's per-object size checks are ceilings that [W3](../../docs/implementation/README.md#w3) removes; Read adds none
of its own and never turns sizes into a per-request quota that stops before later accepted targets.

<a id="read-spans"></a>
One header per distinct `read_ref` per reply, created at that ref's first target outcome other than `unavailable`
(an empty target still creates it). Its spans are sorted by `start`; a new range that overlaps or touches
(`a.end == b.start`) existing spans merges with them into one span whose `line_start`/`line_end` are recomputed, so
consecutive spans always satisfy `spans[i].end < spans[i+1].start`. An empty range adds no span.

| Condition | Result |
|---|---|
| Malformed request/ref, unknown version or incomplete target form | Local rejection before any child; no implicit decode/fallback |
| Missing Prepared object | Per-target `unavailable`; process the other targets |
| Other object/store I/O errors | The owner's typed failure ([table](#read-verification)); a transient failure is not missing evidence |
| Reversed, out-of-bounds or non-scalar-boundary range | Per-target `invalid_range`; no content for that target |
| Corruption or invalid saved binding | Fail the complete terminal; emit no evidence from it |
| Terminal frame fills | Delivery page with exact `next`; the original request remains unfinished |
| Deadline/cancellation or transport failure | Existing typed terminal/cleanup behavior; never completed work |

**Delivery page.** One terminal holds the longest input-order prefix of the delivery whose JSON fits
`MAX_BODY_BYTES` (the existing 8 MiB frame body). The daemon counts as it builds: the serialized length of the
empty shell (`Terminal {request_id, outcome: Read {headers: [], targets: []}, summary: None}`) plus an 80-byte
reserve for the largest `next`, then each element (header, span, target outcome) before it is added, with one
separator byte when its array is already nonempty; replacing a merged span re-counts it. Lengths come from the
protocol's existing counting writer (`fits` in [frame.rs](../search-provider-protocol/src/frame.rs)), exposed as
`serialized_len(&impl Serialize) -> Result<Option<usize>, ProtocolError>` (`None` past `MAX_BODY_BYTES`). When a
target's new text does not fit, the daemon keeps the longest scalar-boundary prefix whose escaped length fits
(serde_json escaping: `"` and `\` 2 bytes; `\n`, `\r`, `\t`, U+0008, U+000C 2 bytes; other U+0000–U+001F 6 bytes;
every other scalar its UTF-8 length), records that target `partial` with the delivered `[start, end)`, sets
`next = {target_index, start: delivered end, end: requested end}` and stops. If that prefix is empty, the target gets
no outcome and `next = {target_index}`. If even the first target's outcome cannot fit, the request fails with
`READ_PAGE_EMPTY`. The frame is encoded by `prepare_read(request_id, ReadResult) -> Result<Vec<u8>, ProtocolError>`
in frame.rs (validates, then encodes like `prepare_raw_exact`); serialized JSON or text is never clipped.

`next` names the first unfinished target relative to this call's targets. With `start`/`end` it is the exact
remaining byte suffix of a partially delivered target, in bytes even when the original target was a line target;
without them the target was not started. Omit `next` only after every target has an outcome. Resume by submitting
`targets[next.target_index..]`, replacing the first with `{read_ref, start, end}` when `next` carries them; new-call
indices restart at zero. Span merging is per reply, with no cross-call memory.

<a id="read-result-rules"></a>
`ReadResult::validate_request` (SDK, before returning) checks: `targets[i].index == i` for every listed outcome;
without `next`, one outcome per request target and no `partial`; with `next`, at most one `partial`, only as the last
outcome, then `next.target_index` equals its index and `next.start` equals its `end`, otherwise `next.target_index`
equals the number of outcomes and `next` has no `start`/`end`; every `complete`/`partial` outcome names an existing
header whose `read_ref` equals its request target's, a byte-form `complete` outcome repeats the request's `start`/`end`,
and its range lies inside that header's span union; headers have distinct `read_ref`, canonical UUIDs,
`registration_revision >= 1`, a valid Source `input`, spans sorted with `spans[i].end < spans[i+1].start`,
`text.len() == end - start` and `1 <= line_start <= line_end`.

### Existing execution path

New daemon code lives in one new module, `bins/eliot-searchd/src/retained_read.rs`, declared `mod retained_read;` in
the daemon's bin root [entry.rs](../../bins/eliot-searchd/src/entry.rs) (`[[bin]] path = "src/entry.rs"`); no new
crate. Admission is today's: the framed worker opens the root with `open_plain` (exclusive root lock,
[framed_search.rs](../../bins/eliot-searchd/src/framed_search.rs) `worker_result`), so a concurrent Index/Search
returns `ROOT_BUSY` (`QueryFailure::root` in [verified_query.rs](../../bins/eliot-searchd/src/verified_query.rs)), and
a second call in the same MCP process while one runs returns `MCP_ROOT_BUSY` (its one admission permit in
[server.rs](../../bins/eliot-search-mcp/src/server.rs) `one_shot`). W3a later makes Read a shared reader without
changing this contract.

1. **Protocol** ([dto.rs](../search-provider-protocol/src/dto.rs), `frame.rs`, `error.rs`, `lib.rs`): the shapes and
   functions above; `ClientFrame::Read`; `include_source_info()`/`include_summary()` return false for it;
   `ClientFrame::validate` checks `remaining_ms` like the other data frames and calls `ReadRequest::validate`;
   `QueryOutcome::Read` plus the same variant in the manual `QueryOutcome` deserializer (`DecodedOutcome`);
   `Terminal::validate` validates a Read result's own shape and rejects any `summary` on it;
   `Terminal::validate_request` matches `ClientFrame::Read` before its `limit` extraction and accepts `Read`
   (through `ReadResult::validate_request`), `Cancelled` or `Failed`, each without `summary`; `prepare_read` and
   `serialized_len` in frame.rs.
2. **SDK** ([child.rs](../search-provider-client/src/child.rs), [lib.rs](../search-provider-client/src/lib.rs)):
   `child::Request::Read(ReadRequest)` builds `ClientFrame::Read` without the forced `include_summary`/source-info
   flags and decodes with `requested_limit = MAX_ITEMS` (`Terminal::validate` uses the limit only for
   Complete/RawExact/DecodedUtf8; after W3d replaces it with `page_size`, Read passes 1); `QueryClient::read_owned_child(exe, args, ReadRequest, deadline, cancelled)` runs
   `ReadRequest::validate` and the chunking above. Re-export `read_ref_of`/`parse_read_ref`.
3. **Daemon**: `Request::Read(ReadRequest)` in the framed worker's `Request`; `accept` maps `ClientFrame::Read`
   to it; `worker_result` branches after `open_plain` and before `pin_published`, calling
   `retained_read::execute(&root, &request, deadline, cancel) -> Encoded`, and keeps the root guard through
   terminal flush/stream closure as for the other requests. `execute` follows the verification, line, span and
   page rules above and encodes with `prepare_read`; refs reach `read_object` through `retained_object_ref` and
   `Blake3Digest32::from_hex` ([verification](#read-verification)). Read needs neither Qdrant nor a view.
4. **CLI** ([app.rs](../../bins/eliot-search/src/app.rs), [search_command.rs](../../bins/eliot-search/src/search_command.rs)):
   `parse_read` dispatched from `standalone_invocation` like `parse_exact`; `Parsed::Read {settings, daemon, request}`;
   `run_read` beside `run_raw_exact` (same `COMMAND_TIMEOUT`, daemon path and `--search-stdio` arguments) calling
   `search_command::run_read` → `read_owned_child`; `render` maps `QueryOutcome::Read` to exit 0 or 3 as above;
   the help text lists `read`. The CLI also renders `read_ref` into Search, DecodedUtf8 and session output
   ([CLI recipe](../../bins/eliot-search/FUNCTIONS.md#read-ref-rendering)).
5. **MCP** ([server.rs](../../bins/eliot-search-mcp/src/server.rs)): `ReadArgs {targets: Vec<ReadTargetArgs>,
   timeout_ms}` and `ReadTargetArgs {read_ref, start?, end?, line_start?, line_end?}`, both
   `#[derive(Deserialize, schemars::JsonSchema)] #[serde(deny_unknown_fields)]`, `timeout_ms` defaulting through the
   existing `default_timeout`; tool `eliot_read` (read-only annotations) converts to `ReadRequest`, runs
   `ReadRequest::validate` and `budget`, then `one_shot` with `Query::Read(ReadRequest)` and `include_source_info =
   false`; the query thread calls `read_owned_child` with `config.arguments(false, false)`. The reply is the full
   validated Terminal JSON as one text block, like the other tools; `read_ref` insertion into Search/Exact/window
   output follows the [MCP recipe](../../bins/eliot-search-mcp/FUNCTIONS.md#read-ref-rendering). The tool's input
   schema is the schemars schema of `ReadArgs`; there are no separate schema files.
6. **Skill** ([SKILL.md](../../integrations/eliot-search/skills/eliot-search/SKILL.md)): add `eliot_read` to the tool
   list and one rule: read a known `read_ref` range directly with `eliot_read` (bytes or lines) instead of searching
   again; quote its span text and keep `read_ref` plus the byte range as the citation.

<a id="cli-read-parsing"></a>
**CLI parsing.** After `read`, tokens are settings, REF tokens and range flags, in any order. `--data-root`,
`--config-file`, `--daemon` at most once each, as in `parse_exact`; `--qdrant-url`, `--limit` and `--source-info` are
`USAGE_ERROR`. A token not starting with `--` is a REF and opens a target group; each following `--range START END`
or `--lines FIRST LAST` (two canonical decimals, `canonical_decimal(v, true)`) adds one target with that REF. A range
flag before any REF, a REF with no range flag, or a missing value is `USAGE_ERROR`. Targets keep argv order. REF
syntax is checked by `ReadRequest::validate` (`READ_REF_MALFORMED`, exit 2).

This reader hashes the complete Prepared object, so a tiny returned range is not cheap random I/O; W3's segmented
objects remove that cost. Keep cancellation and the stopped-root collector's exclusion; do not conceal that cost
by returning less requested work.


<a id="next-slice-paged-catalogue"></a>
## Guide, outline and link navigation

Inspect and Follow (W6) are planned consumers of the same retained reader and Prepared artifact, not a new
project/graph store. Both pin one published view, return its identity and repeat it on later calls. Shared wire
rules: serde snake_case, frames tagged `type`, outcomes tagged `status`, `deny_unknown_fields`; every location
that can be read is a [Read target](#first-public-contract) (`{read_ref, start, end}`), so a result is directly
usable by `eliot_read` without line or offset arithmetic.

**Names.** Content Inspect: `ClientFrame::Inspect {request_id, remaining_ms, request: InspectRequest}`, outcome
`QueryOutcome::Inspect {result}`, MCP `eliot_inspect`, CLI `eliot-search inspect`. Follow: `ClientFrame::Follow`,
`QueryOutcome::Follow`, `eliot_follow`, `eliot-search follow`. Root `inspect-data-root` is unrelated and keeps its
spelling. Code touchpoints: `Request` enum and `worker_result` in
[framed_search.rs](../../bins/eliot-searchd/src/framed_search.rs) (two new arms after `pin_published`; a bare
`ref` origin branches before it, like Read), new modules `inspect.rs` and `follow.rs` beside `retained_read.rs`,
DTOs in [dto.rs](../search-provider-protocol/src/dto.rs), SDK `inspect_owned_child`/`follow_owned_child`, MCP tools
in [server.rs](../../bins/eliot-search-mcp/src/server.rs), CLI commands in
[app.rs](../../bins/eliot-search/src/app.rs).

<a id="view-identity"></a>
### View identity, cursors and failures

`view` is `{"namespace": "<generation namespace uuid>", "sequence": 7}` (both parts of `PublishedView.generation`;
the bare sequence in Search evidence is insufficient). A first call omits it and receives it; a later call repeats
it. A different pin fails with `VIEW_CHANGED` and the caller reorients. Already emitted `r1` refs stay readable
under their own binding. A bare `ref` origin needs no view and returns none. No retained-view sessions, leases or
historical generation lookup.

Paging is stateless: `page_size` (u32 >= 1, default 50 for Inspect lists, 20 for Follow) and `after` (opaque
`c1:<base64url>` from the previous `next.after`). The cursor binds view, origin, filters and the last key; a
changed pin fails `VIEW_CHANGED`, a malformed or foreign cursor `CURSOR_INVALID`. `next` is omitted when the list is
complete; it never means "unseen matches exist" for relations (see [coverage](#follow-relations-and-history)).

| Code (`Failed`) | Meaning |
|---|---|
| `VIEW_CHANGED` | Expected `view` differs from the current pin |
| `CURSOR_INVALID` | `after` malformed, for another request, or for another view |
| `INSPECT_ORIGIN_FORM` / `FOLLOW_ORIGIN_FORM` | `origin.kind` missing/unknown or fields of two forms |
| `INSPECT_INCLUDE_UNKNOWN` / `FOLLOW_RELATION_UNKNOWN` | unknown `include` or `relations` token |
| `INSPECT_MAP_NEEDS_SCOPE` | `include: ["map"]` with a `path` or `ref` origin ([orientation map](#orientation-map)) |
| `FOLLOW_RECORD_INVALID` | `record.index` outside the verified artifact's records, or kind mismatch |
| `READ_RANGE_*`, `READ_REF_*` | the [Read codes](#first-public-contract), reused for `ref` origins |
| `SCOPE_COLLECTION_UNKNOWN`, `SCOPE_PATH_INVALID` | as for [Search scope](#search-request) |

Per-item conditions are not failures: an unknown path is `status: "not_found"`, several memberships
`status: "ambiguous"`, a missing producer a `gaps` entry.

<a id="inspect"></a>
### Inspect

```json
{"type": "inspect", "request_id": 1, "remaining_ms": 60000, "request": {
  "origin": {"kind": "ref", "read_ref": "r1:1:2048:9f3c…", "start": 120, "end": 480},
  "include": ["container", "outline", "links"], "page_size": 50}}
```

`origin` forms (exactly one `kind`):

| `kind` | Fields | Default `include` |
|---|---|---|
| `scope` | optional `scope` object ([as Search](#search-request); absent = all collections) | `guides`, `facets` |
| `path` | `path` (collection-relative), optional `collection` name or `collection_id` | `outline`, `links`, `guides` |
| `ref` | `read_ref`, optionally `start`+`end` or `line_start`+`line_end` | no range: `outline`, `links`; range: `container` |

`include` tokens: `container`, `outline`, `siblings`, `links`, `guides`, `facets` (collection/type counts from the
catalogue), and from W12a `map` ([orientation map](#orientation-map)). A W6 response contains no `map`. Path resolution, outline loading and cue
reading are internal steps of one operation under the same view; they are never separate RPCs.

```json
{"status": "inspected", "result": {
  "view": {"namespace": "5b0d…", "sequence": 7},
  "origin": {"kind": "ref", "read_ref": "r1:1:2048:9f3c…",
             "source": [{"collection": "docs", "path": "architecture/README.md"}]},
  "container": {"kind": "section", "name": "Evidence", "level": 2,
    "heading": {"start": 100, "end": 112, "read": {"read_ref": "r1:1:2048:9f3c…", "start": 100, "end": 112}},
    "section": {"start": 100, "end": 900, "line_start": 7, "line_end": 31,
                "read": {"read_ref": "r1:1:2048:9f3c…", "start": 100, "end": 900}},
    "parent": {"id": 0, "kind": "section", "name": "Query", "level": 1,
               "read": {"read_ref": "r1:1:2048:9f3c…", "start": 20, "end": 2000}},
    "alternatives": [], "crosses": []},
  "outline": {"entries": [
    {"id": 1, "kind": "section", "name": "Evidence", "level": 2, "parent": 0,
     "read": {"read_ref": "r1:1:2048:9f3c…", "start": 100, "end": 900}}], "total": 14},
  "links": [{"index": 3, "text": "direct read", "destination": "../search/README.md#read",
             "site": {"read_ref": "r1:1:2048:9f3c…", "start": 410, "end": 452}}],
  "gaps": [{"missing": "GUIDE_NONE", "detail": "no guide candidate under this scope"}],
  "next": {"after": "c1:…"}}}
```

| Field | Meaning |
|---|---|
| `container` | Smallest recorded section/definition extent containing the whole range; `heading` (own span) and `section` (whole extent) are separate read choices; `alternatives` lists equally applicable containers; `crosses` lists the intersecting siblings when the range spans them (never attributed to the first). Absent when no container is recorded; the range itself stays readable |
| `outline.entries` | Records in artifact order: `id` is the zero-based record index in this immutable Prepared artifact, `parent` an `id` or null, `kind` is `section`/`definition`/producer kinds, `read` the extent; paged by `after`. `total` counts records. A `definition` entry (Prepared OUTLINE) adds `roles` (role names from the record's bitmask: `function`, `method`, `class`, `interface`, `module`, `macro`, `type`, `other`), `line_start` of its name, and `owner: {"type": text, "trait": text}` read from the record's owner ranges (`trait` omitted for an inherent impl; `owner` omitted when the record has none) |
| `links[].index` | Occurrence index inside this artifact; the only handle `follow` accepts. `destination` is the authored text; `site` the use-site. Resolution happens at Follow time |
| `guides[]` | Candidates, below |
| `preparation` | For a `path` or `ref` origin: `{"state": "ready"\|"gap"\|"pending", "gap"?: cause, "complete": bool, "pages"?: {"total": n, "gaps": [{"page": n, "cause": cause}]}, "producer_gaps": [{"producer": relation_producer-style identity, "cause": cause}]}`. Causes are the [preparation cause names](../search-prep/README.md#prepared-codec-2) in lower case (`pdf_encrypted`, `pdf_page_no_text`, `producer_crashed`); `gap` is a whole-source CONTROL gap (no artifact), `pages` comes from PAGE/PAGE_GAP records of an Extracted artifact (gaps in page order, paged by the same `after`), `producer_gaps` from GAP records, `complete` from the artifact trailer |
| `facets` | `{"collections": [{"name", "sources", "by_class": {...}}]}` from the catalogue |
| `gaps[].missing` | `STRUCTURE_UNAVAILABLE` (Prepared v1 or no producer for this format), `LINKS_UNAVAILABLE`, `GUIDE_NONE`, `PRODUCER_UNAVAILABLE` with `detail` naming it |
| `status` | `inspected`; `not_found` (path unknown in the view); `ambiguous` with `choices: [{collection, path, read_ref?}]` (all matches, none chosen) |

Names, kinds and signatures appear only when the producer recorded them; a Prepared display label can be
normalized, so the exact source range is kept separately and `read` uses it only when the producer maps it.
Siblings and wider outlines are explicit `include` requests, never read bodies. An incomplete delivery page keeps
its `next` and says so; narrowing hints or counts never replace requested entries. For a Search hit use
`SearchExcerpt.start/end` (not the larger unit range); for DecodedUtf8 Exact use `representation_start/end`; Raw
Exact needs a checked identity map to a Prepared representation. Rank, unit and citation of the hit are unchanged;
the cue is attached by the caller's follow-up Inspect, not added to every hit.

<a id="guide-candidates"></a>
**Guide candidates** (`origin.kind = scope|path`, `guides`). A candidate is a source in the scope whose
collection-relative stem (case-insensitive) is `readme`, `index`, `overview`, `architecture`, `design`, `guide` or
`agents`, with extension `md`, `markdown`, `rst`, `adoc` or `txt`, or any source below a directory named `adr`,
`adrs`, `decisions` or `docs/adr`. Order: collection-relative path depth ascending, then the stem list order,
then path. Each candidate is returned as `{"collection", "path", "basis": "filename", "depth": 0,
"first_paragraph": {"text", "read": Target}}`; the paragraph is the first paragraph after the title heading, read
through the retained reader and verified. No candidate is marked authoritative or selected, and filename never
becomes authority; conflicting or historical candidates stay side by side for the caller. Candidates are paged
(`page_size` default 10) and only the returned page's paragraphs are read. Absence is `GUIDE_NONE`, with
structure and Search as the fallback.

**Fragment slug dialect** (link fragments and heading anchors): GitHub's. Heading text content without markup,
lowercased; remove everything except Unicode letters, digits, spaces, hyphens and underscores; spaces become `-`;
the second and later identical slugs in one document get `-1`, `-2`, in document order. A fragment is
percent-decoded and lowercased before comparison. Explicit anchors (Prepared ANCHOR records: `<a id="…">` or
`<a name="…">`, compared case-sensitively after percent-decoding) are checked first and resolve to their heading's
section when one follows, else to the anchor position; then the slugs. Another dialect reports
`fragment_unsupported`.

<a id="follow"></a>
### Follow

```json
{"type": "follow", "request_id": 1, "remaining_ms": 60000, "request": {
  "origin": {"kind": "record", "read_ref": "r1:1:2048:9f3c…", "record": {"kind": "link", "index": 3}},
  "view": {"namespace": "5b0d…", "sequence": 7}, "page_size": 20}}
```

| `origin.kind` | Fields | Used for |
|---|---|---|
| `record` | `read_ref`, `record: {kind: "link"\|"citation", index}` | A link/citation occurrence emitted by Inspect |
| `range` | `read_ref`, `start`, `end` (or lines) | A location: definitions, references, calls, history |
| `commit` | `read_ref` of the commit source | Changed locations of a commit |

Other fields: `relations` (subset of `link`, `citation`, `definition`, `reference`, `call`, `implementation`,
`import`, `commit`; default: all that the origin supports), `direction` (`out` = what the origin points at, `in`
= what points at it; defaults in the table below), optional `scope` (limit targets), `view`, `page_size`, `after`.

```json
{"status": "followed", "result": {
  "view": {"namespace": "5b0d…", "sequence": 7},
  "targets": [{"relation": "link", "direction": "out", "resolution": "resolved",
    "destination": "../search/README.md#read", "collection": "docs", "path": "search/README.md",
    "read": {"read_ref": "r1:1:4096:77aa…", "start": 880, "end": 1500},
    "site": {"read_ref": "r1:1:2048:9f3c…", "start": 410, "end": 452}}],
  "coverage": [{"relation": "link", "complete": true}], "gaps": []}}
```

Link records are read from the verified stored artifact, never from caller text. Check the embedded source
namespace/ID and Prepared binding against `PublishedView::source`, then resolve the destination through the
captured source locator inside the scope, at Follow time so a new view cannot reuse a stale edge. `resolution` is
`resolved`, `unresolved` (local path absent), `external` (URL; never fetched), `fragment_missing`,
`fragment_unsupported` or `ambiguous` (all choices listed, none chosen). A Markdown link into code is an authored
route, not a caller. A `citation` record returns the cited Read target with its [staleness](#version-bound-notes).

<a id="follow-relations-and-history"></a>
#### Relations (W10) and history (W11)

Code relations are Qdrant points of kind `relation` projected from two producers: ELIOT's own tree-sitter tags
captures, and optional relations imported from `codebase-memory-mcp` (no SCIP). Each target carries a `binding`:

| `binding` | Meaning |
|---|---|
| `name_resolved` | Matched by name through ELIOT's tag captures within scope and imports; not compiler-resolved, may over- or under-approximate |
| `graph_resolved` | From the imported graph; carries `strategy` (the importer's resolution method) and `confidence` (0..1, at most three decimals: the stored per-mille value / 1000, [conversion](../search-prep/README.md#relation-confidence)) |
| `unbound` | A relation record exists but its location cannot be bound to retained bytes (path mismatch, or the anchor text is not at the stated line of this revision); no `read` target, reported rather than hidden |

History (W11): each commit is a source in the repository's history namespace (message, author date, changed paths,
each path's git blob id); `commit` relation points carry `path_key` and `blob_id`. From a `range` origin the daemon
computes the git blob id of the origin's verified retained Source bytes and returns first the commits that
produced that exact blob (`binding: "blob_bound"`), then earlier commits that touched the same path
(`binding: "path_only"`). From a `commit` origin,
`direction: "out"` returns the changed locations, each with a Read target when the changed blob is retained.

```json
{"relation": "call", "direction": "in", "binding": "name_resolved", "producer": "tree-sitter-tags@tree-sitter-rust 0.24.2",
 "name": "open_plain", "collection": "eliot", "path": "bins/eliot-searchd/src/framed_search.rs",
 "read": {"read_ref": "r1:1:9100:be01…", "start": 812, "end": 822}}
{"relation": "call", "direction": "in", "binding": "graph_resolved", "producer": "codebase-memory-mcp@0.9.0",
 "strategy": "suffix_match", "confidence": 0.82, "read": {"read_ref": "r1:1:9100:be01…", "start": 2210, "end": 2220}}
{"relation": "commit", "direction": "in", "binding": "blob_bound",
 "commit": {"id": "7ac7bd2e…", "author": "…", "author_date": "2026-11-30T12:00:00Z", "subject": "docs: …",
            "read": {"read_ref": "r1:1:310:c0de…", "start": 0, "end": 310}}}
```

| Relation | Origin | Default `direction` | Result |
|---|---|---|---|
| `link` | record | out | link destination (resolved at Follow time) |
| `link` | range | in | links pointing at the range's source (W12a reverse index) |
| `citation` | record | out | cited Read target and its status |
| `citation` | range | in | notes citing this source (W12a) |
| `definition` | range (use site) | out | definitions of the name |
| `reference` | range (definition) | in | use sites |
| `call` | range | in (`out` = callees) | callers |
| `implementation` | range | in | implementors / implemented interface with `out` |
| `import` | range (file) | out (`in` = importers) | imported/importing files |
| `commit` | range | in | commits changing the location |
| `commit` | commit | out | changed locations |

<a id="code-relation-lookup"></a>
**Code relations with `direction: "in"` (`call`, `reference`, `implementation`).** From a `range` origin:

1. **Name.** Read the origin's Prepared artifact (the [Read verification](#read-verification)) and take the innermost
   W9 OUTLINE record whose `def_start..def_end` contains the origin range; the name is the text at its
   `name_start..name_end`. With no covering OUTLINE record the result is empty with a `gaps` entry
   `PRODUCER_UNAVAILABLE`, `detail: "no outline definition covers the range"`.
2. **Key.** Code relation points carry `target_key = "name:" + <target name>` (the RELATION record's `target_name`:
   the tags `@name` text, or the graph's short name); the key is not collection-qualified because one source can
   belong to several collections. Link points carry `target_key = <collection_id> + "/" + <normalized relative path>`;
   the `name:` prefix cannot collide with a UUID.
3. **Lookup.** Scroll Qdrant `relation` points by point id with `kind = "relation"`, `relation_kind` = the requested
   kind, `target_key = "name:" + name`, the pinned validity filter and the request's compiled scope (the same
   `scope_set_id` selector as Search; absent scope = every registered collection). Each point resolves through
   `generation_evidence` (Relation location) and returns its `binding`, `relation_producer`, the origin
   membership and a `read` target from `prepared_ref`, `range_start`, `range_end`; `unbound` points return no
   `read`. `next` is the last point id. Name matching over-approximates (same-named definitions share callers)
   and `coverage[].complete` stays false.

`direction: "out"` from a range lists the RELATION records of the origin's own Prepared artifact whose origin lies
inside the range (no Qdrant lookup), each with its `target_name`.

`coverage[]` names, per requested relation, `{"relation", "labels": [present bindings], "producers": [...],
"complete": false}` plus a `gaps` entry when a producer is absent (`PRODUCER_UNAVAILABLE`, `detail`: for instance the
language has no tag query, or no graph import exists). `complete` is never true for `definition`, `reference`,
`call`, `implementation`, `import` or `commit`: an empty target list is never proof that nothing uses or changed
the location. `next` pages by relation-point key; it does not mean more exist.

<a id="view-and-path-lookup"></a>
### Resolution cost

The first small scoped task may use the existing bounded inventory traversal, with its real cost recorded.
Current [source_inventory](../search-control-redb/src/publication.rs) returns a whole Vec and is not a scalable
paged lookup. Extend the same CONTROL publication with an ordered saved-path index when path workloads require
it; wrapping the Vec in response pages is not that implementation. Preserve ambiguity and native path semantics.
Do not require that index, a new project registry or a Qdrant schema change before proving the connected route.

<a id="reverse-link-resolution"></a>
### Reverse-link resolution (W12a)

W6 ships forward links only. Reverse links (`link`/`citation` with `direction: "in"`, incoming counts, `map`) are
W12a. Their rows are Qdrant `relation` points (Qdrant is the relation index), valid over `[valid_from, valid_to)`
like body points. The [bridge payload table](../search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md) owns these
names and types; the query side uses:

| Payload key | Meaning |
|---|---|
| `kind` | `relation` |
| `relation_kind` | `link` \| `citation` \| `definition` \| `reference` \| `call` \| `implementation` \| `import` \| `commit` |
| `source_key` | origin source (namespace+id), as for other points |
| `target_key` | links: `<collection_id>/<normalized relative path>` in that collection's native path semantics, resolved or not; code: `name:<target name>` ([lookup](#code-relation-lookup)) |
| `target_source_key` | set only while the target membership exists in the view |
| `fragment`, `binding`, `strategy`, `confidence` | as carried on the link/relation record |
| `path_key`, `blob_id` | history points |
| `cited_ref`, `cited_start`, `cited_end`, `ordinal` | citation points ([notes](#version-bound-notes)) |
| `relation_producer` | producer identity, shown verbatim as Follow's `producer` |

Key an incoming lookup by `(view, CollectionId, normalized target path)` with the collection's own path semantics
(`target_key` filter); the origin's SourceId alone cannot choose among membership-relative bases. Validate the
fragment only after resolving the target path. Unresolved local destinations stay in the same index and resolve
when a target membership appears. Incoming counts are exact Qdrant counts over `target_key` with the pinned
validity filter, resolved and unresolved reported separately; "most referenced" is a Qdrant facet over
`target_key` (use the exact variant when a count is shown as exact). When a target moves or disappears, its edges
return to the unresolved bucket; when an origin membership moves, recompute its relative destinations; a target
structure change refreshes affected fragment bindings, including unchanged origins. Rows are replaced through the
normal source-local publication, so old pinned views keep their own results. Never follow a moved target by
SourceId alone and never rescan every source. The bridge recipe owns the physical schema; any change to this key
set changes both recipes together.

<a id="orientation-map"></a>
### Orientation map (W12a; W12b enriches)

**Request.** Inspect with `origin.kind = "scope"` and `include` containing `"map"`: CLI
`eliot-search inspect --scope [scope flags] --include map [--page-size N] [--after C]`, MCP
`eliot_inspect {"origin": {"kind": "scope", "scope": {...}}, "include": ["map"], "page_size"?, "after"?}`, wire
`ClientFrame::Inspect` with the same fields. `map` with a `path` or `ref` origin is `INSPECT_MAP_NEEDS_SCOPE`
(failure, exit 2). It works without any guide: absent parts are empty lists, never invented.

**Response** (`result.map`; every `read` is an ordinary verified Read target in the pinned view):

```json
"map": {
  "entry_guides": [{"collection": "eliot", "path": "README.md", "basis": "filename",
                    "first_paragraph": {"text": "…", "read": {"read_ref": "r1:1:4096:…", "start": 120, "end": 610}}}],
  "responsibility_cues": [{"collection": "eliot", "directory": "crates/search-prep",
                           "cues": [{"path": "crates/search-prep/README.md", "basis": "filename",
                                     "first_paragraph": {"text": "…", "read": {"…": "…"}}},
                                    {"path": "crates/search-prep/AGENTS.md", "basis": "filename",
                                     "first_paragraph": {"text": "…", "read": {"…": "…"}}}]}],
  "most_referenced": {"files": [{"collection": "eliot", "path": "docs/architecture/README.md", "resolved": true,
                                 "incoming": 41, "by_kind": {"link": 40, "citation": 1}}],
                      "names": [{"name": "open_plain", "incoming": 7, "by_kind": {"call": 7},
                                 "labels": ["name_resolved", "graph_resolved"]}]},
  "recent_changes": [{"collection": "eliot", "commit": "3afe4155…", "author_date": "2026-11-21T09:30:00+01:00",
                      "subject": "fix(exact): …", "read": {"…": "…"}}],
  "coverage": {"producers": ["markdown@1", "tree-sitter-tags@tree-sitter-rust 0.24.2"],
               "missing": [{"part": "most_referenced.names", "reason": "PRODUCER_UNAVAILABLE", "detail": "…"}]},
  "next": {"after": "c1:…"}
}
```

**Selection rules** (deterministic; each list is paged by `page_size`, default 10, one shared `after` cursor):

| Part | Rule |
|---|---|
| `entry_guides` | Per collection in the scope (collection name order), its first [guide candidate](#guide-candidates) in candidate order; none when the collection has no candidate (then a `GUIDE_NONE` gap) |
| `responsibility_cues` | Per directory of the scope (collection-relative path order), excluding each collection root: every guide candidate located directly in that directory, in candidate order. Several cues for one directory are all listed, none marked authoritative: this is how conflicting guidance stays visible. A directory without a candidate is omitted; nothing is generated or summarized |
| `most_referenced.files` | Exact Qdrant facet over `target_key` of `relation` points with `relation_kind` in `link`, `citation`, `import`, under the pinned validity filter, over points whose origin is in the scope (the scope selector applies to origins, as in every lane): what the scope references most. Order `incoming` descending, then `target_key`; `resolved` is false when no target membership exists; `by_kind` splits the count |
| `most_referenced.names` | W12b, once W9/W10 relations exist: the same facet over `relation_kind` in `call`, `implementation`, `reference`, `definition`; `labels` lists the bindings present among those points |
| `recent_changes` | W12b, once W11 exists: per collection, its history sources in the scope by `author-date` instant descending (offsets compared as instants), then commit id |
| `coverage` | `producers`: the `relation_producer` values present in the scope; `missing`: one entry per part whose producer is not in the scope (`PRODUCER_UNAVAILABLE`) |

<a id="from-a-fragment-to-its-reading-context"></a>
### Inspect over a Search or Exact hit

Use the same private container lookup for Search and DecodedUtf8 Exact hits with available structure (origin
`ref` with the hit's range). For a supported Prepared ref, missing structure or no recorded container leaves the
original range directly readable with a `STRUCTURE_UNAVAILABLE` gap. Raw-only results do not acquire an invented
Prepared ref. This lookup is planned with the structural producer and does not block the direct reader.

<a id="version-bound-notes"></a>
## Version-bound notes

W12a notes are ordinary Markdown sources in any registered collection (a notes collection is a convention, not a mode). Citations are machine-readable in
an optional fenced block:

````text
```eliot-citations
{"eliot_citations": 1}
{"path": "docs/ARCH.md", "read_ref": "r1:1:2048:9f3c…", "start": 120, "end": 480, "note": "why windows expire"}
```
````

| Element | Rule |
|---|---|
| Fence | CommonMark fenced block whose info string is exactly `eliot-citations` (the closing fence matches the opening length) |
| Version token | First non-blank line is `{"eliot_citations": 1}`. Another value leaves the block unparsed and Inspect reports a `CITATIONS_VERSION_UNSUPPORTED` gap |
| Record | One JSON object per line with exactly `path` (string, display only), `read_ref` (`r1:` ref), `start`, `end` (u64 half-open bytes in that Prepared text, the Read target's byte form), optional `note` (string). Unknown keys or bad refs/ranges skip that record and add a `CITATION_RECORD_INVALID` gap with its line; one bad line never hides the others. Blank lines are ignored |
| Binding | `read_ref` is the binding; `path` never replaces it and never retargets an old citation to the latest head. A mutable Markdown link without the block remains navigation, not a cited revision |

The Markdown producer records the fenced block's byte range as a `citation_block` structure record
([producer](../search-prep/README.md#first-structural-producer)); the unitizer leaves those bytes out of every unit,
name unit and vector input, so opaque digests never enter retrieval. The bytes stay in the Prepared representation,
so Read, line ranges and DecodedUtf8 Exact still address them. Reuse the Read-ref parser and range validation
([first public contract](#first-public-contract)).

Timing, one phase each: preparation of the note writes each valid record as a Prepared RELATION kind 6 record
([codec](../search-prep/README.md#prepared-codec-2)); the Index publication that publishes that Prepared artifact
projects each record into a rebuildable Qdrant `relation` point (`relation_kind: "citation"`,
`source_key` = the note, `target_source_key` read from the cited artifact's header (source namespace id and source
id, bytes 10–42), `cited_ref`, `cited_start`, `cited_end`, `ordinal`; names owned by the
[bridge payload table](../search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#physical-profile-identity)) with
the note's validity. These rows are derived from the block, not a sidecar
binding, new service or wire protocol. Status is computed at Inspect/Follow time against the pinned view, not stored,
so editing a target needs no note reindex:

| `status` | Condition |
|---|---|
| `unchanged` | the target source's current Prepared ref equals the cited one |
| `changed` | the source exists with a different Prepared ref |
| `deleted` | the source has no current membership in the view |
| `unavailable` | the source exists but is a gap/unsupported, or the cited artifact cannot be read |
| `unchecked` | the record could not be resolved to a source at indexing, or the request did not ask for citations |

Inspect on a note returns `citations: [{index, path, read_ref, start, end, note?, status}]`; Follow
`record: {kind: "citation", index}` returns the cited Read target and status. The saved inputs can be checked for
staleness but do not prove that a note found every dependency or that its claims are supported.

Treat a citation from a note to any revision of that same `(SourceNamespaceId, SourceId)` as self-history. Keep
the original ref for history and staleness display, but exclude it from evidence or support counts for that note's
claims across all revisions. A different namespace is a different source even when path and bytes match. A note
alone does not promise perpetual retention of what it cites.

## Lifetime and windows

[Window](search-continuation/FUNCTIONS.md) owns paging, emitted-item expansion, expiry and prepared output state.
[Protocol](../search-provider-protocol/FUNCTIONS.md) owns terminal/cancellation races; [CLI](../../bins/eliot-search/FUNCTIONS.md)
owns safe presentation. Owned guards may span I/O; mutable shared borrows and writer/view/window locks may not.
Deadlines/counters pass to lower I/O without resets. Search alone needs scoring; Exact and bootstrap do not.
Inspect and Follow are stateless one-shot operations; only Search owns a session window.

## Cutover and verification

Move direct query/reader/protocol consumers together. Remove old recipes, grants, tickets, permits, local BM25,
public planner/executor/handle frameworks and raw-score normalization when displaced. Keep useful range/identity/
selection checks. [Minimal commands](../../docs/implementation/WORKING_GUIDE.md#minimal-production-checks) apply after
code; [later cases](../../docs/implementation/TEST_CUTOVER.md) follow the connected product. No new run is claimed.
