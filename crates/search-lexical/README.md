# Lexical retrieval policy

The lexical Rust package and its local analyzer/alias/numerical/sparse encoders are retired. There is no
constants-only or forwarding Rust crate. [FUNCTIONS.md](FUNCTIONS.md) and [AGENTS.md](AGENTS.md) remain the
canonical lexical policy.

Publication supplies body text as bounded `unit` points and source-global metadata as bounded `name_unit` points.
The logical SourceCard is a view of the versioned source row and paged catalogue metadata; name evidence points
to exact catalogue field/ranges or a genuine Prepared mapping without duplicating Prepared text. Qdrant stores
searchable name windows, not a card point. The concrete [bridge](../search-index-qdrant/search-qdrant-bridge/README.md)
privately applies the fixed Qdrant Code tokenizer, explicit BM25 text indexes and request-time k=1.2/b=0.75.
The [continuation owner](../search-query/search-continuation/FUNCTIONS.md) defines ranking, lane provenance and
progress. Returned nominations contain routing metadata; pinned evidence bindings supply body or metadata
provenance. Punctuation-sensitive Exact remains a separate retained-source operation.
