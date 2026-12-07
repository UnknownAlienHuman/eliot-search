# Unitization and the complete UTF-8 prepared artifact

The selected P1 implementation exposes prepare_utf8 and decode_prepared_utf8 from [src/prepared.rs](src/prepared.rs).
It depends on the exact owned [materializer product](../search-materializer/FUNCTIONS.md), registry settings/source
values and maintained BLAKE3. It owns no file writer, CONTROL transaction or backend point lifetime.

## Baseline output

Reuse line-preferred range selection over the same MaterializedText text and line inventory. There is no copied
line inventory or per-unit String. Oversized lines split only at UTF-8 scalar boundaries; a scalar larger than
the selected hard unit size is an explicit UnitTooLarge refusal. Complete empty text produces zero units.

UnitSpan describes exact source/identical representation [start,end), logical-line bounds and complete-line flags.
All units are text under this fixed artifact format. Ordinal is vector position within the immutable artifact,
not cross-revision continuity or a backend point ID.

## Representation and ownership

PreparationSettings is registry-owned: utf8_version, line_unitizer_version, preferred_unit_bytes and max_unit_bytes (current code); codec 2 adds `structural_profile`, `extraction_profile` and `relation_profile` (all `u16`, 0 = none; [definition](../README.md#settings-fields)).
The supported pair is 1/1 (profile fields 0 or a known id) with 0 < preferred <= hard <= the registry's 64 KiB complete-unit maximum.
PreparationLimits separately carries fail-only input/output/line/unit/encoded ceilings. Changing those ceilings
cannot change successful encoded bytes.

prepare_utf8 consumes the verified input Vec through String::from_utf8, computes ranges against its attached
inventory and encodes the text plus precomputed descriptors once. Hashing, scanning, allocation, descriptor and
encoding work check the original deadline/cancellation flag and finite dimensions. Size arithmetic is checked;
bounded allocations are fallible. The encoded-byte ceiling is checked before reserving the complete output.

The shared object writer publishes and independently verifies the returned Vec as ObjectKind::Prepared.
The artifact never contains its own subsequently returned ObjectRef. Only the current-preparation outcome and
later evidence records bind that reference.

## Saved wire and acceptance

This section describes implemented codec 1 (`ELSPRP01`, version 1). Codec 2 is defined once in [the preparation recipe](../README.md#prepared-codec-2); the decoder dispatches on the version field and keeps this path unchanged.

The little-endian complete artifact has magic ELSPRP01 and codec version 1, followed by:
source namespace/SourceId, registration revision, exact input ObjectRef format/kind/digest/length,
the typed settings tuple, representation length, descriptor count, actual representation bytes, then descriptors.
Each descriptor encodes four u64 coordinates and two strict boolean bytes. Header and total sizes are derived
from those actual fields with checked arithmetic; no nested legacy/layout-only encoding is retained.

Source row_revision and CONTROL settings/outcome CAS revisions are excluded from artifact identity.
The decoder checks expected source/input/registration/settings, source-only input kind, supported framing,
actual representation length/BLAKE3, UTF-8, finite total size/counts, contiguous complete coverage, scalar boundaries,
hard unit size and real logical-line facts. Counts/total length are checked before descriptor allocation.
Line facts are checked with a streaming cursor, without constructing another line inventory or recomputing
preferred unit boundaries. Trailing bytes and noncanonical boolean values are refused.

PreparedUtf8 has private borrowed text and a bounded descriptor Vec, exposed through text() and units().
Only the artifact buffer determines its lifetime; expected source/settings are checked, not borrowed into it.
The real daemon prepare-source consumer reads its stored Prepared object and uses that borrowed view to emit
bounded actual unit text/ranges. JSON serialization allowance belongs to that caller, not altered chunk settings.

## Empty and gap semantics

Supported empty text creates a complete saved artifact with zero units and exact source/input/settings binding.
BinaryContent/InvalidUtf8 and selected fail-only ceiling refusals can become distinct bound current Gaps.
InvalidSettings/InvalidLimits, binding/integrity/artifact failures, allocation/overflow, Cancelled and Deadline
remain actual operation errors. No sentinel, fabricated empty success or complete-looking partial result exists.

## Current outcome and later consumers

The daemon captures source/current settings/expected outcome, completes object I/O outside redb, then compares
the full captured guard atomically. Stale success/failure cannot install across row changes, ABA or remove-add.
The first actual consumer is prepare-source --source-id UUID --data-root ROOT, using verified retained bytes
even if the original path changes or disappears. retain-file does not acquire an automatic preparation route.

The publication path consumes the stored artifact. The old receipt unitizer,
v3 manifest, Markdown/JATS unitsets and layout-only codec are physically removed with exclusive fixtures.
Their obsolete external projection/publication interfaces are retired by the integration owner. No future
consumer name justifies preserving those routes.

The planned [direct-read slice](../../search-query/README.md#next-slice-direct-retained-read) also consumes this
artifact. inspect_prepared_utf8 returns its validated PreparedBinding and borrowed representation without requiring
a current-source row. That existing binding can validate a historical ref; it does not itself verify the outer
Prepared ObjectRef, replace the retained Source check or promise retention after collection.

The first [structural consumer](../README.md#first-structural-producer) adds Markdown heading/link records
through [Prepared codec 2](../README.md#prepared-codec-2) here (the single layout definition; this package implements its codec and the v1 reader). Its binding includes the profile fields of the same settings/cache key;
v1 decodes as profiles 0/0/0, kind 1, `complete` true, with text/units and unavailable structure. Keep the current v1 description above as implemented
behavior. The linked owner specifies compatible current-row decoding and explicit profile selection before
re-preparation: repeating unchanged ordinary Index must not be claimed to upgrade cached v1 artifacts. Preserve old
reads and the shared reader/marking path; do not introduce a second artifact store.

## W3 streaming target

The current `MaterializedText`/full encoded `Vec`, 64 KiB complete-unit maximum and fail-only input/output/line/
unit/encoded ceilings are legacy implementation details. W3 changes the existing codec/writer to a paged segmented
Prepared representation; it does not replace those constants with another source, line, record or byte maximum.
Keep the current v1 decoder and artifact readable.

Feed the line/unit scanner from the verified retained Source reader in bounded segments. Carry UTF-8 validation,
CR/LF recognition and scalar-boundary state across segment edges. Track line number/start and current unit range,
but do not keep a `Vec` of all lines or units. Prefer line breaks when the next unit boundary is chosen; when one
line exceeds the internal working batch, split it at a UTF-8 scalar boundary and continue through its entire tail.
The preferred unit bytes and segment/write batch sizes bound active buffers only. Every selected input byte remains
in the Prepared representation, and every unit descriptor is written through the paged artifact writer.

Publish the new Prepared ref only after all text segments and descriptor pages are complete and verified. A real
I/O/allocation/deadline/encoding failure keeps the old current outcome and records the precise operation failure;
unsupported binary/UTF-8 content remains the owner's explicit bound Gap. Do not turn `line too long`,
`too many descriptors`, or `encoded artifact too large` into user-data refusals. Empty retained text remains a
successful zero-unit representation. Structural outline records share this paging and status model; an outline
record page is not a second unbounded in-memory collection.

## Verification

After the designated lock-resolution handoff, run the smallest locked check/strict Clippy for both prep owners
and real consumers. Focused saved-artifact cases cover exact text/ranges, borrowed storage, empty, source/registration/
settings binding, ceiling-independent identity, corrupt counts/ranges/flags/trailing bytes, integrity and transient
execution failures. Runtime qualification of shared object/CONTROL/CLI behavior belongs to its designated verifier;
this recipe does not assert those commands have passed.

## Extracted representation units (W7)

For `representation_kind` 2 the unitizer takes the PAGE ranges as input and chooses units per page. `choose_end` in
[layout.rs](src/layout.rs) works over one text and its `LineSpan` inventory and ends a unit at the last line end
at or before `preferred`, else at the first line end within `hard`, else at a scalar boundary. Forced boundary rule:
call it with the page's text slice and its own line inventory, so `start + preferred`, `hard` and the "rest fits"
early return are clamped to the page end; a unit that would reach the page end ends exactly there, and the next
unit starts at the next page's first byte. The U+000C separator belongs to no unit. In the Extracted
representation U+000C also terminates a logical line (identity UTF-8 does not), so each page starts a new logical
line and `ends_at_line_boundary` is true at a page end. An empty page range (a gap page) yields no unit. Add the
page-clamped call as a new function next to `choose_end`; the UTF-8 identity path is unchanged.
