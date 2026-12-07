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

**Planned in W3b (not implemented):** `store_object_stream`, `read_object_stream`, `read_object_range`, v2
`object_name`, v2 traversal for mark/export/import. Their contract is the format below; until they land only
format 1 exists.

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
fits `2^fanout_log2`. A zero-byte object is a root with level 0, n = 0, span 0. The root `span` must equal
`ObjectRef.byte_length`; the root's kind byte binds the object kind, so the same bytes stored as Source and as
Prepared share segments but have different digests.

**Files** (all under the root's `objects/`, written no-clobber, content-addressed):

| Name | Content | Digest in the name |
|---|---|---|
| `v2-seg-<hex64>` | raw segment bytes | segment_digest |
| `v2-node-<hex64>` | interior node bytes | node_digest |
| `v2-source-<hex64>`, `v2-prepared-<hex64>` | the root node bytes (the existing `v{format}-{kind}-{hex}` formula with format 2) | node_digest = `ObjectRef.digest` |

`parse_name` (collect.rs:29, today only `v1-source-`/`v1-prepared-`) returns an enum with the four cases
(`V1 {kind, digest}`, `V2Root {kind, digest}`, `V2Node`, `V2Segment`); `object_name` (lib.rs:89) accepts format 2.
Unknown or malformed names stay preserved, never deleted.

**store_object_stream** consumes an already-acquired stable stream in `segment_size` reads: hash and write each
segment to a unique temporary file in `objects/`, sync, publish as `v2-seg-<hash>` no-clobber (an existing file
must verify to the same digest), append `(digest, length)` to the level-0 pending list, and flush a full list as
`v2-node-<hash>` into the next level. Memory is one segment plus at most `height x fanout` entries; it never holds
the body, a segment list or a whole manifest. At end of stream the partial lists are flushed upward and the root
node is published last under its kind name; then read it back and verify every child and the root before
returning the ObjectRef. No Source/Prepared CONTROL head is published before the returned reference and saved
artifact binding validate. A crash before the root exists leaves only unreachable `v2-seg-`/`v2-node-` files;
stopped-root GC proves them unreferenced and sweeps them.

**read_object_range(ref, start, end)** reads and verifies the root (digest, kind, span = byte_length), then
descends by integer division (`child = (offset - node_start) / child_span`), verifying each node's digest and
its children's spans, then verifies each touched segment completely before returning bytes. It verifies nothing
it does not touch. **read_object_stream** walks all children in order, verifies every node and segment and the
spans, and streams bytes with one segment buffer; paths that consume a whole artifact (preparation, archive,
complete publication) use it. Any missing, malformed, wrong-span, cyclic or digest-conflicting child is
`OBJECT_INTEGRITY_FAILURE` before any bytes of that range are returned.

**Closure.** The children of a format 2 root are its nodes and segments. Stopped-root mark, archive export,
import validation and corruption checks traverse root -> nodes -> segments with bounded page reads and the
existing disk-backed `ObjectMarks` scratch (object_marks.rs); marking only roots or loading an object into one Vec
would let GC remove reachable segments. A missing or malformed child aborts collection/export/import before
deletion or completion. Unknown state keeps bytes.

**Archive.** `archive.header` (archive_export.rs:30-42, today `version: 1`, `object_format: 1`, refused otherwise at
:148-150) becomes `"version": 2` with `"object_formats": [1, 2]` (sorted formats present, replacing `object_format`);
a version 1 header stays importable. `objects/` receives the same basenames copied verbatim (`v1-*`, `v2-*`);
`closure_objects` counts every copied file including children. Import copies segments, then nodes, then roots, so an
interrupted copy leaves unreachable children, not a dangling root, and verifies each root's closure from the copy
via `read_object_in` (extended to format 2).

**Wire and references.** `ObjectRefDto.version` (provider-protocol dto.rs:367-371) accepts 1 or 2 and drops the
per-kind byte maximum; the Read reference `r1:<object-format>:<byte-length>:<blake3>` carries 2 for a format 2
Prepared artifact.

<a id="w3b-ceilings-to-remove"></a>
## W3b ceilings to remove (verified file:line)

D1: these are defects, not policy. Format 2 plus streaming removes each; "format_version" pins reject 2 today.

| Area | Where |
|---|---|
| Constants | source-registry lib.rs:9 `SOURCE_OBJECT_FORMAT_VERSION = 1`, :12 `MAX_SOURCE_OBJECT_BYTES = 8 MiB`; safe-reader lib.rs:15 `MAX_SOURCE_FILE_BYTES`; revision-store collect.rs:16-21 `MAX_PREPARED_OBJECT_BYTES = 64 MiB` and `maximum_bytes` |
| Store | revision-store lib.rs:89-96 (`object_name`: format 1 only, byte bounds), lib.rs:130-200 (`store_object`/`read_object`/`read_object_in` take a maximum) |
| CONTROL | listed in the [CONTROL recipe](../../search-control-redb/FUNCTIONS.md#catalogue-capacity-and-bounded-reconciliation): current_source.rs:42-43, 39, 877, 942-944; current_preparation.rs:338; publication.rs:45-49; publication/codec.rs:66-74, 118-124; object_marks.rs:165-167, 245 |
| Preparation | unitizer prepared.rs:227 and prepared/decode.rs:169 (`byte_length > MAX_SOURCE_OBJECT_BYTES`); PreparationLimits `max_input_bytes 8 MiB`, `max_output_bytes 8 MiB`, `max_lines 1,000,000`, `max_units 1,000,000`, `max_encoded_bytes 64 MiB` at decoded_exact.rs:29-33, prepared_source.rs:28-32, published_corpus.rs:39-43, retained_objects.rs:81-85, verified_query.rs:95-99 |
| Daemon reads | decoded_exact.rs:72, 85; prepared_source.rs:90; published_corpus.rs:194, 326; retained_objects.rs:57, 97; verified_query.rs:256, 272; raw_exact.rs:37; framed_search/window/expand.rs:180 |
| Archive | archive_export.rs:148-150 (`version != 1`, `object_format != 1`), :317-318; archive_import.rs:126-128 |
| CLI | eliot-search app.rs:25 `MAX_SOURCE_RESULT_BYTES`; prepared_response.rs:174, 196 |
| Wire | provider-protocol dto.rs:367-371 (8/64 MiB per kind) and `version != 1` at :371 |
| Root | plain_root.rs:26-27 `MAX_ROOT_ENTRIES`, `MAX_CONTROL_ENTRIES` (layout enumeration; replaced by a streamed allowlist) |

The decode limits above are working-set bounds only while parsing a whole artifact in memory; where a consumer
cannot stream, its actual memory use stays explicit (a full-file parser's memory is not hidden by segmented
storage), but a limit never rejects an object by size.
