# Local source selection

The unused access/grant/barrier Rust package, manifest and exclusive fixtures are removed.
This policy applies when a real selection consumer is connected beside the query owner.

Omitted selection uses the configured default; explicit empty stays empty and performs no RPC.
Resolve membership from the pinned published inventory. Unknown, foreign or incomplete membership never
widens to all sources. No authentication, grant, revocation or security-generation system is selected.

## Candidate and statistics scope

Base population is the selected sources. Candidate-only path/kind/text narrowing intersects that base;
IDF still uses the base. A whole-collection base omits only redundant base/IDF clauses, preserving
request-only narrowing. Use a filter field only with its actual indexed producer.
Incompatible score populations are not sorted together.

A current source edit affects new requests. An existing session window keeps its original view and
selection. Exact and evidence reads use the same selected inventory.

The [standalone read](../README.md#next-slice-direct-retained-read) instead selects an exact retained binding and
range; it does not resolve a source ID through current membership. Catalogue/path lookup uses the chosen view
and returns the binding before reading. Unknown names, ambiguous paths and unavailable old bindings never
silently select the latest source.

After the document-query cutover, expose source_class as an explicit candidate filter on that one grouped
query, using a generation with the actual class index and retaining whole-collection statistics. General source-ID/path-set filters
remain unsupported until their actual indexed projection is connected. Current Exact path selection
materializes the published inventory; do not reuse that allocation strategy for an unbounded catalogue or put
every selected source ID in a request frame. Page metadata and give the backend a bounded supported filter.
Candidate filters apply before native grouping/top-k. Keep the declared statistics population
separate; either support a requested population or report it unsupported instead of silently claiming scoped IDF.
