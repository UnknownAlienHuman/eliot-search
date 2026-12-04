<a id="qdrant-on-windows"></a>
# Local Qdrant on Windows — status and update route

## Selected implementation baseline

The bridge uses the Rust SDK API from 1.20 and requires a stable Qdrant server 1.20.0 or later.
The [registry](../audit/ANALYSIS_REGISTRY.md#qdrant-update-2026-11-17) records the Windows execution scope.
[Bridge dependency cut](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#dependency-cut) owns the
SDK/server choice and gRPC endpoint; [root Quickstart](../../QUICKSTART.md) owns executed product commands.

## Baseline product mode

ELIOT connects through the [local bridge](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#local-connection).
An explicitly configured `--qdrant-url` that answers is used as it is. Otherwise ELIOT starts the packaged Qdrant
with loopback listeners, its configuration and endpoint file under the data root and its storage in a short
per-user directory (deep storage paths failed on Windows), as [W2](../implementation/README.md#w2) specifies;
until W2 lands the operator starts Qdrant. No mode selector, server
download, generated credential, lease or receipt. A pre-existing key is passed privately only when required.
No remote/anonymous fallback on connection failure.

The previous illustrative ELIOT TOML was not an implemented schema. Do not copy it into production settings.
The actual consumer accepts explicit --qdrant-url input; this does not make the old illustrative TOML schema valid.
Configuration fields without consumers remain rejected.

## Windows evidence required for Qdrant 1.20

Once the connected product exists, record exact server origin/version/bytes, Rust client version, platform and
commands. Verify the stage's actual collection/schema, first build/query, retained excerpt and honest failures.
Restart/old-view/cleanup/resource cases join their delivery stages; do not run a broad qualification platform as
a prerequisite for writing the first path. Linux API/source inspection is not Windows execution.

<a id="optional-managed-child-mode"></a>
## On-demand server start

Selected in [W2](../implementation/README.md#w2). The [supervisor removal map](../../crates/search-index-qdrant/search-qdrant-supervisor/FUNCTIONS.md)
owns the old source boundary; the W2 start must not revive its leases, receipts or state machines.

## Qdrant Edge

Not selected. The plan keeps the Qdrant server process.

## Updating Qdrant

| Change | Update and check together |
|---|---|
| Server update | Verify the actual server version, schema, publication and a retained search on real data. |
| Rust SDK update | Update the lockfile within the supported SDK range and compile the bridge and its consumers. |
| Schema or retrieval meaning | Physical profile and fresh-generation publication; never relabel old data. |
| Request-only scoring | Query-profile consumer; do not rebuild for k/b alone. |
| Working Windows command | Root Quickstart plus registry revision/platform/limits, after executing it. |

Do not auto-upgrade or reuse an incompatible data directory. Preserve old objects and installed data during
side-by-side evaluation; only the publisher may retire ELIOT's eligible collections.

## Historical 1.19 development artifact

[The recorded September smoke and exact artifact identifiers](https://github.com/UnknownAlienHuman/eliot-search/blob/7ed46f79f07a23f01f75f5e85a96248dc42e280b/docs/runtime/QDRANT_NATIVE_WINDOWS.md#historical-119-development-artifact)
remain historical evidence. They do not establish present 1.20 availability, current-main integration or support.
