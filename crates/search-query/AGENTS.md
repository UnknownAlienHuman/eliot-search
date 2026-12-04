# Working on query and results

Read the affected section of [query semantics](README.md), the selected [product slice](../../docs/implementation/README.md#next-product-work)
and the affected owner/callers. Connect the real handler to verified retained evidence and bounded output; no recipe/plan,
grant, ticket, scheduler or second result store.
Search/Exact use a pinned published view; standalone Read uses its checked PreparedBinding without that pin.

Search uses the [lexical profile](../search-lexical/FUNCTIONS.md) through the private bridge. Exact scans retained
sources independently. Continue/Expand use the [window owner](search-continuation/FUNCTIONS.md). Optional operations
arrive only with source-backed producers; they do not block Search.

[Scope](search-access/FUNCTIONS.md) owns exact candidate selectors and separate generation-wide lane statistics.
Selector paging never widens candidates or changes the IDF population. Empty never widens; unknown selection fails.
Preserve backend order and select the page before evidence reads. Top-k is not an absence/completeness claim.

Use original execution deadlines/cancellation/counters throughout. Exact and startup do not need BM25 state.
Retain view guards across work, not shared mutable window borrows or redb/view locks. A session serializes data
requests while continuing to service cancellation/expiry; only complete output commits window progress.

Move callers and delete displaced implementations/fixtures together. After Rust changes run minimal pinned
check/Clippy for actual consumers; runtime and relevance claims require separate execution evidence.
