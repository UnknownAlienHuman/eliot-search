# Runtime family

Keep only concrete process/file effects required by the [local product](../../docs/architecture/LOCAL_SCOPE.md).
This directory is organizational; it does not require a runtime framework or one crate per effect.

| Work | Owner |
|---|---|
| Shared/exclusive root admission, CONTROL writer serialization, worker ownership, small no-clobber helper | [Root](search-runtime-owner/FUNCTIONS.md) |
| Owned child and I/O lifetime | [Client](../search-provider-client/FUNCTIONS.md) |
| Stopped-root local collection/archive/import | [Maintenance](search-retention/FUNCTIONS.md) |
| Online Qdrant retirement | [Publication](../search-index-qdrant/search-publication/FUNCTIONS.md) |

The selected W3a boundary uses the root shared lock for ordinary readers and CONTROL writers, then exclusive
`writer.lock` for every mutating CONTROL sequence. All handles opened under shared root ownership use redb
`SingleWriter`; initialization and stopped-root maintenance keep exclusive root ownership and the default
`ExclusiveWriter` mode. This lock order and its actual callers are defined by the [Root owner](search-runtime-owner/FUNCTIONS.md)
and [CONTROL owner](../search-control-redb/FUNCTIONS.md#w3a-shared-readers-and-serialized-writers-selected-target-not-yet-implemented).
They are selected W3 behavior, not a claim that current code has completed the cutover.
W2 reuses exclusive stopped-root ownership to drain request actors and stop its verified standalone server.
Publication then uses the [managed-server recovery boundary](../search-index-qdrant/search-publication/FUNCTIONS.md#managed-server-dispatch-fence)
to settle old lost-response attempts after next-start WAL recovery/readback; no separate owner service is added.

Secret/crypto controllers, pairing and optional persistent-pipe infrastructure remain outside the selected
product. Do not restore retired machinery from historical recipes; follow
[local scope](../../docs/architecture/LOCAL_SCOPE.md) and the actual current callers.
No encryption handoff blocks plain storage. Preserve user data and unpublished work.
