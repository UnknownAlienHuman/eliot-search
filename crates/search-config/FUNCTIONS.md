# Settings consumed by the real command

The unused generic config Rust package, registry, fingerprints, manifest and exclusive fixtures are removed.
Native argument/settings capture lives beside the actual daemon/CLI constructors.

## Foundation fields shipped with root work

Only data_root is selected from bounded file/environment/CLI root settings. Keep diagnostics bounded
by the actual fixed output limit. Add settings only with a constructed consumer; no dormant snapshots.

## Target capture

Capture startup cwd and native args once. Resolve relative file paths against the configuration parent;
CLI/environment paths use startup cwd. Preserve native PathBuf/OsString inputs.
Read the selected file once with the fixed bootstrap byte cap, then use the maintained typed TOML/Serde parser.

## Layer semantics

Defaults < file < environment < CLI. Omission inherits; explicit empty/false values remain explicit.
Validate malformed lower layers even when overridden. Reject unknown keys, duplicate definitions,
wrong types and unsupported ranges before effects. Ignore unrelated environment entries.
Use only the selected ELIOT_SEARCH__ namespace and reject unknown names within it.

## Diagnostics and secrets

Report bounded field/error classes, never input values, config excerpts or keys.
An optional existing Qdrant API key belongs to its actual bridge consumer.

## Status and runtime changes

Report actual constructed owner state. Baseline settings are startup-only.
No generic hot-reload, receipt-gated activation, second parser or fingerprint-heavy status platform.

## Planned fields (added with their consumer)

Each lands with the program that consumes it, in the same change; no dormant fields. Unknown keys stay rejected.

```toml
[relations.graph]                   # W10; both keys required together; absent table = producer unavailable (stated)
executable = 'C:\tools\codebase-memory-mcp.exe'   # TOML literal string: no backslash escapes
project    = "my-project"           # the project name in that tool's own index

[extraction]                        # W7
children = 1                        # concurrent extraction children (default 1)
idle_ms = 120000                    # kill a child that sends no frame for this long (PRODUCER_STALLED); 0 disables
                                    # the PDFium library path comes only from components.json, never from settings

[index]                             # defaults only, never ceilings
history_page_commits = 1000         # W11 commits per CONTROL transaction

[qdrant]                            # W2
storage_parent = "C:\q"             # optional; parent of a NEW managed store; absent = %LOCALAPPDATA%\eliot\q

[worker]                            # W8
interval_ms = 30000                 # start-to-start has-work check interval of the root worker (default 30000)
full_verify_interval_ms = 86400000  # a reconcile runs at least this often even when the check finds nothing
```

Consumers: `storage_parent` is read only by `managed_qdrant::resolve`
([step 6](../../docs/runtime/QDRANT_NATIVE_WINDOWS.md#managed-start-algorithm)). A relative value resolves like
`data_root`, against the config file's parent or the startup cwd. It applies only when a new store is created; a
value that disagrees with an existing store is `BACKEND_STORAGE_MISMATCH`, never a relocation. `interval_ms` and
`full_verify_interval_ms` must be positive integers and are read only by the worker
([loop](../search-runtime/search-runtime-owner/FUNCTIONS.md#w5w8-worker-lifetime-and-stopped-root-maintenance)).
All three land in bootstrap.rs `ConfigFile` (deny_unknown_fields, bootstrap.rs:81-85) and `read_environment` (:441-461)
together with their consumer. The daemon receives them through the `--config-file` the CLI already forwards, or
through the environment that MCP children inherit; no new command-line flag is added.

Environment names use the `ELIOT_SEARCH__` namespace with `__` as the table separator, for example
`ELIOT_SEARCH__RELATIONS__GRAPH__EXECUTABLE`, `ELIOT_SEARCH__QDRANT__STORAGE_PARENT` and
`ELIOT_SEARCH__WORKER__INTERVAL_MS` and `ELIOT_SEARCH__WORKER__FULL_VERIFY_INTERVAL_MS`. Per-source profile selection (`structural_profile`,
`extraction_profile`, `relation_profile`) is not configuration: it is the CONTROL settings row of each source,
changed through `prepare-source` ([fields](../search-prep/README.md#settings-fields)). The graph executable is
run only as an owned read-only stdio child during preparation; its path is never a secret, but diagnostics still
report only field and error class.
