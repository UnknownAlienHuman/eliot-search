# Working on the Qdrant bridge

Read [FUNCTIONS.md](FUNCTIONS.md) and the affected [publication recipe](../search-publication/FUNCTIONS.md).
Use one daemon-owned pinned client/runtime; vendor types and credentials remain private.

Implement only operations used by the current stage. Stage 2/3A builds complete vectorless scoring-text
generations and queries them through TextQuery. W3 adds point closure by filter, validity filters and filtered
deletion; W4 a name field, keyword filters and grouping; W5 a passage multivector fused with BM25 by RRF. No
sparse inference or local BM25.

Use the same fixed inputs and absolute execution context for an attempt. An ambiguous external effect is not
success or proof of cancellation. Publication owns recovery; the bridge must not create another mutation ledger.
Known empty scope performs no RPC; whole base population does not remove request-only candidate filters.

Remove obsolete supervisor/qualification/lease wrappers with callers. Run minimal locked Rust 1.98 check/Clippy
for bridge and actual publication/query consumers after code; record native behavior separately.
