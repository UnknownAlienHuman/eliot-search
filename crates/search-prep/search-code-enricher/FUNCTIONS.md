# Rust outline from retained source

<a id="optional-source-outline"></a>

The unused heuristic parser package remains removed. This policy describes the code slice after the
[Markdown route](../README.md#first-structural-producer), not a delivered handler or a crate to restore.
Put the producer beside the existing preparation/codec consumer and expose its saved locations through
[Inspect and Read](../../search-query/README.md#from-a-fragment-to-its-reading-context).

## Selected donor

Use tree-sitter 0.27.2 and tree-sitter-rust 0.24.2: the maintained parser and the grammar's bundled TAGS_QUERY.
Their [pinned source and API evidence](../../../docs/audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#rust-outline-donor)
were inspected; dependencies are not installed and compatibility/runtime checks have not run in ELIOT.

1. Set Parser's language from tree_sitter_rust::LANGUAGE and use `Parser::parse_with_options` with a callback
   reading UTF-8 slices from the retained segmented Prepared reader. Tree-sitter 0.27.2 supports chunked input
   callbacks, so the parser need not materialize a second whole-file byte buffer
   ([official Parser API](https://docs.rs/tree-sitter/0.27.2/tree_sitter/struct.Parser.html)). The parser still
   builds a syntax tree for the complete file: peak memory includes that tree, parser state, current input slice
   and query state, and therefore grows with actual syntax complexity/file size. Do not claim Tree-sitter or
   segmentation makes parsing O(1). Compile Query from TAGS_QUERY and use `QueryCursor::matches_with_options`
   over that tree. Read captured name bytes by their exact range; do not retain a whole-source `String` merely to
   make an outline record. ParseOptions and QueryCursorOptions progress callbacks check the original deadline and
   cancellation directly; no tree-sitter-tags cancellation bridge, parser subprocess or AST classifier is selected.
   The Rust `parse_with_options` closure receives `usize`, but Tree-sitter's underlying input byte index and
   syntax-node byte ranges are `u32` in the selected API, as shown in the
   [pinned C API header](https://github.com/tree-sitter/tree-sitter/blob/3fb7be49145acfb07e33b61ed5689e2b6771b2e9/lib/include/tree_sitter/api.h).
   Before parsing, check that the prepared UTF-8 byte length is representable by those node offsets. If it is not,
   report an unavailable Rust outline with the offset-range cause; do not let offsets wrap or call the emitted
   structure complete. Keep the entire retained text readable and searchable through the
   ordinary Prepared path. This is a structure-coordinate boundary, not a source-size refusal. A complete
   outline beyond it requires a parser whose public coordinates represent the input range.
2. Pair the @name capture with @definition.* in each query match. Save the donor role, name byte range and full
   definition byte range. These are absolute half-open UTF-8 coordinates in the prepared text, independent of
   retrieval-unit boundaries. Collapse duplicate captures of the same definition/name ranges while retaining
   their observed roles; the Rust query can capture a method as both method and function.
3. Reuse the structural-profile setting/artifact upgrade and explicit re-preparation route from the Markdown
   slice. Select a distinct Rust profile; never reinterpret Markdown profile 1. It identifies the parser,
   grammar/query and record semantics; unchanged input/profile reuses saved work. Store descriptors, not full
   bodies or the tree. Inspect emits names/ranges and complete Read arguments.

The bundled query covers named functions/methods, types, traits, modules and macros, not every Rust declaration.
It supplies no signature, documentation or impl-parent field. Containment can show an enclosing recorded definition
where one exists; it cannot invent a qualified impl owner. Repeated names stay separate by exact location.
Add a narrow grammar capture only when a task needs the missing context; do not promise a full outline from tags.

## Coverage and failures

The first outline consumes definitions. The query also has reference.call/implementation captures, but they do
not resolve symbol identity. Do not expose them as precise callers. Syntax parsing neither evaluates cfg nor
expands macros; inactive alternatives, external module contents and dynamic dispatch need separate interpretation.
Precise relations require a real language-index producer with retained revision/configuration binding.

Keep root_node().has_error() visible as incomplete syntax coverage. Deadline/cancellation remains an operation
failure even if the query already yielded records; check again after iteration and during projection. Do not add
an ELIOT match/record/encoded-byte cap. Inspect Tree-sitter's `did_exceed_match_limit` even when the caller did not
set an override: an upstream default is not proof of complete coverage. Report actual parser/query pressure as
incomplete execution, never successful empty structure or a supported-source size exclusion. Stream capture descriptors into
Prepared pages rather than collecting a whole outline `Vec`. A real parser/query/storage failure records exact
incomplete structure and its last reached byte/cause; ordinary text and the source card remain searchable. A
partial descriptor page never claims complete syntax coverage. Preserve plain text under the
[preparation failure rules](../README.md#first-structural-producer).

Callbacks are cooperative; upstream reports delayed checks on pathological trees. Do not claim hard interruption
latency from API inspection. Qualify the selected Rust grammar/input range before promising interactive cost.
Check Unicode coordinates, duplicate methods, nested definitions, error recovery, cfg/macro coverage, interruption
and direct reading of emitted ranges through the real consumer. No compiler, repository build, LSP farm, general
graph or persisted AST is needed for this slice.

The selected storage route is resource-bounded between pages, not size-independent: Tree-sitter retains its
complete syntax tree, so deeply nested or enormous inputs may genuinely exhaust memory or exceed the caller's
time budget. Preserve that actual failure and incomplete coverage. Never replace it with a record-count or
encoded-byte ceiling or claim that the parser can always finish.

## SCIP relation import

SCIP is a useful language-index interchange for definitions/references, but its `Document` does not carry a
source-content digest and its optional text is not expected to be present by default. Its official schema gives
`Index.metadata.project_root`, `Document.relative_path`, optional `Document.text` and a per-document
`position_encoding` ([SCIP reference](https://github.com/scip-code/scip/blob/main/docs/scip.md#document),
[protocol schema](https://github.com/scip-code/scip/blob/main/scip.proto)). A path match alone cannot prove that
an indexer's ranges apply to the currently retained source.

Bind each document by an indexer-produced sidecar manifest, or exact embedded `Document.text`. The versioned
manifest binds the project root, index digest, producer/version/configuration and each canonical relative path
to the flat BLAKE3 digest of the complete input bytes used when indexing. Resolve that path inside the selected
SourceNamespace's registered root and compare with a streaming digest of the exact retained bytes. Do not compare
a flat external digest directly with a v2 ObjectRef's Merkle-root digest. As the alternative, compare complete
embedded `Document.text` bytes with those same retained bytes under the index's root/path binding. If neither
route establishes the binding, keep relations stale/unbound and preserve text/name navigation; never attach a
stale occurrence merely because today's path matches. Store imported records with producer/index/config identity
and the resulting source revision binding; update them when that input/profile changes.

Convert every SCIP range with its enclosing document's `position_encoding`, not by adding character counts to a
UTF-8 byte offset. UTF-8 offsets map to bytes; UTF-16 offsets count code units (a supplementary scalar consumes
two); UTF-32 offsets count Unicode scalar values. Resolve each line/character endpoint against the exact retained
line bytes, validate boundaries and produce a half-open Prepared UTF-8 range. `UnspecifiedPositionEncoding`,
out-of-line offsets or a range splitting a scalar cannot become an exact Read citation; keep the relation visibly
approximate/unavailable with its original coordinates and cause.
