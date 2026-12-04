# Immutable plain-object store

## Current API

| Symbol | Behavior |
|---|---|
| store_object | Legacy v1 API: borrows a complete body under an explicit maximum, computes flat BLAKE3/length, publishes without clobbering, then invokes read_object. |
| store_object_stream | W3 v2 API: consumes a bounded stream, emits immutable segments and manifest nodes, then verifies the committed root before returning ObjectRef. |
| read_object | Legacy v1 API: reads an entire addressed body under its explicit allowance and checks flat BLAKE3/length. |
| read_object_stream / read_object_range | W3 v2 APIs: stream and verify the complete object, or verify only the manifest path and segments touched by a logical byte range. |
| read_object_in | Shared read-only verification from an already validated plain object directory, including an archive copy; retains regular/no-reparse/size/digest/budget failures without constructing/adopting a runnable root. |
| ObjectRef | Carries format version, Source or Prepared kind, digest and byte length. It carries no key, cipher, receipt, residency or security profile. |

Object names are versioned and content-addressed under PlainRootGuard.object_dir. V1 names are `v1-source-DIGEST`
or `v1-prepared-DIGEST`; v1 remains readable. A locator is never reopened as a substitute. Conflicting existing
bytes fail. A failed source/preparation CAS can leave unreachable immutable objects; it cannot overwrite the
current head.

## Actual caller

The daemon retains the root guard. Retain-file passes its acquired buffer as a slice; prepare-source consumes a verified retained source Vec and passes its complete encoded artifact to this same writer. Object readback and saved-artifact decoding precede the short control transaction. No writer transaction spans object I/O.

Archive export uses read_object_in to verify copied objects independently of source bytes and ordinary root-open
semantics. Header/closure validation belongs to the archive/CONTROL consumer; this reader creates no import API.

## Legacy v1 bounds and errors

The current v1 caller caps Source objects at 8 MiB and supplies a 64 MiB Prepared allowance. These are migration
ceilings, not the W3 object format. Missing objects, wrong length, corruption, conflicting publication,
deadline, cancellation and I/O failure are distinct content-free outcomes. A zero-byte source has its actual
v1 BLAKE3 hash and zero length; an empty Prepared artifact still contains its real binding/header.

## Bounded reads versus bounded output

V1 `read_object` allocates and hashes the complete body. W3 production consumers use v2 range/stream APIs and
bounded segment buffers; they never turn a small range into an implicit whole-object read. Batch readers account
for overlapping ranges and reuse only the currently verified segment buffer under the existing root guard.

## W3 v2 segmented object format

V2 removes the logical Source/Prepared object-size ceilings. The fixed segment and manifest-page sizes are
format constants and working-set bounds, not maximum object or corpus sizes. `ObjectRef.byte_length` remains the
exact logical byte length; the v2 digest names the root manifest commitment. The version selects the digest
meaning, so v1 flat-body BLAKE3 references remain unambiguous and readable.

The root is a deterministic BLAKE3 Merkle index. Internal manifest pages contain ordered child hashes and
logical offset/length spans; leaves bind one segment object's BLAKE3 digest, its logical offset and length. Each
manifest node is itself content-addressed by its canonical bytes. The root commits to the full ordered tree and
logical length. Do not use a flat list whose root requires reading every descriptor for each range request.
Fixed branching and chunking make the tree shape deterministic for the same bytes/version.

`store_object_stream` consumes an already-acquired stable stream, hashes bytes incrementally, writes each
segment and manifest node to a unique temporary file, syncs and publishes each immutable child with no-clobber,
then reads back and verifies every child/root before returning the root ObjectRef. Publish no Source/Prepared
CONTROL head until the returned root reference and saved artifact binding validate. A crash before root install
can leave unreachable child objects; stopped-root GC later proves they are unreferenced and sweeps them.
The writer never accumulates the full body, segment descriptor list, or whole manifest in memory.

`read_object_range` verifies the canonical root digest, each manifest page on the path, and each complete touched
segment before yielding requested bytes. It does not claim to verify untouched data segments. `read_object_stream`
walks child pages in order, verifies every page and segment, recomputes the root commitment and logical length,
and streams bytes to the consumer with one or a bounded number of segment buffers. Full-object verification is
still required for preparation, archive, and complete publication paths that consume the whole artifact.

V2 segment objects and manifest nodes are children of the root ObjectRef. Stopped-root mark, archive export,
import validation, and corruption checks traverse the complete object graph using bounded page reads and a
disk-backed visited/mark set. Marking only root ObjectRefs or verifying each v2 object into one Vec would allow
GC to remove reachable segments or reintroduce file-size memory use. Any missing, malformed, cyclic, or digest-
conflicting child aborts collection/export/import before deletion or completion publication. Unknown graph state
keeps bytes.
