# Qdrant supervisor removal boundary

The supervisor Rust package, manifest and exclusive fixtures were removed. Do not restore that lease/receipt or
state-machine layer. This directory records the removed boundary only; the selected lifecycle owner is now the
existing daemon bootstrap and concrete bridge.

**Current implementation:** ELIOT connects to a same-host Qdrant supplied by the operator. The bridge owns SDK
mapping, schema/readback, bounded RPCs and typed failures. A server named by explicit `--qdrant-url` stays
operator-owned: connect or report the error; never adopt or stop it.

**Selected W2 implementation, not yet connected:** ship the compatible Qdrant binary with ELIOT and start it on
demand for the root's managed endpoint. Use `qdrant/start.lock`, endpoint/config records, a collision-checked
short per-user storage directory with a full owner marker, and the exact recorded OS process identity including
creation identity. Capture startup diagnostics in owned bounded files. Readiness alone is not proof of process
ownership or exit. `stop-backend` and stopped-root maintenance stop only the verified ELIOT-owned process, after
draining all root request tasks/channels and stopping the idle root worker under exclusive root ownership.
Configure standalone operation and explicit collection `prevent_unoptimized=false`. Actual current-process death
can be recorded in existing publication obligations; next-start full WAL recovery and exact readback complete
the [managed-server fence](../search-publication/FUNCTIONS.md#managed-server-dispatch-fence). Stop stays stopped.
Explicit operator URL overrides remain connect-or-error with no fallback. See the
[central W2 contract](../../../docs/implementation/README.md#w2), [bridge local connection](../search-qdrant-bridge/FUNCTIONS.md#local-connection)
and [Windows runtime owner](../../../docs/runtime/QDRANT_NATIVE_WINDOWS.md).

W2 adds direct, root-owned process handling in the existing product path, not another supervisor crate,
background service framework, remote backend, or Qdrant Edge option.
