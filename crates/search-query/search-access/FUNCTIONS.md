# Local source selection

The unused access/grant/barrier Rust package, manifest and exclusive fixtures are removed.
This policy applies when a real selection consumer is connected beside the query owner.

W4 collection identity is a stable registered `CollectionId`; its editable label is presentation only. A selected
source is identified by `(SourceNamespaceId, SourceId)`. Overlapping collections in one namespace attach multiple
memberships to that one identity; equal paths/bytes in separate namespaces remain distinct sources. Each
membership carries its own collection-relative path and source class.

Omitted selection is the default selection (all registered collections); explicit empty stays empty and performs no RPC. Resolution rules and the failure codes are in [Scope request and resolution](#scope-request).
Resolve membership from the pinned published inventory. Unknown, foreign or incomplete membership never
widens to all sources. No authentication, grant, revocation or security-generation system is selected.

<a id="scope-request"></a>
## Scope request and resolution

The request carries `scope` as defined in the [Search request](../README.md#search-request); this owner resolves it.

```json
{"collections": ["docs"], "collection_ids": ["6f1c…"], "path_prefixes": ["architecture/"], "classes": ["primary"]}
```

| Input | Resolution against the pinned view |
|---|---|
| `scope` absent | The default selection: every registered collection. There is no separate configured-default setting; compile to `All` only when the proof below holds, else `Pages` |
| An axis present but empty (`"collections": []`) | `Empty`: complete empty, no RPC |
| `collections[]` name | Exact, case-sensitive match of the registered collection name (display label) to its `CollectionId`; no match fails the request `SCOPE_COLLECTION_UNKNOWN` |
| `collection_ids[]` | Canonical UUID; unregistered fails `SCOPE_COLLECTION_UNKNOWN`. Union with `collections` |
| `path_prefixes[]` | Collection-relative, `/`-separated, no `..`, no leading `/`, component boundary (`src/` never matches `src-other`); applied inside every selected collection's memberships; invalid fails `SCOPE_PATH_INVALID` |
| `classes[]` | Closed enum `primary`, `documentation`, `vendor`; an unknown value is a deserialization failure |

The `All` proof: no axis restricts anything and the selected collections are exactly the registered ones at the
pinned view (collection set, not live draft state). A restricted request, or one whose registered set differs from
the view's, compiles to `Pages`. A name registered or renamed after the pin is unknown to that pin; renaming keeps
the `CollectionId`, so an old window keeps its selection. Collection names are resolved once, at Open/Query.
Exact keeps its absolute `path_prefix`/`source_class` scope and gains `collections`/`collection_ids`, resolved the
same way; an empty list on any axis keeps `EXACT_EMPTY_SELECTION` (a scan of nothing is vacuously complete), whereas Search returns the complete empty result above.

## Candidate and statistics scope

Candidates are exactly the selected sources and matching memberships in the pinned view, intersected with
request-only path/class/kind/text predicates. Statistics have a separate, explicit population: all visible
points of the lexical lane's kind in that physical generation, across the registered collection union.
Pass `valid_from <= g < valid_to` and the lane kind to `IdfParams.corpus`; selection pages, paths, classes and
candidate buckets never enter that filter. Report this as generation-wide statistics, not selected-collection
IDF. Qdrant accepts a corpus `Filter`, not a streamed set/join or externally supplied document-frequency counts
([API](https://github.com/qdrant/rust-client/blob/v1.20.0/src/qdrant.rs), at least that version). Repeating a huge union in every
request or changing its statistics one selector page at a time is not an implementation of one selected corpus.
The chosen statistics population avoids that unbounded filter. Incompatible batch ranks are not sorted together.

After envelope and selection validation, an explicitly empty or authoritatively empty compiled scope returns
complete empty immediately, with no backend call or query-window opener. Query coverage is not applicable and
joint nomination coverage is vacuously complete; do not read a huge unused query merely to reach its EOF.
Only the catalogue/selection can establish this case, not a short or empty approximate result. An unknown or
invalid selector is an admission error; it is never reinterpreted as Empty or as a broader scope.

The compiled scope has exactly three forms:

| Form | Meaning and use |
|---|---|
| `Empty` | The pinned catalogue proves there are no matching members. Return complete empty without opening query input or calling Qdrant. |
| `All` | The admitted selection is proven to equal the complete source-and-membership universe in this pinned physical view, with no collection, path or class restriction. Omitted selection and configured defaults do not imply `All`; they qualify only after the same equality proof. |
| `Pages` | Any narrower or unproved selection uses bounded exact selector pages, preserving collection/path/class correlation. |

`All` omits only the membership selector. Every query still applies the pinned validity interval, point kind,
query predicates and any continuation bucket. The proof is against the captured view and selected membership
universe, not current draft catalogue state. This avoids enumerating every `scope_set_id` when a request truly
covers the whole published corpus without widening a configured default or a restricted selection.

A current source edit affects new requests. An existing session window keeps its original view and
selection. Exact and evidence reads use the same selected inventory.

The [standalone read](../README.md#next-slice-direct-retained-read) instead selects an exact retained binding and
range; it does not resolve a source ID through current membership. Catalogue/path lookup uses the chosen view
and returns the binding before reading. Unknown names, ambiguous paths and unavailable old bindings never
silently select the latest source.

Exact full-path, basename and path-prefix requests resolve against the pinned catalogue and the selected
CollectionId memberships; preserve every ambiguous match. A directory-component lookup uses a paged
`(CollectionId, component, membership path)` catalogue index, then offers the matching directories and their
scoped descendants. It works for a component in the middle of a path without treating an absolute ancestor
outside the collection as a relative-path match. Component/prefix navigation and lexical global-name ranking
have distinct provenance; neither is typo correction.

<a id="bounded-scope-compilation"></a>
## Bounded scope compilation

Do not copy a source's complete membership list into every body/name point. Each point carries one immutable
`scope_set_id`, referring to the exact sorted set of `(CollectionId, source_class)` pairs stored in paged CONTROL
rows. An ordered inverted index from collection/class to set IDs supplies the compact candidate selectors.
Sources with the same set share that ID; their different relative paths remain in their own membership rows.
Interning, source binding, published versions and never-reused IDs belong to
[CONTROL](../../search-control-redb/FUNCTIONS.md). This is normalized catalogue metadata, not another service.

Compile the saved request into a keyset cursor of bounded selector pages. A page contains only as many exact
set-ID/path clauses or source keys as fit the bridge's actual encoded request work size. Store selector pages
and duplicate-elimination state in the existing temporary query store, not in a whole-request `Vec` or a growing
`MatchAny`. Deduplicate only byte-identical compiled clauses with the existing paged selector/duplicate-elimination
state before dispatch; do not merge clauses that differ in their collection, path or class correlation. There is
no limit on their total count. Query each page with the same view and lane filters, and record which pages have
actually received nominations. An explicit large source-ID selection uses this same route. Validate all explicit
collection/source selectors as a streamed admission step before ranked execution; an unknown tail fails the
selection instead of allowing a successful known-prefix query. Selector compilation and nominations can then be
lazy over the validated request. Published indexes, not draft current memberships, supply active set presence and
exact paths for the pinned publication. Explicit empty produces no backend request.

For an ordinary filesystem collection, registration records and verifies that its native root plus a member's
relative path equals that source's locator. Only that proof permits compiling a relative directory scope into
`scope_set_id` plus a prefix of the scalar `source_locator_key`. Encode native path components losslessly with
an unambiguous root/platform tag and component delimiters; preserve the catalogue's case/native-byte semantics.
Directory prefix means a component boundary (`src/`), not a raw string prefix that also matches `src-other`.
Create the Qdrant keyword index with `prefix=true` before publication and verify it; Qdrant prefix matching is
byte-wise and case-sensitive, not OS path normalization
([prefix index](https://qdrant.tech/documentation/manage-data/indexing/#prefix-matching)).
The proof is an invariant of every eligible membership in the pinned collection/root version, not a check on
one returned hit. A mixed logical view cannot use the compact predicate for its unproved members.

A logical view or path mapping without that proof uses exact source-key pages from the indexed membership
catalogue instead. These are two explicit compilation forms of the same predicate, never an error fallback or
an approximate filter. Multiple selected collections/classes/paths stay correlated in each compiled clause.
Before output, validate the point's source and set binding against the pinned catalogue and return only the
membership paths that actually matched. The class preference comes from those matches alone.

Common large collections can use one shared set ID and an indexed path predicate without enumerating every
source. A highly overlapping or arbitrary selection may need many selector pages; expose partial
`scope_coverage` and continue fairly with query-text windows and candidate buckets. Do not present the first
page's ranking as ranking over an unvisited selector tail. The
[continuation owner](../search-continuation/FUNCTIONS.md#selected-w3w4-continuation-contract) owns that progress.
This bounds ELIOT's request working set, not Qdrant's total index memory or all possible filter evaluation work.
Exact uses a paged complete inventory with its separate coverage semantics.
