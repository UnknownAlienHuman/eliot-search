# Local source selection

The unused access/grant/barrier Rust package, manifest and exclusive fixtures are removed.
This policy applies when a real selection consumer is connected beside the query owner.

W4 collection identity is a stable registered `CollectionId`; its editable label is presentation only. A selected
source is identified by `(SourceNamespaceId, SourceId)`. Overlapping collections in one namespace attach multiple
memberships to that one identity; equal paths/bytes in separate namespaces remain distinct sources. Each
membership carries its own collection-relative path and source class.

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

Exact full-path, basename and path-prefix requests resolve against the pinned catalogue and the selected
CollectionId memberships; preserve every ambiguous match. Fuzzy name ranking uses source-global name fields only,
not membership-relative path text. Path and class filters still correlate against the same nested membership
object on each backend lane.

For a ranked-scope consumer, apply selected collection membership and validity to every name/body/semantic lane.
When filtering relative path or class, correlate those fields with the matching CollectionId using one nested
membership predicate; parallel arrays can cross-match one collection's ID with another membership's path/class.
Keep path/class/bucket as candidate narrowing. Lexical IDF uses the selected collection union and the lane's
point kind as its base population; narrower path/class/bucket values never alter it. Preserve the declared
statistics population or report an unsupported scope rather than silently claiming scoped IDF.

Do not put every selected source ID in a Qdrant filter or request frame. Source/path selection uses the saved
catalogue and its indexed nested membership. Current Exact path selection materializes the published inventory;
do not reuse that allocation strategy for an unbounded catalogue. Page metadata and send the backend its bounded
supported predicate. Empty and unknown scope semantics apply before any lane request.
