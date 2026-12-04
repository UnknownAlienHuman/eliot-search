# Preparation — one retained input, one reusable result

<a id="preparation--one-derived-product-one-structural-unitset"></a>

Preparation produces source-backed text and ranges. It owns no object store, Qdrant effect or query session.
[Delivery order](../../docs/implementation/README.md#delivery-sequence) selects what to implement now.

## Connected baseline

```text
retained segmented ObjectRef → verified streaming UTF-8 transform/unitization
→ paged Prepared v2 segments + descriptor pages → shared object writer → guarded current outcome → publication
```

The shipped P1 implementation still materializes one owned `Vec`/`String`; W3 replaces that buffer path with the
streaming route above and preserves one transformation pass. Start Stage 2 with explicitly selected UTF-8 text/code
and unchanged text. Line-preferred ranges are sufficient; an AST, structural manifest, tokenizer/model or
old/new occurrence matcher is not a prerequisite. Other formats join when their actual retained-input →
preparation → evidence path is connected. Do not claim support from the presence of a parser alone.

## First structural producer

The first guide-to-evidence outcome needs Markdown headings/sections and explicit links in the existing
preparation owner, connected to the direct reader and scoped path resolver. The
[inspected pulldown-cmark 0.13.6 donor](../../docs/audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#markdown-offset-iterator-released-fix-not-yet-adopted)
provides pull events with source byte ranges ([upstream Parser API](https://docs.rs/pulldown-cmark/0.13.6/pulldown_cmark/struct.Parser.html)); it is not currently installed.

Current PreparedUtf8 v1 stores text and unit ranges, and its decoder rejects trailing bytes. Add structure through
an explicit artifact-version change in the existing unitizer/codec, preserving old text reads. Old artifacts have
unavailable structure until the selected source is upgraded and prepared again; ordinary Index currently reuses
its matching Ready outcome. A codec change alone will not regenerate it.

Add one structural-profile field to the existing PreparationSettings: 0 means no structure/legacy, and 1 selects
the first Markdown producer profile. That profile versions the donor/options and stored-record semantics;
utf8_version and line_unitizer_version keep their existing meanings. Bind the field in Prepared v2 and the existing
current-preparation row codec; decode old rows/artifacts as profile 0. Move readers, reuse checks and the fixed
settings encoding in [object_marks.rs](../search-control-redb/src/object_marks.rs) with that compatible codec
change, without a new CONTROL table or root migration framework.

Extend the existing [prepare-source route](../../bins/eliot-searchd/src/prepared_source.rs) with explicit
structural-profile selection. The [settings owner](../search-control-redb/src/current_preparation.rs) updates under
its existing revision/CAS guard, then the normal preparation path regenerates from retained Source because the old
outcome no longer matches. Repeating the same input/profile reuses it. Ordinary Index/ensure-settings preserves
existing settings; no hidden upgrade or query-time parse. The existing materializer/current-preparation owners
install the new outcome, and normal publication exposes it. Old exact refs read their old artifacts while retained.

Parse the exact retained UTF-8 once per input/profile. Keep heading level, normalized display label, source range,
parent and section range in the Prepared structure; keep link use-site ranges with parsed destinations. A display
label is a navigation name, not a body quotation, even when it maps to a source range. Reference-style links also
retain the definition span from the donor's `reference_definitions` map. A parsed destination may be
unescaped/normalized and is not its raw spelling; its
definition can be outside the use-site range. A heading event spans the heading, not its whole section:
derive the section end from the next same-or-shallower heading or EOF. Keep code fences, Unicode, duplicate
headings and reference-style links correct through the donor, not regex-based Markdown parsing. Include an enclosing
paragraph range where the orientation consumer needs a link's authored reading cue. Titles/labels help selection;
actual purpose and why-to-read passages come through the same verified text reader. These records refer to the
source text; do not store a body copy per node, extract intent with a model or serialize a complete AST.

Do not charge records or encoded outline bytes against an input-derived maximum. Walk the donor's event stream,
hold only the heading stack and one not-yet-closed section boundary needed for parent/end calculation, and append
descriptor pages to the existing Prepared writer. A paged output writer bounds active memory without truncating
the indexable outline. `pulldown-cmark` exposes an offset event iterator but takes the source `&str`; this route
still holds the complete Markdown text materialization plus parser/reference-definition state. It avoids a full
AST and an all-record `Vec`, but it is not O(1) memory in file size. If the actual parser/materialization/writer
fails, record the exact incomplete structural coverage and failure position/cause; keep the plain-text source and
name card searchable. Never publish a partial outline with `complete=true` or turn a numeric record/byte
threshold into `input-limit`.

Inspect exposes the outline and refs; a requested orientation can also read relevant authored cues. Read uses
the same ranges; Follow resolves a local path/fragment in the selected view, preserving unresolved/external
targets. Re-resolve destinations against that view even when the origin is unchanged. Generated heading slugs and
HTML anchors need a declared supported dialect/producer; a parser-provided heading ID is not automatically a GitHub anchor. Do not fetch linked
URLs or execute document code. A source link is evidence of a reference, not of agreement or factual support.

Place reusable structure alongside the same prepared input/profile and use CONTROL indexes only for actual
catalogue or reverse-link lookups. Storage stays with existing owners; format changes preserve retained originals
and old readable evidence. Ordinary UTF-8 reads/search do not depend on structural success. The
[first Rust outline](search-code-enricher/FUNCTIONS.md) selects Tree-sitter and the Rust grammar's maintained tags
query for named definition ranges. Precise references later consume a language indexer's data with
revision/configuration and coverage. No generic parser registry, graph database or language-server farm is required.

Prepared owns content-derived labels and structure once. W4's bounded Qdrant `name_text` and vectors are rebuildable
search projections; CONTROL binds a name point to its origin rather than copying Prepared headings, symbols, titles
or authors into catalogue pages. A catalogue field such as a basename remains catalogue-owned. A normalized label
does not become a body quote: only an exact Prepared structure range is a Read location.

## Reuse without merging sources

Key reusable transformation products by the exact retained input-content digest and every output-affecting
profile: format/transform and parser or grammar versions, tokenizer and chunk-boundary rules, Unicode/line
policy, model revision/checksum, query/passage prefixes, pooling, normalization, token limit, quantization and
artifact codec. Cache body text, unit descriptors, relative structure ranges and relative passage-vector ranges
as content-derived outputs. A cached range is relative to the cached representation/unit; apply it through the
current source's Prepared binding before exposing an absolute citation.

Keep source provenance in separate binding rows: `SourceNamespaceId`, `SourceId`, source revision/ObjectRef,
registration revision, Prepared ObjectRef/settings, current membership paths/classes and source-specific status.
Two registered roots with identical bytes may reuse a transformation/vector computation but remain distinct source
bindings, memberships and citations. A source path, class or failure state is not a body-cache key or a reason to
reuse another source's binding. Content-extracted title/authors and structural display labels stay in the reusable
Prepared result; each source binds its own exact Prepared object/profile and membership. Do not copy those strings
into CONTROL. The versioned source row supplies catalogue-owned fields and status, including when no Prepared body
exists.

## W5 semantic passage preparation

Use the pinned `intfloat/multilingual-e5-small` files, tokenizer and checksum from the selected profile. The
[model card](https://huggingface.co/intfloat/multilingual-e5-small) specifies the asymmetric `passage: ` and
`query: ` prefixes, attention-mask-aware mean pooling and L2 normalization, and truncation at 512 input tokens.
Never rely on truncation: count the prefix and special tokens in the same tokenizer budget, prefer line
boundaries, and split an overlong line at a token-safe UTF-8 boundary so its tail is indexed too. Persist each
passage's exact half-open UTF-8 range relative to its unit text. Apply this same bounded preparation to W4 name
units, each from one exact origin: a catalogue metadata field and revision, or a Prepared metadata/structure field
and record. A name-vector winning range stays in that origin's coordinate domain and yields navigation, not a
synthetic body quotation; a Prepared structure record may also carry its exact source-text range. Do not join
unrelated fields without explicit boundaries. Lexical name-unit partitions are independent of model windows;
replacing an embedding model never silently rechunks the BM25 projection. Keep name/body vector coverage separate.

Byte coverage across query/source windows does not establish whole-input semantic equivalence; a relationship
spanning boundaries can be missed. Keep boundary/overlap policy in the producer profile and assess cross-boundary
agent tasks before selecting overlap, accounting for duplicate vector work.

With fastembed 7.8.0's user-defined ONNX route, make pooling explicit for the selected graph: use
`Pooling::Mean` only when the ONNX output is token-level, with the attention mask, and do not pool a graph that
already returns pooled vectors. `UserDefinedEmbeddingModel::new` initializes `pooling` to `None`; do not assume
the built-in E5 model defaults apply to this custom path ([FastEmbed user-model source](https://docs.rs/fastembed/7.8.0/src/fastembed/text_embedding/init.rs.html),
[pooling API](https://docs.rs/fastembed/7.8.0/fastembed/pooling/enum.Pooling.html)). Explicitly verify that
produced vectors are finite and unit-normalized before publication. Store full-precision vectors and relative
passage ranges in the content-derived cache; the Qdrant int8 copy is only for nominations, not excerpt selection.

One persistent root/background worker owns the loaded FastEmbed runtime for corpus embedding; a persistent query
worker may reuse its model for query encoding. Do not spawn/load the model once per Search request child. A truly
one-shot process pays its real cold model load and reports that latency; it is not evidence of warm cross-process
reuse. The W8 worker coalesces identical content/profile work and yields to interactive reads/search.

Give each immutable model/tokenizer/pooling/chunking/normalization profile a distinct named-vector slot. Stage 2's
vectorless Qdrant collection has `VectorsConfig::Multi(empty)`: W5 registers its first `passages` slot, and each
later profile adds its own slot through Qdrant 1.20 `create_vector_name` / `CreateVectorNameRequest` with
`DenseVectorCreationConfig`. The [bridge recipe](../search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#w5-named-vector-slots)
owns the exact schema, quantization, readback and uncertain-effect steps. Registering a compatible slot is the
selected additive schema extension; it does not require rebuilding the text projection or copying the collection.
An incompatible physical schema/resource profile or format still uses a fresh generation. The current generation's
slot must never mix outputs from two models with matching dimensions, and old readers continue to select their
recorded slot while tolerating other compatible slots.

Do not select a new profile through a guarded transition from `g` to the next reserved unused sequence `h > g`
until its named slot's schema, declared dimensions/distance (384/Cosine for the selected E5 profile), MaxSim multivector comparator, int8 scalar quantization, explicit HNSW/resource settings and exact
Qdrant readback are settled through the existing publication/CONTROL pending-effect path. `update_vectors` writes
point values only; embedding can continue after selection and missing values stay visible as partial coverage.
Keep the prior selected profile usable during staging. Retain each old slot and its model artifacts until no current,
pending or pinned PublishedView/window can query that profile. Reuse vectors by exact embedding input and profile
while retaining every source's separate Prepared/source binding.

## W7 PDF extraction memory and coordinates

The versioned Prepared codec retains document metadata as well as extracted body text: title, author entries,
abstract and bibliography fields have a paged field directory and exact UTF-8 field ranges. Reuse an exact
retained range when the value is verbatim; otherwise append the producer's normalized value once to paged
Prepared metadata. The field's coordinates stay distinct from body/page coordinates, with an optional genuine
source/page mapping. Record missing/unsupported metadata explicitly. Name projection reads these retained fields;
CONTROL stores only the source/Prepared binding. Never build a whole author/bibliography Vec or put transient
extractor strings directly into Qdrant without a retained origin. This codec extension lands with the producer;
current Prepared v1 does not already supply these fields.

Read the retained segmented source through a `Read + Seek` adapter and use
[`Pdfium::load_pdf_from_reader`](https://docs.rs/pdfium-render/0.9.6/pdfium_render/pdfium/struct.Pdfium.html).
pdfium-render requires `Read + Seek` and documents that PDFium loads only portions it needs; this avoids an extra
whole-PDF `Vec`. Back the adapter with a bounded, byte-sized LRU of verified immutable source segments: a cache
miss reads through `read_object_range`, while repeated small reads/seeks within a cached segment reuse its
already-verified bytes. Key cached segments by the complete Source ObjectRef and segment offset; eviction only
causes a later re-read/reverification. The cache bounds the working set, not the PDF size.

Iterate pages and their `PdfPageTextChars` (`iter()` is available) and append characters to the segmented Prepared
writer as they are decoded. Put an explicit synthetic form-feed separator between adjacent page outputs. Save
each page's exact output range excluding that separator; the separator is a hard search boundary and is never
page evidence, quoted text, or part of a page citation. Do not let an exact hit or retrieval passage bridge the
boundary. Do not call `PdfPageText::all()` or keep a second full extracted document string. The page text
collection and PDFium's document/page state still consume memory proportional to the page and parser data;
segmentation does not make PDFium O(1) in file or page size. Record that actual profile and allow real memory/I/O
failures to leave extraction incomplete without imposing a PDF/page-size ceiling.

Save each page's exact output range and page number; preserve character positions/geometry where available.
PDFium defines `all()` in PDF content order and warns that complex layouts may differ from visual reading order
([page text API](https://docs.rs/pdfium-render/0.9.6/pdfium_render/prelude/struct.PdfPageText.html)). Do not claim
verified column/table/equation order from page text alone. An empty text collection means a page-level no-text
layer gap; page load, Unicode-map and extraction failures retain their exact page and cause while other pages
remain searchable. Never convert a missing page into an empty successful page. OCR and visual layout analysis are
later producers.

<a id="existing-code-disposition"></a>
<a id="boundaries"></a>
<a id="structure-and-reuse"></a>
## Read by change

| Change | Single rule owner |
|---|---|
| Retained read, transform, reuse, current outcome or retry | [Materializer](search-materializer/FUNCTIONS.md) |
| Unit ranges, representation storage or conditional occurrence matching | [Unitizer](search-unitizer/FUNCTIONS.md) |
| First Rust definition ranges and syntax coverage | [Code outline](search-code-enricher/FUNCTIONS.md) |
| Actual retrieval-text composition | [Lexical](../search-lexical/FUNCTIONS.md#retrieval-text-no-alias-inflation) |
| Bounded upload pages and matching evidence | [Projection](../search-index-qdrant/search-projection-planner/FUNCTIONS.md) |
| Immutable file I/O | [Object store](../search-source/search-revision-store/FUNCTIONS.md) |

<a id="removal-target"></a>
<a id="verification"></a>
## Removal and checks

Move actual consumers, then remove duplicate writers, adjacent parser replay and nested legacy manifests.
Do not first migrate every v3/v4/v5 format or construct optional enrichment. Keep the preparation result small;
packages may become private modules. Use minimal changed-owner/consumer check/Clippy after code and the owner's
later behavior cases. The old implementations and their earlier inspections are not a working-product claim.
