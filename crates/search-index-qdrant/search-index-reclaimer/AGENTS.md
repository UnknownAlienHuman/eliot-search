# Working on index cleanup

The Rust package was retired in Q1. Read the remaining policy in [FUNCTIONS.md](FUNCTIONS.md) and the
[publication cleanup rule](../search-publication/FUNCTIONS.md#view-lifetime-and-whole-generation-cleanup).
The concrete whole-collection effect now belongs to the bridge and actual publisher; no crate/fixture resurrection.

No point manifests, cleanup cursors, watermarks, receipts or separate reclaimer journal. Stage 3B (W3) deletes
closed points by one filtered delete once no live view can see them, as the publication recipe specifies.
Local-object GC is separate stopped-root maintenance.

Run minimal check/Clippy for actual publication/bridge/control consumers after code; do not qualify the retired
framework or preserve its exclusive fixtures.
