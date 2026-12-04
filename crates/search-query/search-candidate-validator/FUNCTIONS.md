# Evidence resolution — pinned truth, real bytes, explicit domains

> **Retained policy: this package was removed. Evidence resolution is implemented by
> [verified_query.rs](../../../bins/eliot-searchd/src/verified_query.rs) with
> [PublishedView::resolve_point](../../search-control-redb/src/publication.rs). The rules below are canonical;
> the API is not.**

This file owns excerpt truth and evidence failure scope. [Windowing](../search-continuation/FUNCTIONS.md) owns
same-session page progress and item lifetime. The current implementation is
[verified_query.rs](../../../bins/eliot-searchd/src/verified_query.rs) with
[PublishedView::resolve_point](../../search-control-redb/src/publication.rs) and the
[shared object reader](../../search-source/search-revision-store/FUNCTIONS.md).
The former crate/manifest and raw result-projector callers/fixtures are removed; this path retains the rule.

Planned [guide/path navigation](../README.md#guide-outline-and-link-navigation) can list metadata locations without
body reads. Purpose, reading cues and excerpts quoted from a source use the actual-byte checks below. Current
Search retains its verified excerpt path; the direct reader reuses these checks without requiring a search.

## Current U1 consumer

Search uses bounded pin_published rather than the publication/recovery full-graph validator. Backend nominations
retain their order; each point ID resolves evidence and CapturedSource in the same read-only snapshot. Group only
returned hits by captured input/prepared binding, read both immutable objects with length/BLAKE3 verification,
decode the saved representation with captured source/registration/settings and compare source/prepared bytes.
Every returned unit ordinal, byte/line range and boundary flag must equal its saved descriptor. The emitted
short excerpt has its own exact subrange inside that unit. Latest preparation and the live source path are never
consulted.

Missing returned objects become explicit gaps; corrupt objects or contradictory bindings fail. Unreturned
source bodies are not read. The protocol preserves whole cards under its 8 MiB frame cap; this is bounded top-k,
not an exhaustive negative. Nonidentity transformed-coordinate rules below remain later obligations.

## Name evidence (W4/W5)

A `name_unit` nomination resolves to NameEvidence in the same pinned view: source identity, exact immutable
metadata snapshot/field/range and optional genuine source mapping. Verify that mapping and the selector's actual
membership, then project a logical source location. Multiple name units still count as one document. A name
embedding's winning range is in metadata coordinates; never pass it to a Prepared body reader or create a body
ObjectRef for an unavailable/empty source. A source-mapped heading/symbol may supply its real Read target, labelled
as that location. Body excerpts require an actual verified body-unit nomination. Metadata pages are paged and
pinned/reclaimed by the existing publication owner, not read from latest mutable fields.

## Semantic winning-passage evidence (W5)

A Qdrant body multivector nomination identifies a unit and returns its MaxSim score; it does not identify which saved
passage supplied the maximum. Do not turn that unit-level score into an excerpt by choosing the first 512 bytes
or the first literal-overlap span. A semantic-only hit can have no literal overlap at all.

For each nominated unit, load the content-derived cache entry for the exact prepared text digest and selected
embedding profile. It contains the full-precision passage vectors and their exact half-open UTF-8 ranges in the
Prepared representation. Reuse the encoded vector of the exact bounded query window that nominated this unit,
with the same pinned model/tokenizer/query-prefix/pooling/normalization profile; keep that query-byte range in
provenance instead of re-encoding an arbitrarily long whole request. Score each cached passage vector locally and select the maximum with a deterministic
range tie-break. Use that winning range to choose the displayed excerpt, verify the bytes through the ordinary
retained-reader path, and bind the citation/Read ref to the same range. If the cache or exact profile vector is
unavailable, do not label the hit semantic or invent a passage; keep any independently verified lexical result
and report the missing semantic evidence.

The local full-precision winner is the evidence location for the nominated unit. When Qdrant stored an int8
quantized multivector, its MaxSim winner/score may differ; preserve the server rank separately and do not claim
that local rescoring reproduces it. A valid semantic candidate still has a concrete retained passage location,
even when it has no literal query-term overlap.

## Retired behavior (historical)

The [prior owner record](https://github.com/UnknownAlienHuman/eliot-search/blob/497b8fd67f79c2b732810f346e25019714778e50/crates/search-query/search-candidate-validator/FUNCTIONS.md#retired-behavior-historical)
preserves the removed digest-echo, current-head-dependent handle and incorrect transformed-offset findings.
They are not current source. Keep real range/integrity checks; request metadata never establishes evidence by itself.

## Direct operation

```text
resolve_evidence(
    RankedHit,
    pinned PublishedView,
    ResolvedScope,
    retained/prepared reader,
    RequestContext
) -> VerifiedEvidenceItem | ItemGap | BackendResultFailure | RequestStop
```

1. Validate route, generation, profile, selected scope and stable point identity against the pinned view.
2. Point-read the exact authoritative `(source_namespace_id, source_id, point_id)` row from that view's redb snapshot. The source ID
   in Qdrant is only a routing hint. On a miss, do not search another source or the latest view.
3. For TextEvidence, obtain the exact retained source/prepared `ObjectRef`, revision, representation, occurrence and ranges from
   that row.
4. Check the actual requested ranges and object/frame capacity before I/O. Use the original absolute deadline
   and cancellation; do not stop accepted reads at a separate model-output or aggregate-read quota.
5. Read through the real immutable-object/prepared-representation owner. Verify content/address/integrity under
   the format actually stored, not echoed metadata. Group selected reads by object when useful; do not rehash a
   multi-megabyte object once per excerpt merely to create another receipt.
6. Validate the range in its own coordinate domain and return actual excerpt bytes/text with final rank and
   contribution metadata.

A current source-head change does not invalidate an old pinned view. The result remains valid while the exact
retained object/representation and view binding exist. Freshness is reported separately; current-state scans or
catalogue digests do not authorize evidence.

That algorithm resolves backend nominations. The planned [standalone read](../README.md#next-slice-direct-retained-read)
instead verifies the exact stored PreparedBinding and retained Source/Prepared objects selected by its reference.
It needs no ranked point row or live QueryWindow. This distinction avoids forcing a direct read through a new
search while preserving source identity, representation coordinates and the same integrity/failure rules.

## Coordinate domains

Use the existing preparation maps and transform records; do not create another universal mapping platform.

- **Raw source bytes:** validate against the retained raw object and raw-byte bounds. Equal excerpt/source span
  lengths are meaningful only here.
- **Decoded/normalized text:** validate against the exact retained prepared representation. Map its clipped
  character-safe range back through the coordinate/loss records; do not add displayed UTF-8 lengths to raw
  offsets.
- **Extracted document text:** bind page/region/representation coordinates and declared gaps/loss. Do not claim
  exact original bytes or one contiguous source range when the mapping is approximate or non-contiguous.

A `VerifiedEvidenceItem` carries its domain, representation, exact retained references, truthful location,
actual excerpt and rank metadata. Expansion reuses this binding through `(window_id, item_index)`; it never
opens arbitrary revision offsets or re-resolves against latest source state. The separate direct-read operation
explicitly selects bounded ranges in a verified retained representation; window-relative restrictions do not
apply to it.

## Preserve failure scope

| Observation | Meaning |
|---|---|
| Foreign route/generation/scope, absent or contradictory pinned point row, malformed/duplicate backend identity | Backend/view inconsistency. Fail or contaminate that backend result; do not silently skip and claim a clean ranked set. |
| Pinned row exists but selected retained object/representation/range is genuinely missing or unsupported | Item-local gap with the actual cause. It may advance the page only when represented in the delivered response. |
| Object digest/address mismatch, invalid map or impossible range | Corruption/integrity failure; emit no excerpt and preserve the cause. |
| Cancellation, session close, absolute deadline or actual delivery exhaustion | Request/page stop at the unhandled item. Not evidence that the item is absent and not permission to refill indefinitely. |
| Temporary storage/system failure | Request/backend failure or finite retry according to the real owner; do not flatten it into permanent missing evidence. |

Charge work already performed. A bounded partial response may contain earlier handled cards/gaps plus a request
stop reason; the untouched tail remains unprocessed. Candidate loss, bounded top-k and window exhaustion never
become exhaustive-negative evidence.

Projection receives verified final-order items and bounded gap summaries. It does not re-sort raw scores,
accept caller coverage Booleans, invent identities or create session/durable handle state. Encoding an exact
verified citation as a reusable read reference is allowed. Keep that formatting in the actual output consumer.

## Remove and verify

Change actual executor/view/reader/result consumers together, then remove:

- public nomination/context/expected-readback structs;
- echoed digest/profile/residency/coordinate/assurance fields;
- request/plan/grant/checkpoint permits fixed by the view/session;
- per-call ordinal/read-budget resets;
- count-only refill/completeness and validation receipts;
- leg/profile-derived fallback identities;
- current-source fences, arbitrary result handles and latest-source expansion checks.

After implementation and minimal pinned compiler/Clippy, check correct raw evidence, UTF-16/newline-normalized
and extracted excerpts, clipped mapped locations, unrelated current-source mutation, foreign composite keys,
wrong bytes with matching echoed metadata, missing versus corrupt versus cancelled reads, temporary failures,
actual capacity limits and same-view expansion. The named source was inspected; no runtime success is claimed.
