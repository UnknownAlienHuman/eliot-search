# eliot-search

Current code uses an operator-started same-host Qdrant and initializes a new application data root once, then:

    eliot-search index [PATH] --qdrant-url URL --data-root ROOT
    eliot-search search --query TEXT [--limit N] --qdrant-url URL --data-root ROOT

With PATH, index admits and refreshes only that file/tree. Without PATH, a new invocation reloads all durable
selections and refreshes their deduplicated union. No admission means INDEX_SELECTION_REQUIRED, even with old
retain-file rows. Index does not initialize the root or start Qdrant today. Search returns verified full retained
units/citations and is read-only. W2 will start the packaged Qdrant on demand when no explicit operator URL is
configured; an explicit `--qdrant-url` remains connect-or-error and is never replaced by a managed server.
Until W8, after admission `watch [--interval-ms N]` repeats bare Index in the foreground. It takes no PATH,
defaults to a 30-second after-completion interval, and cleans each owned child before cancellable sleep. Ctrl-C
stops this current watch loop. W8 changes `watch` into a foreground client for the per-root worker: it ensures
the worker is running, then waits for or observes that same worker's reconcile progress through existing root
owner/CONTROL state. It does not run another bare-Index reconcile loop alongside the worker. Ctrl-C stops the
client's wait; the worker remains under the root owner's explicit-stop/maintenance lifetime protocol. No new
service or control transport is added.
Root, retain-file, prepare-source and state-only publish-prepared remain available for direct operations.

Current `watch` is one foreground bare-Index loop per invocation. W8 replaces that loop with on-demand access to
the single root-owned internal worker shared by CLI and MCP; it is separate from `writer.lock`. See the
[CLI recipe](FUNCTIONS.md#root-owned-freshness-worker).

[FUNCTIONS.md](FUNCTIONS.md) owns syntax, failure/output and child lifetime; [Quickstart](../../QUICKSTART.md)
gives the normal path. [Registry](../../docs/audit/ANALYSIS_REGISTRY.md#evidence-status) keeps exact source/native
scopes. Admission/reload/watch are connected; R1 remains partial until remaining Stage 3A qualification,
then Exact/windows, maintenance and release qualification.
