# Working on publication

Read [FUNCTIONS.md](FUNCTIONS.md), then only the affected bridge/control/view/query consumers.

Current Q1 composition lives in daemon published_corpus.rs and CONTROL publication.rs, linked by the recipe.
This is a recipe-only directory; do not resurrect its retired source/manifests/fixtures. Preserve whole-graph
RO validation and the independent checked singleton canary when adding the next actual consumer.

Stage 2/3A uses one serialized publisher, fixed complete generation input, InsertOnly build, exact readiness,
bounded evidence/current commit and explicit view installation. No sequence, closure or occurrence matching.
Stage 3B per-source publication, selected in W3, follows its own recipe.

Retired generations are deleted whole; Stage 3B replaces all points for a changed source: close IDs are the old
source row's ordinal ranges and new points come from durable insert pages; it then conservatively deletes closed points below the oldest live view. Do not close by
source filter when births share that source ID. No point-cleanup ledger. Never treat a timeout or matching
readback as proof that every earlier dispatched writer has stopped; unresolved same-collection effects require
a fresh physical generation. No redb writer/view-manager lock spans backend or object I/O. Local object collection
remains stopped-root maintenance.

Change actual consumers and remove displaced machines/fixtures together. Run minimal locked
check/Clippy after production changes. Algorithms and failure rules stay in the recipe, not duplicated here.
