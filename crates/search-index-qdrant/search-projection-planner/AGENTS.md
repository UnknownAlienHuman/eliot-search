# Working on projection

Read [FUNCTIONS.md](FUNCTIONS.md) and the affected [publication recipe](../search-publication/FUNCTIONS.md).

The current concrete assembler lives in the daemon/CONTROL paths linked by the recipe. This directory remains
policy-only after source retirement; no compatibility planner or fixture API is required by Q1.

Stage 2/3A builds complete bounded pages with actual retrieval text, evidence bindings and physical-generation-
bound IDs. Stage 3B replaces every point for a changed source: it closes the old source row's ordinal ranges and inserts durable insert pages; it
does not retain old/new matching or occurrence matching within that source. Query-time k/b never changes
projection identity or causes a rebuild; the lexical owner separates physical and query profiles.

Trace current callers before deleting the old proof/whole-plan APIs and move surviving consumers together.
The planner owns no effect or durable state. Inline a small assembler rather than preserve a forwarding crate.
Stage 3B, selected in W3, introduces source-local diff/occurrence matching.

After production changes run minimal locked check/Clippy for actual changed consumers. Digest equality
and package fixtures do not prove uploadable data or a connected publisher.
