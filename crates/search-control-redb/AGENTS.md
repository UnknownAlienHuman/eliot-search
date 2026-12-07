# Working on root control

Preserve plain_control_meta, vendor redb 4.5.0, root initialization, read-only inspection, savepoint checks, empty-probe bounds, and incomplete-root discard behavior.

Current source namespace, locator index, and source rows live in the same control/control.redb file. Capture is read-only before file I/O. The short source-row transaction follows verified object readback and atomically compares the namespace, source ID, row revision, registration revision, and locator binding. New current tables are ordinary Current-root data; do not call the unfinished-root empty probe during source operations or introduce a second database.

W3/W4 move catalogue identity ahead of body acquisition in that same CONTROL file: persist SourceNamespaceId,
SourceId, locator and `(CollectionId, SourceId)` membership before reading. A member's retained Source/ObjectRef
and successful preparation head become optional; failed acquisition keeps the member with explicit status and no
synthetic reference. A later successful retain attaches to the same SourceId. Keep collection/source membership
many-to-many. SourceCard metadata is separate from text evidence; never pass a card as a body/source object.

Current preparation shares that database. Preserve idempotent settings selection, non-reset settings/outcome revisions and exact expected-outcome CAS including absence. Capture/uncertain observation stays natively read-only; object I/O and artifact decoding finish before outcome commit. Late Gap must not downgrade Ready for the same wanted binding. Source rows reject Prepared object tags. See [FUNCTIONS.md](FUNCTIONS.md) for the actual APIs.

Publication owns fixed source/page/evidence rows and a short current/predecessor-cleanup/pending-clear CAS in the same database. Advance wanted_corpus_revision atomically with real source/settings/outcome changes, never with staging or raw DB transaction IDs. Preserve generation and dispatch revisions against absence/attempt ABA. Validate the complete generation graph for publication/recovery acceptance, independent of user hits. Ordinary search pins bounded committed metadata and validates only returned evidence and retained objects; do not add a per-query corpus scan. Obtain decoder expectations from the same published snapshot, never latest preparation. Keep generation pages reference-only and no writer across object/backend I/O.

W3 replaces catalogue/object-size ceilings with ordered source cursors, bounded durable pages and disk-backed
spill; do not wrap a whole inventory/delta in page-sized RPCs. A pending delta (every changed source of one publication) records
each changed source's exact old point ranges and complete new pages ([layout](FUNCTIONS.md#w3c-table-layouts-and-delta-lifecycle)). Keep PhysicalGenerationId, generation-local checked PublicationSeq and
point-ID high-water separate. Pending dispatch state belongs in the existing publication tables; unknown
Qdrant effects remain unresolved and cannot be “undone” from readback alone.
