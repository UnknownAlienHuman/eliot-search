# Indexing and publication

**Current implementation:** one operator-started same-host Qdrant server. **Selected W2 extension:** ELIOT starts
the packaged server on demand for a root-managed endpoint when no explicit URL override is supplied; an explicit
URL remains operator-owned connect-or-error. The [delivery guide](../../docs/implementation/README.md#w2)
owns process behavior and stage order; the recipes below own indexing algorithms. Existing crate names are source
locations, not a requirement to preserve seven services.

## Baseline profile

| Change | Read only this owner and affected callers |
|---|---|
| SDK, connection, schema, requests, readback | [Bridge](search-qdrant-bridge/FUNCTIONS.md) |
| Retrieval-text meaning and scoring profiles | [Lexical](../search-lexical/FUNCTIONS.md) |
| Fixed generation input, commit, restart, cleanup | [Publication](search-publication/FUNCTIONS.md) and [control](../search-control-redb/FUNCTIONS.md) |
| Page construction / point identity | [Projection](search-projection-planner/FUNCTIONS.md) / [identity](search-point-identity/FUNCTIONS.md), only for that stage |
| Current/retired view guards | [View lifetime](search-publication/FUNCTIONS.md#view-lifetime-and-whole-generation-cleanup); fold old pins/reclaimer helpers into their real consumers |
| Qdrant process ownership | [W2](../../docs/implementation/README.md#w2) and [legacy supervisor removal boundary](search-qdrant-supervisor/FUNCTIONS.md); implemented in the existing daemon path, not a new supervisor crate |

Only the bridge consumes the Rust SDK. It requires stable Qdrant 1.20 or later. Vectorless InsertOnly uses
the required empty NamedVectors container with zero vector entries. The bridge owns schema/request mapping.
Publication and read-only search are connected; exact native scopes belong in the work register. Dormant
supervisor/identity/pins/reclaimer Rust packages are removed; their retained recipes are policy, not services.

## Effect and lifetime boundary

Connect before the first generation exists. Connection success is not an installed PublishedView; use the
[readiness cases](search-qdrant-bridge/FUNCTIONS.md#connection-versus-index-readiness). Publication owns visibility
and retirement, not a backend alias or process receipt. Query pins its exact physical collection and metadata.
No second index, legacy supervisor requirement, online local-object GC or duplicate recovery ledger is introduced.
