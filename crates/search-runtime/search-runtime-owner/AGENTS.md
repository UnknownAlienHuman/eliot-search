# Working on search-runtime-owner

Read the [architecture](../../../docs/architecture/README.md),
[implementation guide](../../../docs/implementation/README.md), package [README](README.md),
[source audit](FUNCTIONS.md), root issue [#266](https://github.com/UnknownAlienHuman/eliot-search/issues/266) and
initialization issue [#360](https://github.com/UnknownAlienHuman/eliot-search/issues/360).

The product needs one stable root lock with scoped shared/exclusive guards, plus one simple background-worker
owner lock; do not rebuild a lease/receipt/state-machine platform.
Historical byte counts and no-caller findings in this package are revision-specific evidence. Immediately before
moving or deleting code, recheck current workspace/package manifests, Rust and non-Rust callers, constructors,
features, targets, tests and workflows. Change all actual callers in the same cut.

Keep only real properties:

- side-effect-free root inspection;
- explicit manifest-last staging initialization;
- selected path/locality/no-reparse/current-format checks;
- one native root path and one stable root.lock handle (shared for readers/batches, exclusive for stopped-root work);
- worker/owner.lock held by the one worker process across idle wait, with root shared ownership only during a work batch;
- an incarnation-bound stop marker so exclusive maintenance can stop an idle worker without holding root shared forever;
- small current root-format metadata;
- concrete stores opened after the guard and closed before it;
- content-free failures and one absolute bounded context.

Remove after caller cutover:

- `OwnerSupervisor`, owner snapshots and generic acquire/recover/release transitions;
- logical owner/process/executable identities not consumed by the live lock;
- lease windows, renewal, health histories, drain/release/dependency receipts;
- alternating owner slots, epochs/generations/succession and dual legacy/sealed locks;
- complete argv/request digests, named work stages and command-specific root constructors;
- source/key/registry/migration custody inside root ownership;
- initialization journal/state taxonomy replaced by #360 staging;
- fixtures preserving retired APIs.

The invocation owner parses commands. Source, storage, control and publication owners manage their own
state under the held root guard. Stopped-root local-object maintenance/archive/import is a separate explicit
operation, not a runtime-owner subsystem; it takes exclusive root ownership, signals/stops the idle worker,
waits for its owner lock, then stops Qdrant before touching stores. Do not create `runtime-owner-v2`, forwarding
wrappers, or a lease/receipt owner record.

Q1 retains the same guard through complete published-view output. Qdrant storage/startup is operator-owned
until [W2](../../../docs/implementation/README.md#w2), which places the storage of the server ELIOT starts in a
short per-user directory. The Windows storage-depth observation in FUNCTIONS.md does not authorize shortening
root paths or generation names, profile changes, global registry edits or resetting an unresolved publication root.

After code, run minimal Rust 1.98 check/Clippy for the changed owner and actual daemon/store consumers. Focused
runtime cases are inspect, initialize, exclusive lock, restart, path replacement and shutdown; historical
lifecycle/receipt matrices are deleted with their APIs.
