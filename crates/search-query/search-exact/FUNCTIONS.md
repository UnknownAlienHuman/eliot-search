# Exact search over retained evidence

The disconnected Exact Rust package, proof/spine APIs, manifest and exclusive fixtures are removed.
The current Search command is ranked text retrieval; it does not claim exhaustive exact matching.
RAW and retained DecodedUtf8 are connected through the actual CLI/daemon and the
[same-session window](../search-continuation/FUNCTIONS.md). The registry owns current delivery/qualification status.

## W3/W4 complete-inventory contract

The current 4096-byte literal, 64-item presentation prefix and frame caps below are legacy implementation
bounds. W3 streams large request patterns, scans the entire declared finite inventory, and pages result delivery;
no item-count or source-size ceiling turns accepted input into an incomplete search. A caller can stop after any
delivered page, but only a finished scan over every selected retained source with no missing/unsupported inputs
can claim a complete negative.

W4 gives a stable `(SourceNamespaceId, SourceId)` to every catalogued source at admission, before it has a
retained body. Include those metadata-only identities in the selected inventory. If a selected source has no
Source head/object, return an explicit unavailable-source gap and keep the scan incomplete; do not silently drop
it from the denominator or report a whole-selection negative. A caller may explicitly request a retained-only
inventory, but the response must state that scope and list the excluded recorded identities/count so its negative
cannot be mistaken for the full named collection.

Keep these states distinct: a valid retained zero-byte Source can complete Raw Exact with no match; a retained
Source with `PreparationGap` can still be scanned and support a valid Raw negative; a retained Ready Source with
a missing Prepared artifact is a representation gap for DecodedUtf8; an admitted source with no retained Source
head/object is unavailable for both body modes. Corruption is still fatal. Source cards make the last state
searchable by name/path without inventing body evidence.

## Implemented raw slice

    eliot-search exact --raw --literal TEXT --data-root ROOT [--source-id UUID] [--limit N]

[raw_exact.rs](../../../bins/eliot-searchd/src/raw_exact.rs) scans the UTF-8 literal's bytes over undecoded
retained Source objects, without Qdrant, live-file reads, preparation or publication. The literal is nonempty
and at most 4096 UTF-8 bytes; arbitrary non-UTF-8 needle input is not supported by this String CLI.
PublishedView::source_inventory supplies the selected committed sources, including Empty and PreparationGap
inputs without points. Latest current/unpublished source rows never replace the pinned revisions.

One private matcher preserves overlapping matches and state across bounded byte blocks, resetting per source.
Each Source ObjectRef is verified by length/BLAKE3 before its occurrences become evidence; one object buffer
is retained at a time. RawSourceRef carries namespace/source IDs, row/registration revisions and the Source
ObjectRef. Matches contain raw byte start/end, a one-based line counted using LF bytes, exact lowercase
hex and a printable ASCII column. Bytes outside ASCII 0x20–0x7e appear as dots in that column.

Raw and Decoded UTF-8 Exact can narrow the pinned inventory with a saved absolute native path prefix
and/or a source class (`primary`, `documentation` or `vendor`). The scope intersects any explicit
source IDs and uses the ranked source classifier. Prefix comparison uses native path components.
An unresolved locator fails the scoped query. An empty intersection gives `EXACT_EMPTY_SELECTION`.
The selected denominator counts the actual intersection.

The complete result accounts selected/scanned/unavailable sources, scanned bytes and total matches. The legacy
`--limit N` bounds whole emitted match/gap items to 1..64; W3 replaces it with page delivery and continuation,
not an end-of-results cap. OutputLimit and scan_complete are separate facts. Missing Source objects are explicit
gaps; corruption is fatal.
complete_negative is true only when every selected source was verified/scanned with zero matches and no missing
input. The shared total frame cap is 8 MiB; no range or matched bytes are clipped.

## Retained DecodedUtf8 identity mode

    eliot-search exact --decoded-utf8 --literal TEXT --data-root ROOT [--source-id UUID] [--limit N]

Exactly one of --raw and --decoded-utf8 is accepted. [decoded_exact.rs](../../../bins/eliot-searchd/src/decoded_exact.rs)
uses the selected committed inventory and its saved source/preparation/settings binding. For a Ready entry it
verifies both retained Source and Prepared ObjectRefs, decodes the SAVED artifact and verifies that its entire
UTF-8 representation bytes equal the retained Source. This proves the identity byte map; BOM and CRLF remain.
It does not decode a live/raw source on demand, materialize, normalize, reprepare or contact Qdrant.

The matcher scans the full saved representation, crossing unit descriptors as well as bounded scan blocks.
Each match carries RawSourceRef/input, Prepared ObjectRef, representation_start/end, source_start/end and
exact UTF-8 text. Source/representation byte ranges coincide only because this identity map was verified.
PreparationGap yields PREPARATION_GAP with prepared=None. Missing Ready input/artifact yields SOURCE_OBJECT_MISSING
or PREPARED_OBJECT_MISSING with Some(selected PreparedRef). Corruption is fatal, never a gap/negative fallback.
Raw remains independent of Prepared availability.

