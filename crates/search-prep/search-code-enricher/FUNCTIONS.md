# Rust outline from retained source

<a id="optional-source-outline"></a>

The unused heuristic parser package remains removed. This policy describes the code slice after the
[Markdown route](../README.md#first-structural-producer), not a delivered handler or a crate to restore.
Put the producer beside the existing preparation/codec consumer and expose its saved locations through
[Inspect and Read](../../search-query/README.md#from-a-fragment-to-its-reading-context).

## Selected donor

Use tree-sitter and tree-sitter-rust (at least the inspected 0.27.2 and 0.24.2): the maintained parser and the grammar's bundled TAGS_QUERY.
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
3. Select `structural_profile` 2 (the settings field, [codec](../README.md#settings-fields)); never reinterpret
   Markdown profile 1. The profile is the bundled TAGS_QUERY plus the ELIOT owner query below, embedded as one
   constant string; its identity is that string's BLAKE3 plus the resolved crate versions, written into a
   PRODUCER_RUN record (`producer` 3, `detail` `tree-sitter-rust <version>; query <blake3>`). Changing the query
   text means a new profile id; a crate upgrade alone keeps the id and the record states what actually ran.
   Unchanged input/profile reuses saved work. Store OUTLINE records (type 7), not bodies or the tree. Inspect emits
   names/ranges and complete Read arguments.

The bundled query covers named functions/methods, types, traits, modules and macros, not every Rust declaration. It
supplies no signature, documentation or impl-parent field. Repeated names stay separate by exact location.

<a id="owner-capture"></a>
**Owner capture (W9).** A method gets its owning `impl` type through a custom capture added to the profile; the
bundled query is not edited. Sketch (the grammar's `impl_item` has `trait`, `type` and `body` fields; verify the
field names and optional-field quantifier against the resolved grammar in the first test, splitting into one
pattern with and one without `trait:` if needed):

```scheme
(impl_item
  trait: (_)? @owner.trait
  type: (_) @owner.type
  body: (declaration_list
    (function_item name: (identifier) @name) @definition.method))
```

Pair each match with the bundled query's capture of the same `function_item` node by the definition range; the
merged OUTLINE record keeps both observed roles and gains `owner_type_start/end` (the `type` node, so `Foo<T>` or a
path stays as written) and `owner_trait_start/end` (NONE for an inherent impl). The owner text is read from the
representation at Inspect time, never stored. `parent` stays the lexically enclosing definition record. A method in
a trait definition has no `impl` owner (its `parent` is the trait). Nested/macro-generated impls are only as
visible as the syntax tree shows.
Add further narrow captures only when a task needs missing context; do not promise a full outline from tags.

## Coverage and failures

The outline consumes definitions. The query also has reference.call/implementation captures; [W10](#w10-code-relations) stores them as name-resolved relations, and they do
not resolve symbol identity. Do not expose them as precise callers. Syntax parsing neither evaluates cfg nor
expands macros; inactive alternatives, external module contents and dynamic dispatch need separate interpretation.
Relations beyond name-level references come only from the optional graph import below, bound by revision.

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

<a id="w10-code-relations"></a>
## W10 code relations

No SCIP and no compiler, build script or language server runs on a source (no-execute input). Two producers write
RELATION records (type 8, [codec 2](../README.md#prepared-codec-2)) into the file's Prepared artifact; selection is
`structural_profile` 2 for the first and `relation_profile` 1 for the second. Both stay name-level or graph-level
facts: they never claim compiler resolution.

**1. Own tags references (`name_resolved`).** The same tree/query pass as the outline also reads the bundled tags
query's `@reference.call`, `@reference.implementation`, `@reference.class` (and other `@reference.*`) captures where
the language provides them, paired with their `@name`. Each capture writes one RELATION: `kind` from the capture
(call 1, implementation 2, class/type reference 3), `origin` = the captured use-site byte range, `target_name` =
the name range (TextRef domain 1), `coverage` 1, `producer` 1. Together with W9's definitions Follow can offer
"definitions with this name" for a use site; several same-name definitions stay separate candidates. A name match
is not symbol identity (no cfg evaluation, macro expansion, shadowing or dynamic dispatch).

**2. Optional import from the user's codebase-memory-mcp graph (`graph_resolved` / `unbound`).** Configuration
(settings, owner [search-config](../../search-config/FUNCTIONS.md)): `[relations.graph] executable = "<path>"`,
`project = "<name>"`. Absent = producer unavailable: GAP cause `PRODUCER_UNAVAILABLE`, stated, not an error. ELIOT is
a read-only MCP client over an owned stdio child of that executable, used during preparation only: never at query
time, and it never calls `index_repository`, `ingest_traces`, `manage_adr` or any other write tool. It pages
`query_graph` (read-only Cypher; `next_cursor` paging, no row cap) for `DEFINES`, `CALLS`, `IMPORTS` and
`IMPLEMENTS` edges of the preparing file. Available node properties: `name`, `qualified_name`, `file_path`,
`start_line`, `end_line`; File nodes have `last_modified` (no content hash); CALLS edges carry `callee`,
`confidence`, `strategy`, `line`, `candidates`.

Binding: a file's graph facts attach to a retained revision only when (a) `file_path` resolves inside the
collection root to this source's membership path and (b) ELIOT's own capture observation of that file recorded the
same `last_modified` as the graph's File node. Otherwise write the facts as `unbound` RELATION records keeping the
graph's lines (`origin_line_*`, `origin_*` NONE) and never present them as exact. The graph's `last_modified`
is stored in PRODUCER_RUN (`observed_modified_ms`) with the project name in `detail`.

Mapping to a record: `kind` from the edge type (CALLS 1, IMPLEMENTS 2, IMPORTS 4, DEFINES 5), `coverage` 2 when
bound, `producer` 2, `confidence` per mille from the edge, `strategy` text into aux, `candidates` as given,
`target_qualified`/`target_path`/`target_line_*` from the target node (a target in another file resolves through that
file's own retained revision at Follow time, never here).

Coordinates: a line range converts to bytes through the retained text with the unitizer's line rule (LF, CR, CRLF
terminate lines; line numbers are as reported, validated against the actual line count; a line beyond the end is
`unbound`). Origin of a range = first byte of `start_line` to the end of `end_line` excluding its terminator. For a
CALLS edge with one `line`, narrow to the one occurrence of the short callee name in that line when exactly one
exists, else keep the whole line. A range that splits a UTF-8 scalar cannot become an exact Read citation: keep it
`unbound` with its original coordinates and cause.

Coverage labels shown with every result: `name_resolved`, `graph_resolved` (with strategy/confidence), `unbound`.
An empty result never proves no usage. Qdrant projection: each RELATION becomes a `relation` point whose text is
the target name (see [lexical](../../search-lexical/FUNCTIONS.md#physical-text-index-profile-v1)); results read the
record, not the point text. Check with a fixture graph where `last_modified` matches and mismatches, and with a
missing executable.
