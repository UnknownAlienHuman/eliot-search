# Working on index cleanup

The Rust package was retired in Q1. Read the remaining policy in [FUNCTIONS.md](FUNCTIONS.md) and the
[publication cleanup rule](../search-publication/FUNCTIONS.md#view-lifetime-and-whole-generation-cleanup).
The concrete whole-collection effect now belongs to the bridge and actual publisher; no crate/fixture resurrection.

No cleanup point manifests/cursors, receipts or separate reclaimer journal. Stage 3B (W3) uses the publication
owner's per-physical-generation monotone cleanup floor and paired OS view locks, then deletes only closed points
at or below the oldest still-live sequence. This conservative policy can retain invisible intermediate versions;
treat that as storage amplification. Exact live-set pruning is optional. Local-object GC is separate
stopped-root maintenance.

Run minimal check/Clippy for actual publication/bridge/control consumers after code; do not qualify the retired
framework or preserve its exclusive fixtures.
