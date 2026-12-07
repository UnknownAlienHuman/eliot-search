# Immutable plain-object store

## Current API

Delivered in `crates/search-source/search-revision-store/src/lib.rs` (object format 1):

| Symbol | Behavior |
|---|---|
| store_object (lib.rs:130) | Borrows a complete body under an explicit maximum, computes flat BLAKE3/length, publishes without clobbering, then invokes read_object. |
| read_object (lib.rs:163) | Reads an entire addressed body under its explicit allowance and checks flat BLAKE3/length. |
| read_object_in (lib.rs:184) | Shared read-only verification from an already validated plain object directory, including an archive copy; retains regular/no-reparse/size/digest/budget failures without constructing/adopting a runnable root. |
| object_name (lib.rs:89) | `v{format}-{kind}-{hex64}`; refuses `format_version != 1` today. |
| ObjectRef | `{format_version u16, kind Source=1\|Prepared=2, digest [u8;32], byte_length u64}`. It carries no key, cipher, receipt, residency or security profile. |

**Planned in W3b (not implemented):** the [W3b API](#w3b-api) below (`store_object_stream`, `read_object_range`,
`read_object_stream`, v2 `object_name`, v2 collection candidates) and v2 traversal for mark/export/import. Their
contract is the format below; until they land only format 1 exists.

Format 1 names are `v1-source-DIGEST` or `v1-prepared-DIGEST`; v1 stays readable forever. A locator is never
reopened as a substitute. Conflicting existing bytes fail. A failed source/preparation CAS can leave unreachable
immutable objects; it cannot overwrite the current head.

## Actual caller

The daemon retains the root guard. Retain-file passes its acquired buffer as a slice; prepare-source consumes a
verified retained source Vec and passes its complete encoded artifact to this same writer. Object readback and
saved-artifact decoding precede the short control transaction. No writer transaction spans object I/O.

Archive export uses read_object_in to verify copied objects independently of source bytes and ordinary root-open
semantics. Header/closure validation belongs to the archive/CONTROL consumer; this reader creates no import API.

## Format 1 bounds and errors

