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

1. Set Parser's language from tree_sitter_rust::LANGUAGE and parse the retained, unchanged UTF-8 once with
   parse_with_options. Compile Query from TAGS_QUERY and use QueryCursor::matches_with_options over that tree.
   ParseOptions and QueryCursorOptions progress callbacks check the original deadline and cancellation directly;
   no tree-sitter-tags cancellation bridge, parser subprocess or AST classifier is selected.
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
failure even if the query already yielded records; check again after iteration and during projection. A query's
did_exceed_match_limit or record/encoded-byte overflow cannot produce a complete-looking outline. Preserve plain
text availability under the [preparation failure rules](../README.md#first-structural-producer).

Callbacks are cooperative; upstream reports delayed checks on pathological trees. Do not claim hard interruption
latency from API inspection. Qualify the selected Rust grammar/input range before promising interactive cost.
Check Unicode coordinates, duplicate methods, nested definitions, error recovery, cfg/macro coverage, interruption
and direct reading of emitted ranges through the real consumer. No compiler, repository build, LSP farm, general
graph or persisted AST is needed for this slice.
