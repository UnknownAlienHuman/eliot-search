# search-result-projector — source map and deletion boundary

> **Retained policy: this package was removed. Result formatting is inlined in
> [verified_query::metadata](../../../bins/eliot-searchd/src/verified_query.rs) and the protocol encoder. The
> rules below are canonical; the API is not.**

## Current consumer

The former crate/manifest/source and exclusive fixtures are removed. Current ranked evidence metadata is
formatted in [verified_query::metadata](../../../bins/eliot-searchd/src/verified_query.rs); the query worker
verifies retained body bytes/ranges before building text-bearing items, and gaps preserve their actual causes.
Protocol/CLI encoding preserves final order. The policy below does not expose or require the retired projector API.

## Output shapes (selected)

The projection emits the protocol's [items](../../search-provider-protocol/FUNCTIONS.md#items) and nothing else:

| Evidence tag | Item | Carries | Never carries |
|---|---|---|---|
| Body, verified passage | `hit` | `rank`, optional `score`, `signals`, `evidence`, `excerpt {start,end,text}` | Name range as a body range |
| Name or catalogue only | `source_location` | `source.status`, matching `memberships[]` (`matched`: `catalogue_path` or `name_text`), optional genuine body `read` target | excerpt, body range, `read_ref` of an unavailable body |
| Missing retained object | `gap` | `SOURCE_OBJECT_MISSING` / `PREPARED_OBJECT_MISSING` | text |
| Relation | `Follow` target | `relation`, `direction`, `binding`, `read` of the site | a target Read target without its own verified binding |

`read_ref` is rendered by the adapters (CLI, MCP), not by the daemon and not stored: for a `hit`/`gap` it is
`r1:{version}:{bytes}:{digest}` of `evidence.prepared` placed beside `evidence` (range = `excerpt.start/end`);
for a DecodedUtf8 match, of `prepared` (range = `representation_start/end`). A `source_location` has none unless it
carries a body `read` target. In passage mode a name nomination of a source that already has a passage is merged
into that hit's `signals`; in document mode one entry per source. The projector keeps the fused order: catalogue
matches first, then adjusted score, then stable identity.

## Retired API description (historical)

| Former API/type | Historical behavior |
|---|---|
| `project_candidate_set(envelope, inputs, budget)` | Owns a complete `Vec`, re-sorts descending by supplied raw score and candidate ID, then applies result/source-byte ceilings after earlier validation/handle work. |
| `CandidateProjectionInput` | Carries already verified source bytes plus an already minted `SearchSourceHandle` and caller public metadata. |
| omission/coverage projection | Copies caller coverage and grows one omission record per rejected item. |
| `verify_handle_target_binding` | Compares supplied IDs only; it reads no handle/window/manifest owner. |
| callers | Normal product query caller was not found. The indexed process fixture constructs and calls it. |

The retired package was described as one 10,337-byte production file downstream of the disconnected
planner/executor/validator and handle systems. That size/API description is historical, not current source presence.

## Replacement

The following semantic sketch describes the projection boundary, not an implemented public API. Final ranking
belongs to retrieval/fusion. Evidence resolution belongs to the pinned view and immutable reader; query-window
lifetime belongs to one `QueryWindow`. Projection receives only final-order verified items and remaining output
limits:

Use the [evidence owner's tagged item and name origin](../search-candidate-validator/FUNCTIONS.md#shared-point-evidence-and-name-origins-w4w5)
directly. The Body variant adds its verified excerpt; the Name variant retains its canonical field range and
any separately verified body/container navigation mapping. Formatting creates no second evidence schema.

```text
format_cards(items: &[VerifiedEvidenceItem], gaps: GapSummary,
             window_items: Option<&[WindowItemRef]>, context: &mut RequestContext)
    -> BoundedResponse
```

Rules:

1. never reorder `items`;
2. reserve/charge item and encoded-byte budget before copying body excerpts;
3. include body source/revision/representation/location and actual verified excerpt directly;
4. format name evidence at its typed origin; its derived label is not a body quote;
5. keep rank/contribution metadata separate from evidence identity;
6. sample finite gap details and retain aggregate counts;
7. ordinary ranked top-k remains explicitly non-exhaustive;
8. output failure does not advance the query-window cursor.

The versioned source row is the SourceCard output projection; there is no separate card row, ID or count. Each
body or `name_unit` point has one shared generation-evidence row with common point/source/view identity and a
tagged `EvidenceLocation`. A name origin is either catalogue-owned metadata, a Prepared metadata field, or an
exact Prepared structure record. Content-derived Prepared labels are not copied into CONTROL; a derived display
label is not itself a body quote. Only a separate genuine retained body/container mapping can supply a body
Read location; the canonical name-field range never doubles as that mapping.

A name-only result remains useful for a binary, empty or unsupported source: the source row supplies status and
catalogue fields, while membership lookup supplies the matching path location. It has no fabricated body excerpt,
Source/Prepared body reference or line range. The emitted point's NameOrigin remains the authority for the matched
name; a source mapping is a separate navigation location, not a replacement for that origin.

This boundary builds structured evidence, not terminal-ready strings. Preserve exact excerpt values and source
coordinates; the [CLI presentation boundary](../../../bins/eliot-search/FUNCTIONS.md#read-only-search) owns safe display
escaping and its expanded-byte limit. JSON escaping preserves the decoded value; lossy display text never becomes
stored evidence or an expansion locator. A verified digest does not authorize terminal control sequences.

These operations are inlined in the current daemon/protocol consumer; the former projector crate was removed.

## Delete after caller cutover

- old `SearchCandidateSet` envelope and handle-oriented result family;
- `CandidatePublicMetadata`, `SearchSourceHandle` input and target-binding helper;
- raw-score sorting/tie behavior;
- caller coverage/proof input and per-omission allocation;
- process fixture pipeline that treats oracle nominations as source-backed evidence;
- projector-specific compatibility/version adapters and source-shape fixtures.

## Verification

Check final order preservation, exact item/output ceilings, no retained-body read for name-only items, bounded
gap details, correct verified body excerpt/location, accurate metadata field/range location, and zero
query-window cursor advancement on partial or failed output.