DecodedUtf8Result separates selected/scanned/gap sources, scanned bytes, total matches and the emitted prefix.
The existing 4096-byte UTF-8 literal, 64-item and 8 MiB total-frame bounds are W3 replacement targets. OutputLimit
does not stop scanning; complete_negative requires every selected source/representation verified and scanned,
zero matches and no missing/unavailable/unsupported/representation gap. Empty Ready can complete negatively; an
unavailable source cannot.

Same-session Continue/Expand/expiry use the connected window owner and original representation. Its
[verification scope](../search-continuation/FUNCTIONS.md#verification-scope) preserves the selected Windows/Release limits.
Extracted has no current real producer or implemented route; its target shape is [below](#extracted-mode-w7). Arbitrary non-UTF-8 needle input is not implemented.

## Input semantics are part of the request

Raw bytes, explicitly decoded text and extracted document text are different requests.
Raw literal search scans the exact retained bytes without implicit decoding or normalization.
Decoded/extracted modes require their real retained representation and mapping reader; unsupported
input is a gap, never an empty successful scan. ASCII-insensitive matching is not Unicode case folding.
A no-match concerns the selected retained revisions, not the unobserved live files.

## One execution

Use one pinned source inventory and predicate. Validate request shape and a nonempty literal even for empty
selection, but impose no literal, source, collection or total-match size limit. Stream the literal bytes into the
request's spool file outside the ELIOT data root ([spool tables](../search-continuation/FUNCTIONS.md#spool-tables):
`exact_pattern` and `exact_prefix`); do not first build a pattern-sized `Vec` or `String`. Keep both pattern bytes
and the KMP prefix table in those paged tables, with fixed-width `u64` prefix lengths and a bounded page cache. Build the prefix table by bounded paged
reads/writes too; preprocessing must not allocate a table proportional to literal length in memory. Check the
original deadline/cancellation while receiving the literal and building the table. The owning query/window
retains the pattern, table and preprocessing/scan cursors while work is paused for Continue. Remove scratch when
that query finishes or is abandoned/closed, not merely when one operation pauses. Report actual scratch I/O/space
failures without converting them to a size refusal.

Compile the private matcher once and read one retained object at a time through a bounded input buffer. Keep
only the current matched-prefix offset in memory; preserve it across input byte blocks and use the saved prefix
table after a match to retain overlapping occurrences. Reset matcher state at each source boundary. Byte blocks
need not be independently valid UTF-8. Check the original deadline/cancellation between bounded blocks and
before more reads/output. Charge actual consumed input and integrity work.

## Integrity, memory and output

Verify the retained object before emitting its matches as evidence. Account for any whole-object
buffer/hash requirement. Keep exact ranges in their own representation domain.
Presentation limits and aborted input scanning remain distinct. Complete negative requires every
selected item verified and scanned, zero matches and no missing/unsupported/limit/cancel gap.
Empty selection never widens. Paging may use the existing session window; it does not complete a scan.

## Regex and other predicates

Add another predicate only with an actual consumer and explicit engine/domain/bounds.
Do not infer regex cross-block or anchor behavior from independently evaluated chunks.
No compile-plan service, supplied-readback proof, durable job, permit or receipt API.

<a id="extracted-mode-w7"></a>
## Extracted mode (W7, planned)

`eliot-search exact --extracted --literal TEXT ...` (exactly one of `--raw`, `--decoded-utf8`, `--extracted`; the
MCP `eliot_exact` request takes the same `mode` value `extracted`). It scans the saved representation of a Prepared
artifact with `representation_kind` 2 ([codec 2](../../search-prep/README.md#prepared-codec-2)), verified like
DecodedUtf8 (Source and Prepared ObjectRefs, embedded binding, representation BLAKE3 against the artifact, not against
the Source: there is no identity map). A selected source whose artifact has kind 1 is scanned as DecodedUtf8 would
and says so in its entry; a source with no artifact reports its gap (`PREPARATION_GAP` with the cause, for example
`extractor_unavailable`, `pdf_encrypted`, `pdf_load_failed`, `producer_crashed`, `producer_stalled`) and keeps the scan incomplete.

Match record: `{source_namespace_id, source_id, prepared ObjectRef, representation_start u64, representation_end u64,
page u32, page_start u64, page_end u64, text}`. Ranges are half-open bytes of the extracted representation;
`page` is the 1-based PDF page number from the PAGE record containing the whole match; `page_start/page_end` is that
page's text range (so a caller can compute the in-page offset). There are no raw-source offsets and no `source_start`:
extracted text has no byte map to the PDF, and the response omits those fields instead of repeating representation
values. The matcher resets at every PAGE record boundary and a literal containing U+000C matches nothing, so a
phrase spanning a page break is not found; the result's coverage text states that, and `complete_negative` keeps
its existing meaning (every selected source verified and scanned, zero matches, no gap) without claiming page-spanning
text was searched. Pages with a per-page gap contribute no text: the result lists each gap page
(`PDF_PAGE_NO_TEXT`, `PDF_PAGE_LOAD_FAILED`, `PDF_PAGE_TEXT_FAILED`) under its source, and a source with gap pages
cannot support a complete negative. A citation is `(source, page, representation range)`; a `read_ref` for the
Prepared artifact reads the same range (a Read span of an Extracted artifact reports `page` for each delivered range).
