# Qdrant supervisor removal boundary

The supervisor Rust package, manifest and exclusive fixtures were removed. Do not restore that lease/receipt or
state-machine layer. This directory records the removed boundary only; the selected lifecycle owner is now the
existing daemon bootstrap and concrete bridge.

**Current implementation:** ELIOT connects to a same-host Qdrant supplied by the operator. The bridge owns SDK
mapping, schema/readback, bounded RPCs and typed failures. A server named by explicit `--qdrant-url` stays
operator-owned: connect or report the error; never adopt or stop it.

**Selected W2 implementation, not yet connected:** the `eliot-searchd` daemon (`bins/eliot-searchd/src/managed_qdrant.rs`)
starts the packaged `qdrant.exe` on demand when no `--qdrant-url` is supplied, using `qdrant/start.lock`, the
`qdrant/endpoint` and `config.yaml` files, a collision-checked short per-user storage directory with an
`owner.json` marker, and the recorded OS process identity including creation time, read through the one
[Win32 boundary module](../../../docs/runtime/QDRANT_NATIVE_WINDOWS.md#win32-boundary) `bins/eliot-searchd/src/win32.rs`.
The exact formats are in the
[root owner](../../search-runtime/search-runtime-owner/FUNCTIONS.md#managed-qdrant-files); the start algorithm,
identity proof (including the crash-before-marker case) and ownership proof are in the
[Windows runtime page](../../../docs/runtime/QDRANT_NATIVE_WINDOWS.md#managed-start-algorithm). Readiness alone is
never proof of process ownership or exit. `stop-backend` and stopped-root maintenance stop only the verified
ELIOT-owned process, after draining all root request tasks/channels and stopping the idle worker under exclusive
root ownership; the CONTROL stop fields and the [managed-server fence](../search-publication/FUNCTIONS.md#managed-server-dispatch-fence)
settle uncertainty after the next start's WAL recovery and exact readback. Stop stays stopped. Explicit operator
URL overrides remain connect-or-error with no fallback. See also the [central W2 contract](../../../docs/implementation/README.md#w2)
and the [bridge local connection](../search-qdrant-bridge/FUNCTIONS.md#local-connection).

W2 adds direct, root-owned process handling in the existing product path, not another supervisor crate,
background service framework, remote backend, or Qdrant Edge option.
