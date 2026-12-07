# Generation-bound point identity

The unused legacy/S11 identity Rust package, manifest and exclusive fixtures are removed. Point identities are
allocated by the concrete CONTROL publication owner and persisted before any Qdrant effect.

Keep three values separate:

- `PhysicalGenerationId` names one never-reused Qdrant collection/profile.
- `PublicationSeq` is a checked logical visibility version local to one physical generation; multiple values
  address the same collection. It restarts at zero only in a fresh never-reused physical generation.
- `PointOrdinal` is a durable, never-reused high-water allocation inside one physical generation.

For the existing 16-byte Qdrant ID representation, encode the checked 64-bit physical-generation ID in the high
half and the checked 64-bit `PointOrdinal` in the low half. This encoding does not contain PublicationSeq.
Byte layout (all big-endian), as built today at bins/eliot-searchd/src/published_corpus.rs:348-349 and checked at
crates/search-control-redb/src/publication/collection.rs:131:

| Bytes | Field | Rule |
|---|---|---|
| 0..8 | PhysicalGenerationId (today `generation.sequence`) | u64, never reused, never wraps |
| 8..16 | PointOrdinal | u64 from the generation's `next_point_ordinal` high-water |

The bridge sends these 16 bytes as a Qdrant UUID point ID, lowercase hex in 8-4-4-4-12 groups
(`uuid_text`, search-qdrant-bridge/src/codec.rs:105). `collection.rs:133` rejects `ordinal >= point_count`; that
check is Stage 2/3A only and is deleted for Stage 3B (live counts are not ID bounds).

After counting the complete new source projection with a bounded pass, one allocation transaction reserves a
checked ordinal range and advances `next_point_ordinal`. The publisher streams that range's exact IDs into the
durable pending delta pages, then seals the complete page graph before dispatch. A crash during page capture
discards only the incomplete pending data; the high-water remains advanced, so retries never lower it or reuse
an ID. Counter exhaustion fails closed at the representation limit; it is not a configurable corpus/count
ceiling. Qdrant numeric Range bounds use a double wire value; validate every sequence against the exact
nonnegative safe-integer range before payload/filter conversion. At its upper bound the publisher rolls over to
a fresh physical generation instead of wrapping or rounding. A view/file key always includes both generation
and sequence.

One `generation_evidence` table uses the shared point ID and common source/publication binding, then a tagged
location: Body has real Source/Prepared/unit ranges; Name has an exact catalogue-metadata or Prepared-field/
structure range; Relation (W10) has the exact Prepared artifact reference and byte range of the reference capture
and names the target only as text. Keep labels and genuine source mappings distinct; a metadata offset cannot become body evidence.
Both kinds use one ordinal allocator and resolver. SourceCard is the output view of the published source row,
with source identity as document identity; no separate card row, ID or point is allocated.
Collision/identity validation checks the full ID and saved tagged binding. In Stage 3B, total/body/name live
point counts are inventory counts, not ID bounds: removed points leave gaps, and point resolution must not
reject an ID because its ordinal is greater than or equal to a live count. An ID is resolvable only while its
exact tagged evidence row is retained for the pinned view; a missing row is corruption, not absence. Full graph
validation likewise checks exact persisted IDs and separate body/name inventories without requiring live
ordinals to be contiguous.

Stage 2/3A may keep its deterministic generation-wide ordinal assignment. Stage 3B replaces the complete changed projection of a
source with newly allocated IDs: body points for a body change, name points for a metadata change, both when a
shared scope/locator binding changes. Content-derived preparation/vectors may still be reused. Equal text in
distinct occurrences does not merge evidence; no cross-source or cross-revision point reuse is required. No
mutable global point registry, occurrence-incarnation platform, dual minting or compatibility identity crate is
needed. Updating vector data in the selected compatible named slot does not change point ID, source evidence,
or publication validity. A model/profile change selects a new slot through the paired PublishedView profile
metadata; it is not an ID rewrite.
