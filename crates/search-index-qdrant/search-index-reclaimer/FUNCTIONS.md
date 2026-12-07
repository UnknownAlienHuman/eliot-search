# Index cleanup — extract whole-collection helper, delete the platform

Q1 retired this Rust package, manifests and exclusive fixtures. The actual whole-collection effect is now
Backend::delete_generation/exists; daemon publication and CONTROL retain cleanup guards/obligations.
The policy below remains authoritative for later view/window work; the old platform is not a current API.

Read the [publication owner](../search-publication/FUNCTIONS.md),
[Qdrant bridge](../search-qdrant-bridge/FUNCTIONS.md) and
[stopped-root maintenance](../../search-runtime/search-retention/FUNCTIONS.md).

## Historical source findings, retired in Q1

- `manifest.rs` validates caller-supplied retired structures instead of deriving cleanup from committed current/view state.
- `plan.rs` copies manifests and creates another identity/plan layer.
- `execute.rs` has a reusable exact delete/absence-readback shape but lacks the actual view/deadline/recovery owner.
- `receipt.rs` creates a second cleanup journal.
- daemon `authorize_reclaim` returns plans after proof/pin checks but performs no connected deletion.

## Stage 3A cleanup owner

Publication commits one compact row with the new current view:

```text
RetiredCleanup {
  exact never-reused physical collection name
  expected predecessor/current relationship
  unresolved-attempt state needed to prevent retargeting
}
```

No point-ID pages, retire-before sequence, reclaim plan, checkpoint cursor, receipt history or terminal record is
required in Stage 3A. Visible collections are immutable and cleanup is whole-generation only.

A row is eligible when:

- the collection is not durable current;
- no pending/current/future build can target it;
- no live `PublishedView` or `QueryWindow` guard uses it;
- no owned unresolved request/build remains targetable;
- no redb writer or view-manager lock is held across backend I/O.

Last guard drop only wakes cleanup.

## Exact effect

```text
eligible physical collection
→ bridge terminal delete under attempt deadline/cancellation
→ exact exists/get observation
→ logical absence
→ short redb removal of cleanup/obsolete metadata
```

Never reuse the collection name. Do not infer completion from list omission. Unknown/partial/foreign state or
uncertain response keeps the row and bounded publication backpressure. Logical absence is not physical erasure.

Execute delayed request/build versus collection-delete behavior against selected Qdrant 1.20 before claiming
safety.

## Stage 3B

The publisher owns point cleanup; there is no separate point reclaimer, possible-writer ledger or per-point
cleanup journal. After publication current `(p,c)` commits, it durably advances `floor[p]` to `c`, then
enumerates older `views/<p>/<seq>.lock` files and tries nonblocking exclusive locks. Readers take a shared lock
before checking that floor and never create a missing lock file, so an old view is either visible as a locked
file or rejected and retried. The publisher chooses the oldest sequence whose lock remains shared, or `c` if
none do,
and deletes closed points with `valid_to <= oldest`. It unlinks only files whose exclusive lock it still owns.

Concrete shapes: `views/<p>/<g>.lock` where `<p>` is the PhysicalGenerationId as 16 lowercase hex digits and `<g>`
the PublicationSeq in decimal; each file is empty, created `create_new` by the publisher (under shared root +
`writer.lock`) before it commits that `(p,g)`, so a reader that finds no file knows the sequence was never
published. `floor[p]` is the `cleanup_floor` field of CONTROL `physical_generations` row `p` (u64), advanced in
the same short transaction as the current pointer. A reader holds a shared lock on its pair file for the life of
its window; the publisher's nonblocking exclusive attempt is how it learns a view is still live. A cleanup
obligation or collection delete runs only against the server named by its row's `hosted_by`: a managed
`server_id` through the managed endpoint, or all-zero (external) only on a run that connects with an explicit URL;
otherwise it stays pending without blocking publication.

This oldest-view floor is deliberately conservative: with views at `g` and `c`, it may keep versions born and
closed strictly between those sequences even though neither view can see them. That is storage amplification,
not a data-correctness failure. A later exact-live-set interval optimization is optional. When the last older view
drops without another publication, it wakes the publisher cleanup path; Drop itself performs no backend I/O.
Failures leave points in place for retry, and uncertain old Qdrant writers continue to block cleanup of their
target physical generation.

## Local immutable-object GC is separate

Local object collection is explicit stopped-root maintenance: all producers/windows stopped, exclusive root held,
all current/prepared/published/pending/cleanup references validated and marked, then only proven-unreferenced
objects swept. Unknown traversal/deletion keeps bytes.

Do not restore online `ObjectGcGate`, per-publication root rescans, generic lease catalogue or sweep journal.

## Removal boundary

Delete after publication/bridge callers move:

- `PublicationCommitProof`, retired manifests and field-equality admission;
- reclaim plans/batches/checkpoints/receipts/custom digests;
- route/epoch watermarks and caller `reclaimable` booleans;
- exact point-delete pages and per-point writer eligibility machinery;
- separate operation port/journal;
- purge/restore/rollback integrations and old fixtures;
- package/workspace dependencies.

Move only the private whole-collection delete/absence code which remains useful.

## Checks

Old/current/new guards, no dispatch after retirement, restart with cleanup rows, commit/install crash, exact
logical absence, delayed request/delete race, name non-reuse, uncertainty/backpressure, measured retained-generation
disk and stopped-root object preservation. Ordinary cleanup never claims purge or secure erase.
