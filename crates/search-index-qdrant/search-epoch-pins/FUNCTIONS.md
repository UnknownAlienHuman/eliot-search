# Published-view lifetime

The unused epoch-pin registry Rust package, continuation adapters, manifest and exclusive fixtures are removed.
The actual publication/query owner retains `(PhysicalGenerationId, PublicationSeq)`, its matching CONTROL
read snapshot (including the selected compatible embedding profile/named slot), and one OS shared lock on the pre-created
`views/<PhysicalGenerationId>/<PublicationSeq>.lock` file. PublicationSeq is exact and generation-local; it
resets only on a fresh never-reused physical generation.

## Pin protocol

The publisher creates and flushes a `(PhysicalGenerationId, PublicationSeq)` lock file before committing that
pair as current. A reader:

1. Holds the shared root guard, opens a short CONTROL read transaction, and reads the exact current physical
   generation and publication sequence `g`.
2. Opens the existing `views/<p>/<g>.lock` without `create`, and acquires its shared OS lock.
3. Opens a fresh CONTROL read transaction and reads the durable cleanup floor.
4. Continues only if it acquired the lock, the fresh snapshot still names physical generation `p`, and
   `g >= floor[p]`. Otherwise it drops both transactions and the lock, then retries against the current pointer.
   It never substitutes a fresh current snapshot while retaining a lock for another sequence/generation.

The first CONTROL read transaction is the snapshot backing `g`; the second transaction checks only whether
cleanup has fenced `g`. Retain the first transaction with the view for as long as exact saved evidence or an
unseen candidate lookup may need its old publication snapshot. Never create a view file during pinning, and
never reuse a `(PhysicalGenerationId, PublicationSeq)` path. Validate the exact nonnegative safe-integer range
before putting a sequence in Qdrant numeric payload or Range filters. At its upper bound, use a fresh physical
generation with sequence 0. A delayed first pin that rechecks after a generation switch is rejected, while
windows that completed their pin before the switch retain the old generation until they close.

This order closes the multi-process race. A reader that saw the old floor must have acquired its shared lock
before the publisher's later exclusive-lock attempt, so cleanup observes that pin. A reader whose lock attempt
loses to cleanup or whose floor check sees a newer floor drops the stale view and retries. If current metadata
advertises a sequence whose view file is absent, refuse the inconsistent view rather than create a replacement.

## Window ownership and resource cost

A request owns its view through work and terminal output. Same-session windows inherit that view. Continue may
still need unseen candidates and their old generation/evidence, so do not drop the read snapshot merely because
already-returned hits were spooled. It can be released only after no later candidate lookup needs the old
snapshot and every retained result has independent verified refs/bindings for expansion. Open does not copy the
whole catalogue to manufacture a window snapshot.

There is no arbitrary window TTL. An open long-lived window deliberately pins its redb read transaction,
Qdrant visibility interval, selected vector profile/slot and referenced source objects; redb cannot reclaim
overwritten pages needed by the snapshot, and object/Qdrant/profile cleanup may be deferred. Track and report
retained-page/object pressure. Closing the window releases the pins and wakes cleanup; drop performs no I/O. Versioned publication rows could later allow
shorter CONTROL snapshots, but W3 does not depend on that optimization.

No arbitrary epoch/route acquisition, renewal, sampled watermark or second pin catalogue. Whole-generation
cleanup waits for actual live references and unresolved targetable effects. No shared mutable view-manager lock
spans object/backend/output work. Local-object collection remains a separate stopped-root operation.
