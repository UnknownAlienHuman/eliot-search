# Rust outline from retained source

<a id="optional-source-outline"></a>

The unused heuristic parser package remains removed. This policy describes the code slice after the
[Markdown route](../README.md#first-structural-producer), not a delivered handler or a crate to restore.
The producers go into existing workspace members, never into this directory (no `Cargo.toml` here):
`search-unitizer/src/structure/rust_tags.rs` and `graph_facts.rs`, and the daemon's `code_graph.rs`, as the
[code locations](../README.md#producer-code-locations) table lists. Expose saved locations through
[Inspect and Read](../../search-query/README.md#from-a-fragment-to-its-reading-context).

## Selected donor

Use tree-sitter and tree-sitter-rust (at least 0.27.2 and 0.24.2): the maintained parser and the grammar's bundled TAGS_QUERY.
Their [source and API evidence](../../../docs/audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#rust-outline-donor)
were inspected. Executed on 2026-12-07 in a scratch crate on Windows x64 MSVC (not yet in ELIOT): both crates build;
`Query::new(&tree_sitter_rust::LANGUAGE.into(), TAGS_QUERY)` compiles with captures `name`, `definition.class`,
`definition.method`, `definition.function`, `definition.interface`, `definition.module`, `definition.macro`,
`reference.call`, `reference.implementation` (Rust has no `reference.class`); `QueryCursor::matches` returns a
`streaming_iterator::StreamingIterator` (add `streaming-iterator`) and `QueryMatch::captures()` is a method. On
`layout.rs` at `7ac7bd2e` it yields `definition.function choose_end` at line 85 and `reference.call choose_end` at
line 50 (S10).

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
bundled query is not edited. The query below compiles as written against tree-sitter-rust 0.24.2 (executed
2026-12-07); on `dto.rs` at `7ac7bd2e` it gives each of the 24 `validate` methods its impl type, the one at line 361
`ObjectRefDto` (S13):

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
representation at Inspect time, never stored. Role bits (the codec's OUTLINE `roles`, and the role names Inspect
shows): `definition.function` bit 0 `function`, `definition.method` bit 1 `method`, `definition.class` bit 2 `class`
(Rust: struct, enum, union and type alias), `definition.interface` bit 3 `interface` (Rust: trait),
`definition.module` bit 4 `module`, `definition.macro` bit 5 `macro`, `definition.type` bit 6 `type` (grammars whose
query captures it; Rust's bundled query has none), any other `@definition.*` capture bit 15 `other`; bits 7–14 stay
zero. An inherent `impl Foo` is a `reference.implementation` whose name is the type itself. `parent` stays the lexically enclosing definition record. A method in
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
query's `@reference.*` captures (Rust: `reference.call`, `reference.implementation`; a later grammar's
`reference.class` maps to kind 3), paired with their `@name`. Each capture writes one RELATION: `kind` from the
capture (call 1, implementation 2, class/type reference 3), `origin` = the captured `@reference.*` node range,
`target_name` = the `@name` range (TextRef domain 1), `coverage` 1, `producer` 3. Together with W9's definitions Follow can offer
"definitions with this name" for a use site; several same-name definitions stay separate candidates. A name match
is not symbol identity (no cfg evaluation, macro expansion, shadowing or dynamic dispatch).

**2. Optional import from the user's codebase-memory-mcp graph (`graph_resolved` / `unbound`).** Configuration
(settings, owner [search-config](../../search-config/FUNCTIONS.md)): `[relations.graph] executable = "<path>"`,
`project = "<name>"`. Absent = producer unavailable: GAP cause `PRODUCER_UNAVAILABLE`, stated, not an error. Facts
below were checked on 2026-12-07 against codebase-memory-mcp 0.9.0 (`cli get_graph_schema`/`cli query_graph` on an
existing index); a later release that changes them is a recipe change.

**Client** (`bins/eliot-searchd/src/code_graph.rs`, [code locations](../README.md#producer-code-locations)). The
daemon spawns the configured executable with no arguments through `owned_child::owned_command` (stdin and stdout
piped, stderr null, `kill_on_drop(true)`), environment inherited (the tool finds its own index cache). It speaks MCP through the workspace's `rmcp` dependency with the `client` feature
over the child's stdin/stdout (`transport-async-rw`; not rmcp's own process spawner). Calls: `initialize` (its
`serverInfo.version` goes into PRODUCER_RUN `detail` as `codebase-memory-mcp <version>; project <name>`), once per
Index `index_status {project}` (requires `status: "ready"`; `root_path` is the project root), then `query_graph`
per preparing file. Never `index_repository`, `ingest_traces`, `manage_adr`, `delete_project` or any other write
tool, and never at query time. A spawn, protocol or not-ready failure is a GAP (`producer` 5, `PRODUCER_FAILED`)
for that file; text and own relations are unaffected.

**Queries** (`format: "json"`, `max_rows: 1000` per page, follow `next_cursor` until absent; no row cap). `<p>` is
the file's path relative to `root_path` with `/` separators, as a Cypher single-quoted string with `\` and `'`
escaped by `\`. The engine returns no rows for an edge pattern whose source node has no label, so the source label
is always given:

| Edge | Cypher (one query per source label listed) |
|---|---|
| DEFINES | `MATCH (f:File)-[:DEFINES]->(d) WHERE f.file_path = '<p>' RETURN labels(d), d.name, d.qualified_name, d.start_line, d.end_line` |
| CALLS | for `L` in `Function`, `Method`: `MATCH (a:L)-[c:CALLS]->(b) WHERE a.file_path = '<p>' RETURN a.name, a.start_line, a.end_line, c.line, c.callee, c.confidence, c.strategy, c.candidates, b.name, b.qualified_name, b.file_path, b.start_line, b.end_line` |
| IMPLEMENTS | for `L` in `Struct`, `Enum`, `Class`: `MATCH (s:L)-[:IMPLEMENTS]->(t) WHERE s.file_path = '<p>' RETURN s.name, s.start_line, s.end_line, t.name, t.qualified_name, t.file_path, t.start_line, t.end_line` |
| IMPORTS | `MATCH (f:File)-[r:IMPORTS]->(m) WHERE f.file_path = '<p>' RETURN r.local_name, m.name, m.qualified_name, m.file_path, m.start_line, m.end_line` |

Every value arrives as a string: lines and `candidates` are decimal integers, `confidence` a decimal fraction
(`"0.12"`), `qualified_name` is `<project>.<path segments joined by .>.<name>`, `callee` is the call expression's
text (`Self::open_with_observer`, `input.get`). A row whose numbers do not parse is skipped and counted in one GAP
(`PRODUCER_FAILED`, `last_position` NONE). File nodes carry no modification time or content hash, so a graph fact
is bound by checking its anchor text in the retained revision, not by a file time.

**Binding.** A graph file belongs to this source only when `root_path` + `/` + `file_path` names the source's
membership path (Windows: separators normalized, case-insensitive). Each fact then binds (`coverage` 2) only if its
anchors are found in the retained text: the defining or calling node's `name` occurs in its `start_line`, and for
CALLS the short callee (the text after the last `.` or `::` of `callee`) occurs in `line`. Otherwise the fact is
`unbound` (`coverage` 3) with `origin_*` NONE and the graph's lines in `origin_line_*`, never presented as exact. An
edit that moves or changes the anchored lines therefore unbinds exactly the facts it invalidates.

Mapping to a record (field use in the [codec's per-kind table](../README.md#prepared-codec-2)): `kind` from the edge
(CALLS 1, IMPLEMENTS 2, IMPORTS 4, DEFINES 5), `producer` 5, `confidence` per mille ([conversion](../README.md#relation-confidence)), `strategy` into aux,
`candidates` as given, `target_name`/`target_qualified`/`target_path`/`target_line_*` from the target node (a
target in another file resolves through that file's own retained revision at Follow time, never here). Bound
origin: CALLS = the one occurrence of the short callee in `line` when exactly one exists, else that whole line;
DEFINES and IMPLEMENTS = `start_line`..`end_line`; IMPORTS has no line in the graph: origin NONE, `coverage` 2 when
the importing file binds.

Coordinates: a line range converts to bytes through the retained text with the unitizer's line rule (LF, CR, CRLF
terminate lines; line numbers are 1-based as reported, validated against the actual line count; a line beyond the
end is `unbound`). A range = first byte of `start_line` to the end of `end_line` excluding its terminator. A range
that splits a UTF-8 scalar cannot become an exact Read citation: keep it `unbound` with its original coordinates.

Coverage labels shown with every result: `name_resolved`, `graph_resolved` (with strategy/confidence), `unbound`.
An empty result never proves no usage. Qdrant projection: each RELATION becomes a `relation` point whose text is
the target name (see [lexical](../../search-lexical/FUNCTIONS.md#physical-text-index-profile-v1)); results read the
record, not the point text. Check with a real index of a fixture repository: unchanged file (facts bound), the same
file with lines inserted above a function after indexing (that function's facts unbound, earlier ones bound),
`[relations.graph]` absent (`producer_unavailable`) and a missing executable (`producer_failed`).
