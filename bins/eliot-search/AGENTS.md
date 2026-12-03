# Working on the CLI

> Bounds on sources, objects, results, queries and time stated below describe current code. They are ceilings
> that [W3](../../docs/implementation/README.md#w3) removes; do not keep or extend them. The 8 MiB frame stays as the transport page size.

The CLI owns native parsing, local help/version, first-parse bindings and owned-child lifetime. Root, retain-file,
prepare-source and publish-prepared use argv operations; search uses the existing framed QueryClient.
Native path values may equal option names; never reconstruct selectors by rescanning overlapping raw arguments.

Publication returns generation state/counts only and has no --query/--limit route. Current Search returns verified
excerpts and enclosing-unit citations from the daemon's pinned view. Preserve exact excerpt ranges, whole-card OutputLimit,
8 MiB total framing, safe JSON presentation and actual child exit/reap in [FUNCTIONS.md](FUNCTIONS.md).
Do not restore raw-score projectors, arbitrary handles or caller-created evidence authority.
The planned [navigation/read path](../../crates/search-query/README.md#next-slice-direct-retained-read)
adds exact retained reads and guide/structure navigation through the shared core. Preserve current Search/window
meaning; render useful reading cues and evidence without a second analysis implementation in the CLI.
