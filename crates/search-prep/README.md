# Preparation — one retained input, one reusable result

<a id="preparation--one-derived-product-one-structural-unitset"></a>

Preparation produces source-backed text and ranges. It owns no object store, Qdrant effect or query session.
[Delivery order](../../docs/implementation/README.md#delivery-sequence) selects what to implement now. Windows x64
MSVC is the product platform.

<a id="connected-baseline"></a>
## Current code and target

| | Current code | Target |
|---|---|---|
| Artifact | `PreparedUtf8`, magic `ELSPRP01`, codec version 1 ([wire.rs](search-unitizer/src/prepared/wire.rs)): one text + fixed 34-byte unit descriptors | [Prepared codec 2](#prepared-codec-2), defined once below; v1 stays readable |
| Route | `materialize_utf8` owns one `Vec`/`String`; `prepare_utf8` encodes one `Vec` ([prepared_source.rs](../../bins/eliot-searchd/src/prepared_source.rs)) | W3 streams retained segments through one transform pass into the paged writer; the artifact is stored in object format 1 or 2, independent of codec |
| Settings | `PreparationSettings` has four fields ([registry](../search-source/search-source-registry/src/lib.rs)) | Three more fields: [settings](#settings-fields) |

Start Stage 2 with explicitly selected UTF-8 text/code and unchanged text. Line-preferred ranges are sufficient; an
AST, structural manifest, tokenizer/model or old/new occurrence matcher is not a prerequisite. Other formats join
when their retained-input → preparation → evidence path is connected. Do not claim support from a parser's presence.

"Object format 2" always means W3b segmented retained-object storage (`ObjectRef.format_version` 2). "Prepared
codec 2" is the record layout below; W6, W7, W9 and W10 share it and each adds its own record types. Neither
depends on the other: codec 2 can be written into a format-1 object, and format 2 can hold a v1 artifact.

<a id="settings-fields"></a>
## Settings fields

Owner: `PreparationSettings` in [search-source-registry](../search-source/search-source-registry/FUNCTIONS.md).
Current encoding is 12 bytes (`utf8_version u16, line_unitizer_version u16, preferred_unit_bytes u32,
max_unit_bytes u32`) in the artifact header, [current_preparation.rs](../search-control-redb/src/current_preparation.rs)
`put_settings`/`settings` and [object_marks.rs](../search-control-redb/src/object_marks.rs) (mark row length 76 or 96).
Codec 2 appends three `u16` fields, 18 bytes in total; the first twelve bytes and meanings do not change.

| Field | Values (0 = none; also what every v1 artifact and old row decodes as) | Selects |
|---|---|---|
| `structural_profile` | 1 Markdown headings/sections/links (and `eliot-citations` blocks); 2 Rust tags (definitions, owner, name-resolved references); 3 git commit record ([history](../search-source/README.md#history-acquisition)); further ids one per grammar + query, allocated in landing order | The structure producer. Never reinterpret an id; a semantic change takes a new id |
| `extraction_profile` | 1 PDFium text, metadata and pages | The [extracted representation](#w7-pdf-extraction-memory-and-coordinates) |
| `relation_profile` | 1 optional import from the user's codebase-memory-mcp graph | The graph import in [W10](search-code-enricher/FUNCTIONS.md#w10-code-relations) |

`is_supported()` accepts versions 1/1 plus an id present in the build's profile table; an unknown id is
`InvalidSettings`. The CONTROL recipe owns the row discriminator (legacy 12-byte tuple versus 18-byte tuple); every
legacy row/mark decodes with three zeros and keeps matching its old artifact. Settings are a part of output
identity: a changed field makes the current outcome stale and regenerates from retained Source. New sources get
defaults by file name at first admission only (`.md`/`.markdown` → structural 1, `.rs` → structural 2, `.pdf` →
extraction 1, a History-class commit source → structural 3; a `.rs` file also gets relation 1 when
`[relations.graph]` is configured; everything else 0); existing settings are never changed implicitly. Both
`eliot-search prepare-source` and `eliot-searchd --prepare-source` gain `--structural-profile N`,
`--extraction-profile N`, `--relation-profile N` for explicit selection under the existing revision/CAS guard, and
`--retry` (clears this source's crashed producer rows, [isolation](#native-producer-isolation)); repeating the same
input/profile reuses the outcome. Binary-incompatible old rows are
not migrated by a framework: the encoder writes the new tuple, the decoder accepts both.

<a id="prepared-codec-2"></a>
## Prepared codec 2

One stream of little-endian bytes, independent of object format. Offsets below are absolute positions in that stream
(a range read of an object-format-2 object addresses the same positions). Every header, trailer, directory and
record field is packed in the order listed, with no padding or alignment; integers are little-endian, `u8` booleans
are exactly 0 or 1. Constants: `MAGIC = "ELSPRP01"`, `NONE = u64::MAX` (absent `u64` position), `NONE32 = u32::MAX`
(absent `u32` line/page). Line numbers are 1-based; byte ranges are half-open.

```text
[header 112 B][representation][aux text][record pages ...][directory][trailer 96 B]
```

| Header offset | Size | Field |
|---|---|---|
| 0 | 8 | `ELSPRP01` (same magic as v1) |
| 8 | 2 | `codec_version` = 2 |
| 10 | 16 + 16 + 8 | source namespace id, source id, registration revision (as v1) |
| 50 | 43 | input ObjectRef: format `u16`, kind `u8` (1 = Source), BLAKE3 32 B, byte length `u64` (as v1; after W3b `format` may be 1 or 2 and the 8 MiB check in `read_input` is removed) |
| 93 | 18 | settings tuple above |
| 111 | 1 | `representation_kind`: 1 UTF-8 identity (representation bytes equal the input), 2 Extracted |

| Trailer offset (last 96 B) | Field | Type | Meaning |
|---|---|---|---|
| 0 | `representation_start`, `representation_length` | u64, u64 | `representation_start` = 112 |
| 16 | `aux_start`, `aux_length` | u64, u64 | Normalized UTF-8 strings that are not verbatim source text; `aux_start` = 112 + `representation_length` |
| 32 | `directory_start`, `directory_entries` | u64, u64 | Directory length is 32 × `directory_entries`; it ends where the trailer starts |
| 48 | `representation_blake3` | 32 B | BLAKE3 of the representation bytes, computed while streaming them. Kind 1: equals the input digest. It is the "representation digest" of the [vector cache](#w5-semantic-passage-preparation) |
| 80 | `complete` | u8 | 1 when every producer selected by the settings ran to the end of its input; 0 otherwise. Never 1 with an unfinished producer. Per-page gaps (listed below) do not clear it: they state the result |
| 81 | zero pad | 7 B | |
| 88 | `ELSPEND2` | 8 B | |

Record pages lie between `aux_start + aux_length` and `directory_start`, each at its directory entry's `offset`
and `count × record_size` long, contiguous and in directory order. A reader seeks to the end, validates
`ELSPEND2` and sizes, then verifies `representation_blake3` over the representation (and, for kind 1, that it equals
the input digest, as v1 does) and UTF-8 validity. Header, trailer, directory and every record are checked with
checked arithmetic before use. Trailing or overlapping bytes, a non-canonical boolean, a record page outside the
stream or a count/size mismatch is `InvalidArtifact`.

**Directory entry** (32 B, sorted by `(record_type, first_ordinal)`): `record_type u16`, `record_size u16`,
`reserved u32 = 0`, `first_ordinal u64`, `count u64`, `offset u64`. Records of one type are numbered from 0 in
order; consecutive entries of a type are contiguous in ordinal. An entry is one page: the writer's default is 4096
records per page, a writer parameter (the directory records the real size). A decoder finds ordinal `n` by binary
search and range-reads one page. `record_size` must equal the table below. Unknown record types are skipped by a
reader that only needs other types, but the artifact is not `complete`-checked by it.

**TextRef** (17 B): `domain u8` (0 none, 1 representation, 2 aux), `start u64`, `end u64`, half-open bytes in that
domain; domain 0 has `start = end = 0`. Use domain 1 whenever the value is a verbatim source range; otherwise append
the producer's normalized value once to aux. Display labels are navigation names, never body quotations.

**Producer ids** (`u16`, one table for every `producer` field): 1 unitizer, 2 Markdown (headings, links,
`eliot-citations`), 3 tree-sitter tags, 4 PDF extraction, 5 codebase-memory graph import, 6 git commit record.

| Type | Record | Size | Fields | Producer |
|---|---|---|---|---|
| 1 | UNIT | 34 | `start u64, end u64, logical_line_start u64, logical_line_end u64, starts_at_line_boundary u8, ends_at_line_boundary u8` (v1 descriptor, representation coordinates) | unitizer |
| 2 | HEADING | 50 | `level u8` (1–6), `range` start/end `u64` (the heading), `label TextRef`, `section_end u64` (section = heading start..section_end), `parent u64` (heading ordinal or NONE) | W6 |
| 3 | LINK | 66 | `use_start u64, use_end u64, paragraph_start u64, paragraph_end u64` (NONE when absent), `form u8` (1 inline, 2 reference, 3 autolink), `destination TextRef` (parsed, may be unescaped), `definition_start u64, definition_end u64` (reference definition span or NONE) | W6 |
| 4 | PAGE | 21 | `page_number u32` (1-based), `start u64, end u64` (page text excluding separator; empty for a page without text), `state u8` (0 text, 1 gap) | W7 |
| 5 | PAGE_GAP | 6 | `page_number u32`, `cause u16` | W7 |
| 6 | METADATA | 44 | `field u16` (1 title, 2 author, 3 subject, 4 keywords, 5 abstract, 6 bibliography entry, 7 creator, 8 producer, 9 creation date, 10 modification date), `state u8` (0 present, 1 missing, 2 unsupported by this profile), `occurrence u32`, `value TextRef`, `mapped_start u64, mapped_end u64` (genuine representation range or NONE), `page u32` (0 none) | W7 |
| 7 | OUTLINE | 74 | `roles u16` bitmask (bit0 function, 1 method, 2 class, 3 interface, 4 module, 5 macro, 6 type, 15 other; capture mapping in the [outline producer](search-code-enricher/FUNCTIONS.md#owner-capture)), `name_start u64, name_end u64, def_start u64, def_end u64`, `parent u64` (enclosing OUTLINE ordinal or NONE), `owner_type_start u64, owner_type_end u64`, `owner_trait_start u64, owner_trait_end u64` (NONE when absent) | W9 |
| 8 | RELATION | 124 | `kind u8` mapped 1:1 to the bridge payload `relation_kind` strings: 1 `call`, 2 `implementation`, 3 `reference`, 4 `import`, 5 `definition`, 6 `citation`, 7 `commit` (`link` comes from LINK records), `coverage u8` (1 `name_resolved`, 2 `graph_resolved`, 3 `unbound`, 4 `recorded`: a fact the source itself states), `producer u16` (table above), `origin_start u64, origin_end u64` (use site in the representation; NONE when unbound), `target_name TextRef`, `target_qualified TextRef`, `target_path TextRef`, `target_start u64, target_end u64` (byte range in the target's own text; NONE when absent), `target_line_start u32, target_line_end u32` (NONE32 when absent), `confidence u16` (per mille, 0xFFFF none), `strategy TextRef`, `candidates u16` (0xFFFF none), `origin_line_start u32, origin_line_end u32` (graph coordinates, kept when unbound; NONE32 otherwise) | W10, W11, W12a |
| 9 | PRODUCER_RUN | 21 | `producer u16`, `profile u16`, `detail TextRef` (library/grammar/query identity, e.g. `tree-sitter-rust <resolved version>; query <blake3>`, `codebase-memory-mcp <serverInfo.version>; project <name>`) | every producer |
| 10 | GAP | 12 | `producer u16`, `cause u16`, `last_position u64` (last representation byte reached, or NONE) | every producer |
| 11 | CITATION_BLOCK | 17 | `start u64, end u64` (the whole fenced `eliot-citations` block, fence lines included), `valid u8` (1 parsed, 0 malformed: its bytes stay ordinary text and a GAP records the cause) | W12a |
| 12 | ANCHOR | 33 | `position u64` (start of the HTML element), `id TextRef` (the `id` or `name` attribute value of an `<a …>` element in an HTML block or inline HTML, domain 1), `heading u64` (ordinal of the HEADING that follows with only whitespace or other anchors between, else NONE) | W6 |

The unitizer ends a unit before a CITATION_BLOCK and starts the next after it, so citation records never enter
retrieval units, while Read still returns the block's bytes. Each valid citation line becomes a RELATION record
of kind 6 and a Qdrant `relation` point, as the [notes recipe](../search-query/README.md#version-bound-notes) defines.

<a id="relation-confidence"></a>
**Confidence.** The stored value is an integer per mille. The graph's `confidence` is a decimal string, parsed
digit by digit (never through a binary float): per mille = value × 1000, rounded half away from zero (`"0.12"` →
120, `"0.1235"` → 124, `"1"` → 1000). A string that is not a decimal in 0..=1 makes the row unparseable. Every
reader shows it as per mille / 1000, a JSON number with at most three decimals (120 → `0.12`, 820 → `0.82`): the
Qdrant payload `confidence`, Follow's `confidence`. 0xFFFF (none) means the field is absent.

RELATION fields per kind (a field not listed is NONE / NONE32 / domain 0 / 0xFFFF):

| Kind (producer) | coverage | origin | target_name | target_qualified | target_path | target_start/end, target_line_* | strategy, confidence, candidates | origin_line_* |
|---|---|---|---|---|---|---|---|---|
| 1 call, 2 implementation (3 tags) | 1 | the `@reference.*` node range | the paired `@name` range (domain 1) | — | — | — | — | — |
| 1 call, 2 implementation, 4 import, 5 definition (5 graph) | 2 bound, 3 unbound | bound: the anchored range ([W10](search-code-enricher/FUNCTIONS.md#w10-code-relations)) | short name (aux) | graph `qualified_name` (aux) | graph target `file_path` (aux) | target `start_line`/`end_line` | CALLS only: `strategy` (aux), `confidence`, `candidates` | the graph's lines |
| 6 citation (2 Markdown) | 4 | the citation line, without its LF | `read_ref` string contents (domain 1) | — | `path` value, unescaped (aux) | `start`/`end` of the record (bytes in the cited Prepared text) | — | — |
| 7 commit (6 history) | 4 | the path line, without its LF | old path (domain 1) for `R`, else none | new blob id hex (domain 1), none for `D` | path (domain 1) | — | status letter (domain 1) | — |

Cause codes (`u16`). One name per cause. A source's preparation state (status, `PreparationGap::code()`, per-page
and per-source gaps in Inspect) spells it in lower case (`PRODUCER_CRASHED` → `producer_crashed`); a query
response's `gaps[].missing` uses the upper-case name, as all query codes do (`PRODUCER_UNAVAILABLE`): 1 `PARSE_ERRORS`, 2 `OFFSET_RANGE`, 3 `MATCH_LIMIT_EXCEEDED`, 4
`PRODUCER_FAILED` (I/O or allocation at `last_position`), 5 `PRODUCER_CRASHED`, 6 `EXTRACTOR_UNAVAILABLE`, 7
`PDF_ENCRYPTED`, 8 `PDF_PAGE_NO_TEXT`, 9 `PDF_PAGE_LOAD_FAILED`, 10 `PDF_PAGE_TEXT_FAILED`, 11
`PRODUCER_UNAVAILABLE` (for example no graph configured; stated, not an error), 12 `PRODUCER_STALLED` (the
extraction child sent no frame within `[extraction] idle_ms`), 13 `PDF_LOAD_FAILED` (PDFium rejected the document:
`FormatError`/`FileError`, or an unknown error before the first page).

A cause with no usable representation (5, 6, 7, 12, 13 from PDF extraction) is a whole-source `PreparationGap`
outcome in CONTROL and needs no artifact. New variants of
[current_preparation.rs](../search-control-redb/src/current_preparation.rs) `PreparationGap` (tag, `code()`):
`ProducerCrashed` (9, `producer_crashed`), `ExtractorUnavailable` (10, `extractor_unavailable`), `PdfEncrypted`
(11, `pdf_encrypted`), `ProducerStalled` (12, `producer_stalled`), `PdfLoadFailed` (13, `pdf_load_failed`). Tags
3–8 (the ceiling gaps W3b removes) stay reserved and are never reused; old rows with them still decode. Operational
failures (deadline, cancel, I/O in the writer) never become a GAP record or gap outcome; they leave the previous
outcome.

**v1 compatibility.** One decoder entry point reads magic + `codec_version`: 1 runs the existing decoder and
reports `representation_kind` 1, profile 0/0/0, UNIT records from its descriptor array, `complete` true,
`representation_blake3` = the input digest and nothing else; 2 runs the layout above. Writers produce codec 2 once it lands; a v1 artifact is never rewritten by
reading. Old artifacts have unavailable structure until the selected source is prepared again with a new profile
(ordinary Index reuses a matching Ready outcome, so a codec change alone does not regenerate it).
`inspect_prepared_utf8` and the direct-read contract validate the binding and representation of both versions.

**Writing.** The paged writer streams representation segments to the object; UNIT/PAGE and other record pages and aux
text are staged in the writer's private staging files while the representation streams, appended in the order above,
then directory and trailer. The new Prepared ObjectRef is installed only after the trailer is written and the shared
object writer has verified the complete object. A structure producer that needs the finished text (Markdown, Tree-sitter)
runs after the representation is committed to staging, reading it back through the retained reader.

<a id="first-structural-producer"></a>
## First structural producer

The first guide-to-evidence outcome needs Markdown headings/sections and explicit links in the existing preparation
owner, connected to the direct reader and scoped path resolver. The
[inspected pulldown-cmark donor](../../docs/audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#markdown-offset-iterator-released-fix-not-yet-adopted)
(inspected 0.13.6; add it with at least that version) provides pull events with source byte ranges ([Parser
API](https://docs.rs/pulldown-cmark/0.13.6/pulldown_cmark/struct.Parser.html)); it is not currently installed.

Extend the [prepare-source route](../../bins/eliot-searchd/src/prepared_source.rs) with the profile flags above. The
[settings owner](../search-control-redb/src/current_preparation.rs) updates under its existing revision/CAS guard, then
the normal preparation path regenerates from retained Source because the old outcome no longer matches. Ordinary
Index/ensure-settings preserves existing settings; no hidden upgrade or query-time parse. Old exact refs read their
old artifacts while retained.

Parse the exact retained UTF-8 once per input/profile. Emit HEADING records (level, normalized display label,
heading range, parent, section end) and LINK records (use-site range, parsed destination, reference-definition
span from the donor's `reference_definitions` map, enclosing paragraph range where the orientation consumer needs the
authored reading cue) and ANCHOR records for every `<a>` element with an `id` or `name` attribute found in
`Event::Html`/`Event::InlineHtml` text (attribute value in double or single quotes; other HTML is ignored). Parser
options: `ENABLE_TABLES | ENABLE_FOOTNOTES | ENABLE_STRIKETHROUGH | ENABLE_TASKLISTS` (GitHub's set);
`ENABLE_HEADING_ATTRIBUTES` stays off, so a `{#id}` suffix remains heading text, as GitHub renders it. A LINK's
`paragraph_*` is its innermost enclosing paragraph or table cell, NONE when there is neither. A parsed destination may be unescaped/normalized and is not its raw spelling; its definition
can be outside the use-site range. A heading event spans the heading, not its section: derive `section_end` from the
next same-or-shallower heading or EOF. Keep code fences, Unicode, duplicate headings and reference-style links correct
through the donor, not regexes. A fenced code block whose info string is exactly `eliot-citations`
(`Tag::CodeBlock(CodeBlockKind::Fenced(info))`) becomes one CITATION_BLOCK record spanning the fence lines; its
lines are parsed by the [notes rules](../search-query/README.md#version-bound-notes) into RELATION kind 6 records
(field use in the per-kind table above), and a version or record error writes a GAP (`producer` 2, cause
`PARSE_ERRORS`, the bad line's start) with `valid` 0 only when the version line is wrong. Titles/labels help
selection; purpose and why-to-read passages come through the same
verified text reader. Records refer to the source text; do not store a body copy per node, extract intent with a
model or serialize a complete AST.

Do not charge records or encoded outline bytes against an input-derived maximum. Walk the donor's event stream, hold
only the heading stack and one open section boundary, and append record pages to the writer. `pulldown-cmark` takes
the source `&str`: this route still holds the complete Markdown text plus parser/reference-definition state. It avoids
a full AST and an all-record `Vec`, but it is not O(1) memory. If the parser/materialization/writer fails, write a GAP
record (`PRODUCER_FAILED`, last position), set `complete` 0 and keep the plain text and name card searchable. Never
publish a partial outline with `complete` 1 or turn a numeric threshold into `input-limit`.

Inspect exposes the outline and refs; Read uses the same ranges; Follow resolves a local path/fragment in the selected
view, preserving unresolved/external targets, and re-resolves destinations against that view even when the origin is
unchanged. Generated heading slugs and HTML anchors need a declared supported dialect/producer; a parser heading ID is
not automatically a GitHub anchor. Do not fetch linked URLs or execute document code. A link is evidence of a
reference, not of agreement.

Reusable structure lives in the same Prepared artifact; CONTROL indexes serve actual catalogue/reverse-link lookups
only. Ordinary UTF-8 reads/search do not depend on structural success. The
[first Rust outline](search-code-enricher/FUNCTIONS.md) uses Tree-sitter with the grammar's bundled tags query;
[code relations](search-code-enricher/FUNCTIONS.md#w10-code-relations) add name-resolved references and an optional
graph import. No generic parser registry, graph database or language-server farm is required.

Prepared owns content-derived labels and structure once. Bounded Qdrant `name` points (W4) and vectors are rebuildable
projections; CONTROL binds a name point to its origin rather than copying headings, symbols, titles or authors into
catalogue pages. A basename remains catalogue-owned. A normalized label does not become a body quote: only an exact
Prepared range is a Read location.

<a id="native-producer-isolation"></a>
## Native producer isolation

Native code (PDFium, tree-sitter, the ONNX runtime) can crash the process. Every run of one on an input is guarded
by a row of the CONTROL [`producer_attempts`](../search-control-redb/FUNCTIONS.md#producer-attempt-markers) table,
keyed by `(input ObjectRef, producer profile)`; the CONTROL recipe owns the encoding and the two-strike rule. In
short:

- A run inserts a `running` row before it starts and deletes it in the transaction that records its result, or
  in a transaction that changes no outcome when it ends by deadline, cancel or writer I/O failure.
- A `running` row whose process is gone is a strike. The first strike lets the next normal attempt run once more,
  because a killed or powered-off host is not the input's fault. The second strike turns the row `crashed`.
- The parent observing its extraction child exit without DONE/FAIL, or the idle watchdog firing, is unambiguous:
  the row turns `crashed` at once.
- A `crashed` row is never retried automatically. A changed input or profile is a new key; `prepare-source --retry`
  deletes this source's `crashed` rows.

What a `crashed` row means per producer:

| Producer | Effect while `crashed` |
|---|---|
| PDF extraction (child process) | Whole-source gap outcome `ProducerCrashed` / `ProducerStalled`; no artifact |
| tree-sitter (in-process) | The artifact is produced without that structure producer: representation, units and a GAP record (`producer` 3, cause `PRODUCER_CRASHED`, `last_position` NONE), `complete` 0. Text stays searchable |
| ONNX embedding (in-process; key = Prepared ObjectRef + `onnx@<profile_id>`, one row per artifact being embedded) | That artifact's passages get no vectors; they count as missing in `semantic_coverage` and status names the cause |

PDFium (and later C/C++ document parsers) runs in a short-lived child extraction process
([protocol](#extraction-child-protocol)). Tree-sitter and ONNX run in-process; a crash there kills the host
process and is found through the row on the next writer open.

<a id="reuse-without-merging-sources"></a>
## Reuse without merging sources

Key reusable transformation products by the exact retained input-content digest and every output-affecting
profile: format/transform and parser or grammar identity, tokenizer and chunk-boundary rules, Unicode/line policy,
model revision/checksum, query/passage prefixes, pooling, normalization, token limit, quantization and artifact
codec. Cache body text, unit records, relative structure ranges and relative passage-vector ranges as
content-derived outputs. A cached range is relative to its representation/unit; apply it through the current
source's Prepared binding before exposing an absolute citation.

Keep source provenance in separate binding rows: `SourceNamespaceId`, `SourceId`, source revision/ObjectRef,
registration revision, Prepared ObjectRef/settings, current membership paths/classes and source-specific status. Two
registered roots with identical bytes may reuse a computation but remain distinct bindings, memberships and
citations. A source path, class or failure state is not a body-cache key. Content-extracted title/authors and
structural labels stay in the reusable Prepared result; the versioned source row supplies catalogue-owned fields and
status, including when no Prepared body exists.

<a id="w5-semantic-passage-preparation"></a>
## W5 semantic passage preparation

W5 fills vectors in the foreground Index after lexical publication; a vector missing at the end of an Index stays
visible as partial coverage and is filled by the next Index (resumable by the cache below). W8 later moves the same
fill into the background worker. The loaded runtime lives in the process that fills; a query process loads it only
through the [persistent query child](../../bins/eliot-search-mcp/FUNCTIONS.md#persistent-query-child) (one
`eliot-searchd --session-stdio` per MCP process). There is no embedding frame: the child embeds a query while it
handles the session's `SessionClientFrame::Open` (each query window is encoded once, with `query: ` and the
profile's token budget) and reuses those encodings for the window's later `Continue` and `Expand` frames; `Cancel`
and `Close` end the window, not the loaded model. Today the MCP server creates a `QueryClient` per call
([server.rs](../../bins/eliot-search-mcp/src/server.rs), `QueryClient::new()` in the job loop). A one-shot process pays and reports its real cold model load.

**Model files.** The package carries the `embedding-model` component of
[`components.json`](../../integrations/eliot-search/README.md#package-components): the directory
`models/multilingual-e5-small` with exactly `onnx/model.onnx`, `tokenizer.json`, `config.json`,
`special_tokens_map.json` and `tokenizer_config.json` from the Hugging Face repository `intfloat/multilingual-e5-small`
(MIT), at the revision the builder downloaded and recorded with each file's SHA-256. These are the files
fastembed's own built-in `MultilingualE5Small` uses (fastembed 7.8.0 `models/text_embedding.rs`: `onnx/model.onnx`,
the repository-root tokenizer files, `Pooling::Mean`). The daemon verifies every hash before the first load.

**Embedding profile identity** (the one definition; the bridge, CONTROL `published_view_profiles` and the cache use
it). The profile is this JSON object, built at runtime from the `embedding-model` entry and the constants below:

```json
{"comparator":"max_sim","dimensions":384,"distance":"cosine",
 "files":{"config.json":"<sha256>","onnx/model.onnx":"<sha256>","special_tokens_map.json":"<sha256>","tokenizer.json":"<sha256>","tokenizer_config.json":"<sha256>"},
 "max_tokens":512,"model_repository":"intfloat/multilingual-e5-small","model_revision":"<40-hex>",
 "normalize":"l2","passage_overlap_tokens":0,"passage_prefix":"passage: ","pooling":"mean","query_prefix":"query: "}
```

Canonical bytes = `serde_json::to_vec` of that object held as nested `BTreeMap<String, serde_json::Value>` (keys
sorted by bytes at every level, no whitespace, integers without fraction); `profile_id` = lowercase hex BLAKE3-256 of
those bytes. The Qdrant slot name is `v-` + the first 16 hex characters of `profile_id`; the cache directory and
every key use the full `profile_id`. The [model card](https://huggingface.co/intfloat/multilingual-e5-small)
specifies the prefixes, attention-mask mean pooling, L2 normalization and the 512-token input. The recorded revision
and file hashes are the model's identity (what produced the vectors), not a dependency pin: the builder records
whatever current revision it downloaded. The ONNX Runtime library version is not part of the identity.

**Token-counted splitting.** Never rely on truncation. The splitter counts the prefix and special tokens in the same
budget (`max_tokens`), prefers line boundaries inside a unit, and splits an overlong line at a token-safe UTF-8
boundary so its tail is indexed too. Tokenizer access is a direct dependency on the Hugging Face `tokenizers` crate
(`default-features = false, features = ["fancy-regex"]`, the version fastembed resolves) loading the packaged
`tokenizer.json` (the file passed to the embedding runtime, so counts agree); fastembed exposes no token counts. Token offsets give byte ranges. Persist each passage's half-open UTF-8 range relative to its unit.
Boundary overlap is a profile field (`passage_overlap_tokens`, default 0); assess cross-boundary tasks before changing
it, accounting for duplicate vector work. Byte coverage across windows does not establish whole-input semantic
equivalence; a relationship spanning boundaries can be missed.

Apply this bounded preparation to W4 `name` points, each from one exact origin: a catalogue metadata field and
revision, or a Prepared METADATA/HEADING/OUTLINE/RELATION record. A name-vector winning range stays in that origin's
coordinate domain and yields navigation, not a body quotation. Do not join unrelated fields without explicit
boundaries. Lexical name windows are independent of model windows; replacing a model never rechunks the BM25
projection. Keep name/body vector coverage separate.

**Runtime route.** Dependency `fastembed` with `default-features = false, features = ["ort-load-dynamic",
"fancy-regex"]`: the default features download ONNX Runtime at build time and pull `hf-hub`; neither is allowed.
ONNX Runtime is the package's `onnxruntime` component (`onnxruntime.dll` from the `Microsoft.ML.OnnxRuntime` NuGet
package, `runtimes/win-x64/native/`, MIT). fastembed 7.8.0 depends on `ort` 2.0.0-rc.15 with `api-24`, so the
library must be ONNX Runtime 1.24 or later. Load order in the filling process, once:

1. `ort::init_from(<absolute path of onnxruntime.dll>)?.build()?` gives the `Environment`; this must run before
   any other `ort` call.
2. `UserDefinedEmbeddingModel::new(onnx_bytes, TokenizerFiles { tokenizer_file, config_file,
   special_tokens_map_file, tokenizer_config_file }).with_pooling(Pooling::Mean)`; `new` leaves `pooling` at
   `None`, and built-in E5 defaults do not apply to this route
   ([source](https://docs.rs/fastembed/7.8.0/src/fastembed/text_embedding/init.rs.html)).
3. `TextEmbedding::try_new_from_user_defined(model, InitOptionsUserDefined { environment: Some(env),
   max_length: 512, .. })`, CPU execution provider only.

The ONNX graph outputs token-level `last_hidden_state`, which is why mean pooling with the attention mask is
correct. Verify vectors are finite and unit-normalized before publication. No downloads at build or run time.

**Code location.** The loading, splitting, embedding and vector-cache code is the new module
`bins/eliot-searchd/src/embedding.rs` of the daemon (the process that fills vectors); `eliot-searchd/Cargo.toml` gains
`fastembed`, `tokenizers` and `ort` (`default-features = false, features = ["load-dynamic", "std", "api-24"]`, a
caret requirement on the version fastembed resolves; needed only for `ort::init_from`).

<a id="w5-offline-load-check"></a>
**Required executed check: offline load (the W5 implementer's first step).** It runs before any W5 code is written,
in a scratch crate outside the repository, because the workspace has no embedding dependency yet:

1. Get the five model files at the current revision of `intfloat/multilingual-e5-small` into `$m` (same layout as
   the package: `onnx\model.onnx` and the four root files) and `onnxruntime.dll` from the current
   `Microsoft.ML.OnnxRuntime` NuGet package (`runtimes\win-x64\native\`) into `$o`.
2. `cargo new --bin $env:TEMP\w5-embed-probe`, then put the dependencies below in its `Cargo.toml` and the program
   below in `src\main.rs`.
3. `cargo tree --manifest-path $env:TEMP\w5-embed-probe\Cargo.toml -i hf-hub` must report that `hf-hub` matches no
   package (no download code is linked); the same for `-i ureq`.
4. With networking off: `cargo run --release --manifest-path $env:TEMP\w5-embed-probe\Cargo.toml -- $o\onnxruntime.dll $m`.

```toml
[dependencies]
fastembed = { version = "7.8", default-features = false, features = ["ort-load-dynamic", "fancy-regex"] }
ort = { version = "2.0.0-rc.15", default-features = false, features = ["load-dynamic", "std", "api-24"] }
```

```rust
use fastembed::{InitOptionsUserDefined, Pooling, TextEmbedding, TokenizerFiles, UserDefinedEmbeddingModel};
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let args: Vec<String> = std::env::args().collect();
    let dir = std::path::Path::new(&args[2]);
    let read = |p: &str| std::fs::read(dir.join(p));
    let environment = ort::init_from(&args[1])?.build()?;
    let model = UserDefinedEmbeddingModel::new(read("onnx/model.onnx")?, TokenizerFiles {
        tokenizer_file: read("tokenizer.json")?, config_file: read("config.json")?,
        special_tokens_map_file: read("special_tokens_map.json")?, tokenizer_config_file: read("tokenizer_config.json")?,
    }).with_pooling(Pooling::Mean);
    let mut options = InitOptionsUserDefined::default();
    options.environment = Some(environment);
    options.max_length = 512;
    let mut embedder = TextEmbedding::try_new_from_user_defined(model, options)?;
    let inputs = ["query: hello", "passage: hello", "passage: привет", "passage: the tax rate on imported steel"];
    let v = embedder.embed(&inputs, None)?;
    for (text, e) in inputs.iter().zip(&v) {
        let norm = e.iter().map(|x| x * x).sum::<f32>().sqrt();
        println!("{text}\tdims={}\tfinite={}\tnorm={norm:.6}", e.len(), e.iter().all(|x| x.is_finite()));
    }
    let dot = |a: &[f32], b: &[f32]| a.iter().zip(b).map(|(x, y)| x * y).sum::<f32>();
    println!("same={:.6}\tunrelated={:.6}", dot(&v[0], &v[1]), dot(&v[0], &v[3]));
    Ok(())
}
```

Pass: exit 0; four lines with `dims=384`, `finite=true` and `norm` within 1 ± 0.00001 (fastembed L2-normalizes after
pooling); `same` greater than `unrelated`. This program has not been run yet: if it does not compile against the
resolved fastembed, correct the API calls in this recipe in the same change; a compile fix is not a failed check.
Record the outcome (commit, versions, output) in the
[Qdrant capabilities register](../../docs/audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#qdrant-capabilities-used-by-the-plan).
A failed check (a load error, wrong dimensions, non-unit norms or `same` ≤ `unrelated`) stops W5: change this
recipe (files, runtime route or model) first. Never add a download, a second runtime or a fallback model. Once
`embedding.rs` exists, the same four inputs and assertions become its unit test, run by `just test`.

**Full-precision passage-vector cache** (rebuildable; the Qdrant int8 copy is only for nominations, not excerpt
selection). Owner: the vector-filling process (Index now, W8 worker later). Key: BLAKE3 of `representation digest ||
preferred_unit_bytes u32 || max_unit_bytes u32 || line_unitizer_version u16 || extraction_profile u16 ||
profile_id`; the representation digest is the Prepared trailer's `representation_blake3` (the input digest for kind
1 and for every v1 artifact), so two sources with identical bytes share it while their bindings stay separate. File
`cache/vectors/<profile_id hex>/<key hex>.elsvec` under the data root, written to a temp name and renamed no-clobber.

| Offset | Size | Field |
|---|---|---|
| 0 | 8 | `ELSVEC01` |
| 8 | 32 | key |
| 40 | 2 | dimensions (384) |
| 42 | 8 | passage count `P` |
| 50 | 26 × P | passage table: `unit_ordinal u64, start u64, end u64` (range relative to the unit text), `tokens u16` |
| 50 + 26P | 4 × 384 × P | `f32` little-endian vectors, row-major in table order |
| end − 32 | 32 | BLAKE3 of all preceding bytes |

A missing, short or hash-mismatched file is recomputed, never an error and never read as zeros. Cleanup: the profile
directory is deleted when its slot is retired (the retention rule below); maintenance also removes a file whose
representation digest no longer belongs to any Prepared outcome referenced by a current, pending or pinned view.

**Slots.** Give each immutable `profile_id` its own named-vector slot (`v-` + 16 hex, above). Stage 2's vectorless
Qdrant collection has `VectorsConfig::Multi(empty)`: W5 registers its first slot and each later profile adds its own
through Qdrant 1.20 `create_vector_name` / `CreateVectorNameRequest` with `DenseVectorCreationConfig` (executed on a
populated collection on 2026-12-07, see the bridge evidence table). The
[bridge recipe](../search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#w5-named-vector-slots) owns schema,
quantization, readback and uncertain-effect steps. A compatible slot is an additive extension; an incompatible
physical schema/resource profile still uses a fresh generation. A slot never mixes models, and old readers select
their recorded slot while tolerating others.

Do not select a new profile through a guarded transition from `g` to the next reserved unused sequence `h > g` until
its slot's schema, declared dimensions/distance (384/Cosine), MaxSim multivector comparator, int8 scalar quantization,
explicit HNSW/resource settings and exact Qdrant readback are settled through the existing publication/CONTROL
pending-effect path. `update_vectors` writes point values only; embedding continues after selection and missing values
stay visible as partial coverage. A batch that names a point deleted in the meantime fails with `Not found` while the
other points of the batch are already written (executed 2026-12-07): the filler then retrieves the batch's IDs
without payload or vectors, drops the absent ones and resends the rest. Resending is idempotent; never treat that
error as "nothing written". Keep the prior profile usable during staging. Retain each old slot, its model files
and its cache directory until no current, pending or pinned view can query that profile.

<a id="w7-pdf-extraction-memory-and-coordinates"></a>
## W7 PDF extraction

**Routing.** A source is routed to PDF extraction when its `extraction_profile` is 1 AND the final file-name
component of its membership locator ends in `.pdf` (ASCII case-insensitive) AND `%PDF-` occurs within the first 1024
bytes of the retained Source (range-read before extraction). Anything else takes the UTF-8 route (a `.pdf` without
the signature gets the ordinary BinaryContent gap; a signature in a file not named `.pdf` is not routed). The
route decision is made in the prepare route of [prepared_source.rs](../../bins/eliot-searchd/src/prepared_source.rs).

**Extracted layout.** `representation_kind` 2; the representation is the page texts joined by one U+000C (form feed,
0x0C) after every page except the last. PAGE records give each page's text range excluding the separator, in page
order; a page without usable text has an empty range, `state` 1 and a PAGE_GAP with its cause (`PDF_PAGE_NO_TEXT`: no
text layer; `PDF_PAGE_LOAD_FAILED`; `PDF_PAGE_TEXT_FAILED`: Unicode-map/extraction failure). Never turn a missing
page into an empty successful page. Whole-document `PDF_ENCRYPTED` (password-protected) and `EXTRACTOR_UNAVAILABLE`
(library missing/unloadable) are whole-source gaps with no artifact. The separator is a hard boundary and never page
evidence, quoted text or part of a citation. A page citation carries `page_number` and the PAGE range; there are no raw-source
offsets, because extracted text has no byte map to the PDF. OCR and visual layout analysis are later producers.

**Metadata.** The PDF Info dictionary supplies title, author, subject, keywords, creator, producer, creation and
modification dates (METADATA records, fields 1–4, 7–10). A verbatim value is a representation range only if it truly
occurs there; normally the producer's value is appended once to aux. `abstract` and `bibliography entry` have no
PDFium source: write them with `state` 2 (unsupported by this profile) until a producer exists. A field absent from
the file is `state` 1. Name projection reads these records; CONTROL stores only the source/Prepared binding. Never
build a whole author/bibliography `Vec` or send transient extractor strings to Qdrant without a retained origin.

**Units never cross a page.** The line-based `choose_end` in [layout.rs](search-unitizer/src/layout.rs) sees the
whole text; for kind 2 the unitizer runs it once per PAGE range: the text slice is the page, `start`/`hard`/the "rest
fits" early return use the page end instead of `text.len()`, so the last unit of a page ends at the page end and the
next page starts a new unit. The U+000C separator belongs to no unit; U+000C also terminates a logical line in the
Extracted representation, so `ends_at_line_boundary` is true at a page end. Retrieval passages (W5) are computed per
unit and therefore never cross a page either.

**Coverage note.** Exact on an Extracted representation resets its matcher at every page boundary, and a literal
containing U+000C matches nothing. A phrase that spans a page break is therefore not found; a no-match says nothing
about text across a page break. Document this in the Exact result's coverage text, not as completeness.

**Reading order.** PDFium defines `PdfPageText::all()` in PDF content order and warns that complex layouts may differ
from visual order ([page text API](https://docs.rs/pdfium-render/0.9.6/pdfium_render/prelude/struct.PdfPageText.html)).
Do not claim verified column/table/equation order from page text alone. Iterate `PdfPageTextChars` and stream
characters; do not call `all()` into a second full document string. PDFium document/page state still grows with the
page and parser data; record that profile and let real memory/I/O failures leave extraction incomplete without a PDF
or page-size ceiling.

**Library.** Dependency `pdfium-render` with `default-features = false, features = ["pdfium_latest",
"thread_safe"]` (no image rendering). PDFium itself is the package's `pdfium` component
([`components.json`](../../integrations/eliot-search/README.md#package-components)): `bin/pdfium.dll` from the
`pdfium-win-x64.tgz` asset of a [pdfium-binaries](https://github.com/bblanchon/pdfium-binaries) release whose
Chromium build is at or after the build that the resolved pdfium-render's `pdfium_latest` feature names. (Evidence
only, not a requirement: on 2026-12-07 pdfium-render 0.9.7 mapped `pdfium_latest` to `pdfium_8179`, and
pdfium-binaries `chromium/8193` was the current release.) The parent resolves the component's absolute path
from `components.json` and verifies its SHA-256; the child binds with `Pdfium::bind_to_library(path)` on that path
only (no PATH or DLL search order, no system copy). A missing, hash-mismatched or unloadable file is the per-source
`EXTRACTOR_UNAVAILABLE` gap; the product still runs and other formats are unaffected.

In the child: `load_pdf_from_reader(reader, None)`. `PdfiumError::PdfiumLibraryInternalError(PasswordError)` is
`PDF_ENCRYPTED` (a document with only an owner password opens and is extracted); `FormatError`, `FileError` or any
other error before the first page is `PDF_LOAD_FAILED`. Per page: `page.text()` failing is `PDF_PAGE_TEXT_FAILED`,
loading the page failing is `PDF_PAGE_LOAD_FAILED`, zero characters from `text.chars()` is `PDF_PAGE_NO_TEXT`.
Metadata: `document.metadata().get(PdfDocumentMetadataTagType::Title | Author | Subject | Keywords | Creator |
Producer | CreationDate | ModificationDate)`; absent or empty is `state` 1.

<a id="extraction-child-protocol"></a>
**Extraction child protocol.** The child is `eliot-searchd --extract-pdf`, a mode of `bootstrap::parse`
([bootstrap.rs](../../bins/eliot-searchd/src/app/bootstrap.rs), a new `Parsed::ExtractPdf` variant; it opens no data
root and takes no other argument). The preparing process spawns its own executable through the daemon's
`owned_child::owned_command` ([code locations](#producer-code-locations): stdin and stdout piped, stderr null,
`kill_on_drop(true)`, no other inherited handle). The child exits on CANCEL, after sending DONE or FAIL, when stdin reaches
EOF or when a stdout write fails, so a parent that dies takes its child down without a job object. Exit status 0
after DONE, FAIL or CANCEL; anything else is a crash. PDFium is not thread-safe: the child runs one extraction thread
and one document at a time; more throughput means more children (`[extraction] children`, default 1). Frames reuse
the 4-byte little-endian length prefix of [frame.rs](../search-provider-protocol/src/frame.rs): a frame is at most
`search_contracts::MAX_FRAME_BYTES` ([bounds.rs](../search-contracts/src/bounds.rs) line 2, 8 MiB, a page size) and
its body at most `search_provider_protocol::MAX_BODY_BYTES` ([lib.rs](../search-provider-protocol/src/lib.rs) line
31), the existing constants; the first body byte is the tag; a string field is UTF-8 and extends to the end
of the body.

| Dir | Tag | Body | Meaning |
|---|---|---|---|
| to child | 0x01 OPEN | `profile u16, source_length u64, library_path` | Start; child binds PDFium and opens the document through a `Read + Seek` adapter. A non-UTF-8 package path is `EXTRACTOR_UNAVAILABLE` in the parent, never sent |
| to child | 0x02 DATA | `offset u64, bytes` | Answer to a NEED; short only at EOF. The child splits a PDFium read larger than one frame's body into several NEEDs |
| to child | 0x03 CANCEL | — | Stop; child exits |
| from child | 0x10 NEED | `offset u64, length u32` | PDFium reads a range of the source (the parent reads it with W3b's `read_object_range`, [specified](../search-source/search-revision-store/FUNCTIONS.md#w3b-api) in the object-store recipe; before W3b lands, the parent reads the whole Source once with today's `read_object` ([lib.rs](../search-source/search-revision-store/src/lib.rs) line 163) and serves NEEDs from that verified buffer, and whichever of W3b and W7 lands second switches it; a bounded byte-sized LRU of verified source segments keyed by Source ObjectRef + segment offset backs it; eviction only causes a re-read) |
| from child | 0x11 PAGE_BEGIN | `page_number u32` | |
| from child | 0x12 TEXT | `bytes` (UTF-8 chunk, default 64 KiB, split at scalar boundaries) | Page text |
| from child | 0x13 PAGE_END | `state u8` (0 text, 1 no text, 2 load failed, 3 text failed) | |
| from child | 0x14 META | `field u16, state u8, occurrence u32, value` | One METADATA value |
| from child | 0x15 DONE | `page_count u32` | |
| from child | 0x1F FAIL | `cause u16` | Whole-source cause: 6, 7 or 13 |

| PAGE_END `state` | PAGE record `state` | PAGE_GAP written | Cause |
|---|---|---|---|
| 0 text | 0 | none | — |
| 1 no text (zero characters from `text.chars()`) | 1 | yes | 8 `PDF_PAGE_NO_TEXT` |
| 2 load failed (loading the page failed) | 1 | yes | 9 `PDF_PAGE_LOAD_FAILED` |
| 3 text failed (`page.text()` failed) | 1 | yes | 10 `PDF_PAGE_TEXT_FAILED` |

The parent appends TEXT chunks to the Prepared writer as they arrive, inserts the separator, builds PAGE/PAGE_GAP/
METADATA records, and inserts the `running` row before spawning ([isolation](#native-producer-isolation)). EOF or
exit without DONE or FAIL is `PRODUCER_CRASHED`. If no frame arrives for `[extraction] idle_ms` (default 120000;
0 disables), the parent kills the child and records `PRODUCER_STALLED`. This is a liveness default, not a size or
lifetime limit: a child that keeps sending frames runs as long as it needs. The operation's own deadline or cancel
sends CANCEL, waits up to the existing cleanup allowance, kills, and leaves the previous outcome (no strike). The
child holds no Prepared state.

<a id="producer-code-locations"></a>
## Code locations

Every producer goes into an existing workspace member. The policy directory `search-code-enricher` has no
`Cargo.toml` and gets none. Pure producers (text in, records out, no I/O) live in `search-unitizer`, beside the
codec. Anything that spawns a process, opens a repository or loads a native runtime lives in the daemon.

| Program | Module (new unless it exists) | Dependencies it adds (caret requirements, no pins) |
|---|---|---|
| Codec 2 (all) | `crates/search-prep/search-unitizer/src/prepared/codec2.rs`, beside the existing `encode.rs`/`decode.rs`; the v1 decoder stays | — |
| W6, W12a | `search-unitizer/src/structure/markdown.rs` (headings, links, anchors, `eliot-citations`) | `pulldown-cmark` in `search-unitizer` |
| W9, W10 own relations | `search-unitizer/src/structure/rust_tags.rs` (outline, owner capture, `@reference.*`) | `tree-sitter`, `tree-sitter-rust`, `streaming-iterator` in `search-unitizer` |
| W10 graph facts | `search-unitizer/src/structure/graph_facts.rs`: rows plus retained text in, anchored RELATION records out (pure) | — |
| W10 graph client | `bins/eliot-searchd/src/code_graph.rs`: spawn, MCP calls, paging; hands rows to `graph_facts` | `rmcp` with `client` and `transport-async-rw` in `eliot-searchd` |
| W11 acquisition | `bins/eliot-searchd/src/history.rs`: gix reading, canonical records, tips | `gix` in `eliot-searchd` (features in the [history recipe](../search-source/README.md#history-acquisition)) |
| W11 record producer | `search-unitizer/src/structure/commit_record.rs`: path lines to RELATION kind 7 (pure) | — |
| W7 | `bins/eliot-searchd/src/pdf_extract.rs`: the `--extract-pdf` child loop and the parent driver | `pdfium-render` in `eliot-searchd` |
| W5 | `bins/eliot-searchd/src/embedding.rs` ([offline check](#w5-offline-load-check)) | `fastembed`, `tokenizers`, `ort` in `eliot-searchd` |
| W2, W5, W7 | `bins/eliot-searchd/src/components.rs`: the `components.json` reader ([who adds it](../../integrations/eliot-search/README.md#package-components)) | — |
| W7, W10 | `bins/eliot-searchd/src/owned_child.rs`: `pub(crate) fn owned_command(executable: &Path, args: &[OsString]) -> tokio::process::Command` | `tokio` feature `process` in `eliot-searchd` |

`owned_command` mirrors the private helper of the same name in
[search-provider-client child.rs](../search-provider-client/src/child.rs) (line 366): piped stdin and stdout,
`kill_on_drop(true)`, no other inherited handle. Unlike that helper it sets stderr to null and has no Ctrl-C process
group. The daemon does not depend on `search-provider-client`, and that crate's helper stays private.
`structure.rs` declares the `structure` modules; `prepared_source.rs` calls them through the codec 2 writer.

<a id="existing-code-disposition"></a>
<a id="boundaries"></a>
<a id="structure-and-reuse"></a>
## Read by change

| Change | Single rule owner |
|---|---|
| Retained read, transform, reuse, current outcome or retry | [Materializer](search-materializer/FUNCTIONS.md) |
| Unit ranges, representation storage or conditional occurrence matching | [Unitizer](search-unitizer/FUNCTIONS.md) |
| Rust definition ranges, owner capture and code relations | [Code enricher](search-code-enricher/FUNCTIONS.md) |
| Actual retrieval-text composition | [Lexical](../search-lexical/FUNCTIONS.md#retrieval-text-no-alias-inflation) |
| Bounded upload pages and matching evidence | [Projection](../search-index-qdrant/search-projection-planner/FUNCTIONS.md) |
| Immutable file I/O | [Object store](../search-source/search-revision-store/FUNCTIONS.md) |

<a id="removal-target"></a>
<a id="verification"></a>
## Removal and checks

Move actual consumers, then remove duplicate writers, adjacent parser replay and nested legacy manifests. Do not first
migrate every v3/v4/v5 format or construct optional enrichment. Keep the preparation result small; packages may
become private modules. Use minimal changed-owner/consumer check/Clippy after code and the owner's later behavior
cases. The old implementations and their earlier inspections are not a working-product claim.
