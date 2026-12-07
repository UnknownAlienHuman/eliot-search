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

## Shared point evidence and name origins (W4/W5)

One `generation_evidence` row per ranked point carries common point ID, source key and publication validity plus a
tagged `EvidenceLocation::Body` or `EvidenceLocation::Name`. Resolve that row once in the pinned view, then verify
the selected variant. Do not maintain parallel body/name evidence tables or model the variants as a record of
nullable offsets and references.

The row's shape (field names fixed for CONTROL, validator and continuation; the bridge's payload set is only
`kind`, `source_key`, point id):

| Field | Meaning |
|---|---|
| `point_id` | 16-byte stable ID, key of the row with `source_key` |
| `source_key` | namespace bytes + source bytes; decoded once |
| `valid_from`, `valid_to` | publication validity interval, the same on every lane |
| `location` | tagged: `Body {input, prepared, unit, start, end, line_start, line_end, boundary flags}`, `Name {origin: NameOrigin, body_target?}`, `Relation {origin_prepared, site start/end, relation_kind, binding, strategy?, confidence?}` |

Continuation spools only `(point_id, source_key, lane, rank, query window, selector page)` and resolves this row
when emitting; it holds no namespace/source-id copy of its own.

`NameOrigin` is one of:

- `CatalogueField`: exact catalogue metadata revision, field and range, for source-owned fields such as basename;
- `PreparedMetadataField`: exact Prepared ref/profile and metadata field/range, for content-derived values such as
  normalized title or authors;
- `PreparedStructure`: exact Prepared ref/profile, structure record and range in its canonical name field, for
  headings and symbols; its optional genuine body/container range is a separate navigation target.

The versioned source row supplies the logical SourceCard projection, status and membership; there is no separate
card row, ID or count. CONTROL binds each point to the origin but does not copy Prepared labels into catalogue
metadata pages. Qdrant's `name_text` is a rebuildable search input. A normalized label or a matching name-vector
range is not body text. A separately verified genuine retained body/container mapping may supply a Read
navigation target; that target does not make the name nomination a verified body excerpt. No canonical name-field
range doubles as a body range, including names produced by a structure record.

Verify the selector's actual membership separately from the global name origin, then project only the matching
membership location and source status. Multiple name points still count as one document. Catalogue fields keep
name-only discovery useful for empty, binary, unsupported or unavailable sources without a body ObjectRef.
Metadata/Prepared field pages and structure are read from the exact pinned origin, never from latest mutable
fields. Body excerpts require an actual verified body-unit nomination.

<a id="relation-evidence"></a>
## Relation evidence (W10/W11)

A `relation` point resolves to `EvidenceLocation::Relation`: the origin Prepared ref and use-site range (the Read target of the site), the relation kind, the producer (`tree-sitter-tags`, `codebase-memory-mcp`, `git-history`) and its binding (`name_resolved`, `graph_resolved` with `strategy`/`confidence`, `unbound`; history `blob_bound`/`path_only`). Verify the site range through the ordinary retained reader before emitting its Read target. A relation whose origin bytes are missing or whose retained digest differs from the imported record is `unbound`: kept, reported, no Read target, never promoted to a verified location. A target Read target is attached only when the target's source is in the pinned view with its own verified binding. The label (name, commit subject) is metadata, not a quotation.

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
2. Qdrant returns exactly this payload set per point: `kind` (`unit` | `name_unit` | `relation`), `source_key` and the point id; nothing else is trusted or required (no separate namespace/source-id fields). Decode `source_key` once to `(source_namespace_id, source_id)`, then point-read the authoritative `generation_evidence` row by `(source_key, point_id)` from the pinned redb snapshot; the row carries the Prepared ref, unit and range. The payload `kind` must equal the row's tagged location variant or the backend result is inconsistent. On a miss, do not search another source or the latest view.
3. For `EvidenceLocation::Body`, obtain the exact retained Source/Prepared refs, revision, unit and representation
   ranges from that row. For `EvidenceLocation::Name`, obtain the exact `NameOrigin`; do not convert its field range
   into a body range or a body `ReadRef`.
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
- **Name origins:** validate the name range against its catalogue or Prepared metadata field. A Prepared structure
  record's separate source-text range is usable only with its exact Prepared binding and valid text boundaries.
  The display label remains metadata even when a Read target exists.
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

After implementation and minimal compiler/Clippy, check correct raw evidence, UTF-16/newline-normalized
and extracted excerpts, clipped mapped locations, unrelated current-source mutation, foreign composite keys,
wrong bytes with matching echoed metadata, missing versus corrupt versus cancelled reads, temporary failures,
actual capacity limits and same-view expansion. The named source was inspected; no runtime success is claimed.