The format 1 caller caps Source objects at 8 MiB (`MAX_SOURCE_OBJECT_BYTES`, source-registry lib.rs:12) and
supplies a 64 MiB Prepared allowance. These are migration ceilings, not the W3 format; the complete list W3b
removes is [below](#w3b-ceilings-to-remove). Missing objects, wrong length, corruption, conflicting publication,
deadline, cancellation and I/O failure are distinct content-free outcomes. A zero-byte source has its actual
format 1 BLAKE3 hash and zero length; an empty Prepared artifact still contains its real binding/header.

## Object format 2 (W3b): segmented retained objects

"Object format 2" means exactly this storage layout (`ObjectRef.format_version = 2`). It is independent of
"Prepared codec 2", which is the record layout *inside* a Prepared artifact and can be stored in object format 1
or 2. The ObjectRef byte_length is the exact logical length; no size or count ceiling applies to a format 2
object. Segment and node sizes are working-set parameters recorded in each object's root, never maximum sizes.

**Parameters** (recorded in the root node, so a future default change never reinterprets an old object):

| Parameter | Default | Recorded as | Accepted by readers |
|---|---|---|---|
| segment size | 4 MiB | `segment_log2 = 22` | 12..=32 |
| branching factor (children per node) | 256 | `fanout_log2 = 8` | 1..=15 |

**Hashes.** Both are BLAKE3 in `derive_key` mode, so a segment can never be confused with a node or with a
format 1 flat hash: `segment_digest = blake3_derive_key("eliot-search/object-v2/segment", segment_bytes)` and
`node_digest = blake3_derive_key("eliot-search/object-v2/node", node_bytes)`. `ObjectRef.digest` for format 2 is
the root node's `node_digest`.

**Node encoding** (little-endian, no padding; a node is a regular file whose bytes are exactly this):

| Offset | Size | Field |
|---|---|---|
| 0 | 8 | magic `ELOBJN2\0` |
| 8 | 1 | schema = 1 |
| 9 | 1 | level: 0 = children are segments; k > 0 = children are level k-1 nodes |
| 10 | 1 | role: 0 interior, 1 root |
| 11 | 1 | kind: 0 for interior; 1 Source or 2 Prepared for the root (the ObjectKind tag) |
| 12 | 1 | segment_log2 (root; 0 in interior nodes) |
| 13 | 1 | fanout_log2 (root; 0 in interior nodes) |
| 14 | 2 | child_count n (u16, at most 2^fanout_log2) |
| 16 | 8 | span: logical bytes covered by this node |
| 24 | 40 x n | children: 32-byte child digest, then u64 child span |

A node is at most 24 + 40 x 256 = 10,264 bytes at the default. Shape rule (deterministic for equal bytes and
parameters): every segment except the last has exactly `2^segment_log2` bytes; at level k every child except the
last covers exactly `2^segment_log2 x (2^fanout_log2)^k` bytes; the root is the smallest level whose child count
fits `2^fanout_log2`. A zero-byte object is a root with level 0, n = 0, span 0; it is valid only for kind
Source (an empty file). A Prepared root with span 0 is `IntegrityFailure`, because every Prepared artifact holds at
least its binding/header, exactly as format 1 refuses a zero-length Prepared object today (collect.rs:26,
current_preparation.rs:339, object_marks.rs:171). The root `span` must equal
`ObjectRef.byte_length`; the root's kind byte binds the object kind, so the same bytes stored as Source and as
Prepared share segments but have different digests. Each node is one bounded page (at most
`24 + 40 x 2^fanout_log2` bytes); there is no separate manifest, and a reader holds one node per tree level.

**Files** (all under the root's `objects/`, written no-clobber, content-addressed):

| Name | Content | Digest in the name |
|---|---|---|
| `v2-seg-<hex64>` | raw segment bytes | segment_digest |
| `v2-node-<hex64>` | interior node bytes | node_digest |
| `v2-source-<hex64>`, `v2-prepared-<hex64>` | the root node bytes (the existing `v{format}-{kind}-{hex}` formula with format 2) | node_digest = `ObjectRef.digest` |

`parse_name` (collect.rs:29, today only `v1-source-`/`v1-prepared-`) returns
`enum ObjectName { V1 { kind, digest }, V2Root { kind, digest }, V2Node { digest }, V2Segment { digest } }`;
`object_name` (lib.rs:89) accepts format 2. Unknown or malformed names stay preserved, never deleted.

<a id="w3b-api"></a>
**W3b API** (all in lib.rs beside the format 1 functions; `dir` is an object directory as for `read_object_in`, so
archive copies use the same readers; every function checks deadline/cancellation between segments):

| Function | Contract |
|---|---|
| `store_object_stream(root: &PlainRootGuard, kind: ObjectKind, input: &mut impl std::io::Read, deadline, cancel) -> Result<ObjectRef, ObjectStoreError>` | Writes format 2 with the default parameters, reading until `read` returns 0. Prepared artifacts, which preparation still encodes whole, pass `&mut artifact.as_slice()` |
| `store_object_stream_with(root, kind, params: ObjectParams, input, deadline, cancel)` | Same with explicit `ObjectParams { segment_log2: u8, fanout_log2: u8 }` inside the accepted ranges; used only by tests that need small segments |
| `read_object_range(dir: &Path, reference: ObjectRef, start: u64, end: u64, out: &mut Vec<u8>, deadline, cancel) -> Result<(), ObjectStoreError>` | Appends exactly `[start, end)` after verification. Format 1 reads and verifies the whole flat object, then slices it |
| `read_object_stream(dir: &Path, reference: ObjectRef, sink: &mut impl std::io::Write, deadline, cancel) -> Result<u64, ObjectStoreError>` | Writes all bytes in order after verifying each segment; returns the byte count (= `byte_length`) |
| `object_name(reference: ObjectRef) -> Result<String, ObjectStoreError>` | Drops the `maximum_bytes` argument; formats 1 and 2 |
| `collection_candidate(root, name, deadline, cancel) -> Result<Option<CollectionCandidate>, ObjectStoreError>` | `enum CollectionCandidate { Root(ObjectRef), Node(Blake3Digest32), Segment(Blake3Digest32) }`. A v2 root's `byte_length` is its node's `span`, read from that node (the file length is the node size); nodes/segments are candidates only through the closure marks below |
| `remove_unreferenced_object(root, candidate: &CollectionCandidate, deadline, cancel)` | Takes the candidate instead of an ObjectRef; the existing same-handle recheck applies to every file kind |

The format 1 functions `store_object`/`read_object`/`read_object_in` stay for format 1 readers and lose their
`maximum_bytes` argument; new writes use `store_object_stream`. `read_object_range` and `read_object_stream`
replace every whole-object read listed under [ceilings](#w3b-ceilings-to-remove).

**Errors** (`ObjectStoreError` in lib.rs; enum variant, then its `code()`):

| Variant | Code | When |
|---|---|---|
| `InvalidReference` (existing) | `OBJECT_REFERENCE_INVALID` | format_version not 1 or 2, unknown kind, or parameters outside the accepted ranges in a root |
| `Missing` (existing) | `OBJECT_MISSING` | the root (or format 1) file is absent |
| `ChildMissing` (new) | `OBJECT_CHILD_MISSING` | a present root or node names a `v2-node-`/`v2-seg-` file that is absent |
| `IntegrityFailure` (existing) | `OBJECT_INTEGRITY_FAILURE` | a present file fails its digest, magic, schema, level (child level must be parent level - 1), role/kind, child count, span or shape rule, or a Prepared root has span 0 |
| `RangeInvalid` (new) | `OBJECT_RANGE_INVALID` | `start > end` or `end > byte_length` in `read_object_range` |
| other existing variants | unchanged | `NotRegularFile`, `AllocationFailed`, `ImmutableConflict`, `PublishFailed`, `Io`, `Deadline`, `Cancelled` |

All of these are returned before any byte of the affected range reaches the caller. Wire/CLI surfaces carry the
code string unchanged.

**store_object_stream** reads the input in `2^segment_log2`-byte segments into one buffer, hashes the segment and
publishes it with the existing `PlainRootGuard::publish_object_noclobber(final = "v2-seg-<hex>", stage =
".v2-seg-<hex>.stage", bytes, maximum = 2^segment_log2, ...)` (plain_root.rs:141). An existing file with the same
bytes is accepted as it is today (plain_root.rs:1117-1123): equal segments are shared across objects. It appends
`(digest, length)` to the level-0 pending list and publishes a full list as `v2-node-<hex>` the same way, carrying
it into the next level. Memory is one segment plus at most `height x fanout` entries; it never holds the body, a
segment list or the whole tree. At end of input the partial lists are flushed upward and the root node is
published last under its kind name; it then reads the root back and verifies every node and segment
(`read_object_stream` into a sink that discards bytes) before returning the ObjectRef. No Source/Prepared CONTROL
head is published before the returned reference and saved artifact binding validate. A crash before the root
exists leaves only unreachable `v2-seg-`/`v2-node-` files; stopped-root GC proves them unreferenced and sweeps them.

**read_object_range(ref, start, end)** reads and verifies the root (digest, kind, span = byte_length), then
descends by integer division (`child = (offset - node_start) / child_span`), verifying each node's digest and
its children's spans, then verifies each touched segment completely before returning bytes. It verifies nothing
it does not touch. **read_object_stream** walks all children in order, verifies every node and segment and the
spans, and streams bytes with one segment buffer; paths that consume a whole artifact (preparation, archive,
complete publication) use it.

**Closure.** The children of a format 2 root are its nodes and segments. Stopped-root mark, archive export,
import validation and corruption checks traverse root -> nodes -> segments with bounded page reads and the
existing disk-backed `ObjectMarks` scratch (object_marks.rs); marking only roots or loading an object into one Vec
would let GC remove reachable segments. The scratch `object_marks` key stays 35 bytes (`identity`, object_marks.rs:164-180):
`format_version u16 LE ‖ tag u8 ‖ digest 32`. Tags 1 (Source) and 2 (Prepared) are the ObjectKind tags for format 1
objects and format 2 roots; with format_version 2, tag 3 is an interior node and tag 4 a segment. The value is
`byte_length` for roots and the file length for nodes/segments. Marking a format 2 root inserts it, then walks its
nodes and segments, skipping the subtree of a node already marked (shared subtrees are walked once). A missing or
malformed child aborts collection/export/import before deletion or completion. Unknown state keeps bytes.

**Archive.** W3b PR 2 replaces `archive.header` (`Header`, archive_export.rs:30-42) with this type. It has no
W3c field: W3c later adds one field, below.

```rust
#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Header {
    format: String,                        // "eliot-search-archive"
    version: u16,                          // 1 or 2
    control_format: u16,                   // 1
    #[serde(default, skip_serializing_if = "Option::is_none")]
    object_format: Option<u16>,            // version 1 only: Some(1)
    #[serde(default, skip_serializing_if = "Option::is_none")]
    object_formats: Option<Vec<u16>>,      // version 2 only: nonempty, strictly ascending, each 1 or 2
    baseline: String,                      // "served"
    served_generation: Generation,
    control_bytes: u64,
    control_digest: [u8; 32],
    closure_objects: u64,
}
```

W3b rule, replacing the checks at archive_export.rs:146-153 (`version != 1`, `object_format != 1` at :148, :150):
- Parse: version 1 requires `object_format == Some(1)` and `object_formats == None`. Version 2 requires
  `object_format == None` and a valid `object_formats`. Anything else is `ARCHIVE_FORMAT_UNSUPPORTED`.
- Export: version 1 with `object_format: 1` when the closure holds only format 1 objects (so an older build can
  still import it), version 2 with the formats present otherwise.
- Import: accepts both versions. It reads the served inventory from the `generation_sources` rows of
  `served_generation`, exactly as today.

W3c adds `#[serde(default, skip_serializing_if = "is_zero")] served_seq: u64` (the served view's
PublicationSeq; `is_zero` is `|v: &u64| *v == 0`):
- Parse: version 1 requires it absent (0).
- Export: writes version 2 whenever `served_seq > 0`, even with only format 1 objects.
- Import: reads the served inventory as the rows eligible at `served_seq`
  ([CONTROL layouts](../../search-control-redb/FUNCTIONS.md#w3c-table-layouts-and-delta-lifecycle)).

If W3c lands before W3b PR 2, W3c introduces this version 2 header itself (with `object_formats: [1]`) so it can
carry `served_seq`.
`objects/` receives the same basenames copied verbatim (`v1-*`, `v2-*`); `closure_objects` counts every copied
file including nodes and segments (it equals `ObjectMarks::len`). Import keeps `copy_objects` (archive_import.rs:93)
per referenced ObjectRef: a format 1 object is read with `read_object_in` and re-stored as today; a format 2 object
is copied verbatim in post-order (for each node: its children first, then the node; the root last), verifying each
file's digest in memory before `publish_object_noclobber`. An interrupted copy therefore leaves unreachable
children, never a dangling root, and the copied object keeps its original parameters and digest.

**Wire and references.** `ObjectRefDto.version` (provider-protocol dto.rs:367-371) accepts 1 or 2 and drops the
per-kind byte maximum; the Read reference `r1:<object-format>:<byte-length>:<blake3>` carries 2 for a format 2
Prepared artifact. W1's `parse_read_ref` delegates the object-format check to `ObjectRefDto::validate`, so this
validator change is the only edit format 2 needs on the Read path, whichever of W1 and W3b lands first.

<a id="w3b-ceilings-to-remove"></a>
## W3b ceilings to remove (verified file:line)

D1: these are defects, not policy. Format 2 plus streaming removes each; "format_version" pins reject 2 today.

| Area | Where |
|---|---|
| Constants | source-registry lib.rs:9 `SOURCE_OBJECT_FORMAT_VERSION = 1`, :12 `MAX_SOURCE_OBJECT_BYTES = 8 MiB`; safe-reader lib.rs:15 `MAX_SOURCE_FILE_BYTES`; revision-store collect.rs:16-21 `MAX_PREPARED_OBJECT_BYTES = 64 MiB` and `maximum_bytes` |
| Store | revision-store lib.rs:89-96 (`object_name`: format 1 only, byte bounds), lib.rs:130-200 (`store_object`/`read_object`/`read_object_in` take a maximum) |
| CONTROL | listed in the [CONTROL recipe](../../search-control-redb/FUNCTIONS.md#catalogue-capacity-and-bounded-reconciliation): current_source.rs:42-43, 39, 877, 942-944; current_preparation.rs:337-338; publication.rs:45-49; publication/codec.rs:66-74, 118-124, 244, 266; object_marks.rs:165-169, 245 |
| Preparation | unitizer prepared.rs:227 and prepared/decode.rs:169 (`byte_length > MAX_SOURCE_OBJECT_BYTES`); PreparationLimits `max_input_bytes 8 MiB`, `max_output_bytes 8 MiB`, `max_lines 1,000,000`, `max_units 1,000,000`, `max_encoded_bytes 64 MiB` at decoded_exact.rs:29-33, prepared_source.rs:28-32, published_corpus.rs:39-43, retained_objects.rs:81-85, verified_query.rs:95-99 |
| Daemon reads | decoded_exact.rs:72, 85; prepared_source.rs:90; published_corpus.rs:194, 326; retained_objects.rs:57, 97; verified_query.rs:256, 272; raw_exact.rs:37; framed_search/window/expand.rs:180 |
| Archive | archive_export.rs:148-150 (`version != 1`, `object_format != 1`), :317-318; archive_import.rs:126-128 |
| CLI | eliot-search app.rs:25 `MAX_SOURCE_RESULT_BYTES`, checked at app.rs:1142: it rejects a retain-file result whose `object_bytes` field exceeds 8 MiB; the parser accepts any canonical u64 instead. The result stays one small JSON line, so no CLI paging is involved. prepared_response.rs:174, 196 |
| Wire | provider-protocol dto.rs:367-371 (8/64 MiB per kind) and `version != 1` at :371 |
| Root | plain_root.rs:26-27 `MAX_ROOT_ENTRIES`, `MAX_CONTROL_ENTRIES` (layout enumeration; replaced by a streamed allowlist) |

The decode limits above are working-set bounds only while parsing a whole artifact in memory; where a consumer
cannot stream, its actual memory use stays explicit (a full-file parser's memory is not hidden by segmented
storage), but a limit never rejects an object by size.

**Constants that stay** (each bounds one page, one unit or one fixed-shape message, never a total):

| Constant | Why it stays, and who changes it |
|---|---|
| publication/codec.rs:11-12 `MAX_PAGE_BYTES` 1 MiB, `MAX_PAGE_POINTS` 128 | Size of one durable upload page; a generation has any number of pages (keyed by page index). Page default, as the bridge recipe lists |
| publication/codec.rs:13 `MAX_TEXT_BYTES` 64 KiB | One unit's text; equals the unit-size setting maximum (`max_unit_bytes <= MAX_PREPARATION_UNIT_BYTES`, source-registry lib.rs:15, 55), and the unitizer splits text into units of that size, so no source is refused |
| source-registry lib.rs:15 `MAX_PREPARATION_UNIT_BYTES` 64 KiB | The unit-size setting's upper value (a split size, not a content limit) |
| source-registry lib.rs:18 `MAX_PREPARATION_RESPONSE_BYTES` | Buffer for one `prepare-source` response holding one unit; derived from the unit size |
| source-registry lib.rs:21 `MAX_PUBLICATION_RESPONSE_BYTES` | Buffer for one page of 64 hits; W3d recomputes it from the caller page size when it replaces `MAX_ITEMS` |
| search-contracts bounds.rs:2 `MAX_FRAME_BYTES` 8 MiB | Transport page size ([W3d table](../../../docs/implementation/README.md#w3d)) |
| provider-protocol lib.rs:39 `MAX_UNIT_TEXT_BYTES`, :56 `MAX_EXPANSION_BYTES` | Removed by W3d (Read of any range paged by the frame), not W3b |
| eliot-search app.rs:23 `MAX_CAPTURE_BYTES` 64 KiB | Capture of a child's stderr and of fixed-shape root-command responses (status, index, retain); no corpus data passes through it. It is a different constant from publication.rs:46 `MAX_CAPTURE_BYTES` 16 MiB, which W3b deletes |
| plain_control.rs:26 `EMPTY_PROBE_BYTES` | Initialization-file probe only ([CONTROL recipe](../../search-control-redb/FUNCTIONS.md#catalogue-capacity-and-bounded-reconciliation)) |
