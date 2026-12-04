# Published-view lifetime

The unused epoch-pin registry Rust package, continuation adapters, manifest and exclusive fixtures are removed.
The actual publication/query owner retains `(PhysicalGenerationId, PublicationSeq)`, a bounded immutable header
(profiles, publication counts and requested as-of-open summary observations), and one OS shared lock on the
pre-created `views/<PhysicalGenerationId>/<PublicationSeq>.lock` file. PublicationSeq is exact and
generation-local; it resets only on a fresh never-reused physical generation. Until W3c's complete published-row
audit and cutover, W3a also retains the matching CONTROL read snapshot. See [CONTROL's published-view read
lifetime](../../search-control-redb/FUNCTIONS.md#published-view-read-lifetime).

## Pin protocol

The publisher creates and flushes a `(PhysicalGenerationId, PublicationSeq)` lock file before committing that
pair as current. A reader:

1. Holds the shared root guard, opens a short CONTROL read transaction, and captures the exact current pair
   `(p,g)` plus its bounded published-view header.
2. Opens the existing `views/<p>/<g>.lock` without `create`, and acquires its shared OS lock.
3. Opens a fresh CONTROL read transaction and checks the current physical generation and durable cleanup floor.
4. Continues only if it acquired the lock, the fresh snapshot still names physical generation `p`, and
   `g >= floor[p]`. Otherwise it drops both transactions and the lock, then retries against the current pointer.
   It never substitutes a fresh current snapshot while retaining a lock for another sequence/generation.

After W3c cutover, release both pinning transactions once the current/floor check succeeds; keep their captured
header and the shared view lock. Every later CONTROL lookup uses a fresh transaction at that exact `(p,g)`,
selecting rows whose validity includes `g` or immutable content retained by that view. Close each transaction
before a wait, Qdrant RPC, retained-object I/O or output. W3a keeps the original transaction with the view until
the complete W3c audit and cutover; a partially converted query must not use short transactions. Never create a
view file during pinning, and never reuse a `(PhysicalGenerationId, PublicationSeq)` path. Validate the exact
nonnegative safe-integer range before putting a sequence in Qdrant numeric payload or Range filters. At its
upper bound, use a fresh physical generation with sequence 0. A delayed first pin that rechecks after a
generation switch is rejected, while windows that completed their pin before the switch retain the old
generation until they close.

This order closes the multi-process race. A reader that saw the old floor must have acquired its shared lock
before the publisher's later exclusive-lock attempt, so cleanup observes that pin. A reader whose lock attempt
loses to cleanup or whose floor check sees a newer floor drops the stale view and retries. If current metadata
advertises a sequence whose view file is absent, refuse the inconsistent view rather than create a replacement.

## Window ownership and resource cost

A request owns its root and view guards through work and terminal output. Same-session windows inherit those
guards and the captured `(p,g)` header. Continue may still need unseen candidates and their old generation,
evidence and source objects, so do not release the view lock merely because already-returned hits were spooled.
After W3c, reopen a short transaction at the same `(p,g)` for each later CONTROL lookup; the versioned published
rows and immutable references preserve that view while the lock prevents cleanup. W3a retains the original
snapshot until cutover. Open does not copy the whole catalogue to manufacture a window snapshot.

There is no arbitrary window TTL. An open long-lived window retains its root/view locks, Qdrant visibility
interval, selected vector profile/slot and referenced source objects. W3a snapshots and active full-validation
passes can pin redb pages until they close; after W3c cutover an idle window does not pin those pages. Object,
Qdrant and profile cleanup may still be deferred by the real view references. Closing the window releases the
pins and wakes cleanup; drop performs no I/O. Track and report retained object/Qdrant pressure without claiming
bounded storage under arbitrarily long windows.

No arbitrary epoch/route acquisition, renewal, sampled watermark or second pin catalogue. Whole-generation
cleanup waits for actual live references and unresolved targetable effects. No shared mutable view-manager lock
spans object/backend/output work. Local-object collection remains a separate stopped-root operation.
