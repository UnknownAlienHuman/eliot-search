# Sources — one retained-body path

S1 connects one explicitly selected local file through a stable opened-handle read, immutable plain storage, and a guarded current source row. The CLI reports the source identity, ObjectRef, native file key, revisions, and verified retained readback only after the row commit. Exact-source gates and native coverage are recorded in the [work register](../../docs/audit/ANALYSIS_REGISTRY.md#evidence-status).

The connected operation is:

explicit file selection → read-only source-row capture → one bounded same-handle read → plain ObjectRef publication and byte readback → one source-row CAS in control/control.redb → factual CLI result

The current operator route uses an already-initialized root and an operator-owned local Qdrant endpoint:

    eliot-search index "C:\example\repo" --data-root "C:\example\root" --qdrant-url http://127.0.0.1:6334
    eliot-search index --data-root "C:\example\root" --qdrant-url http://127.0.0.1:6334
    eliot-search search --query "identifier" --data-root "C:\example\root" --qdrant-url http://127.0.0.1:6334

W2 will use the packaged root-owned Qdrant when no explicit URL is supplied. An explicit `--qdrant-url` remains
connect-or-error and never falls back to the managed server; see the [W2 process owner](../../docs/implementation/README.md#w2).

index PATH admits and refreshes only that File/Tree. A new process's bare index reloads all admissions and
refreshes their unique union; explicit File wins over Tree ignores. It uses typed retain/preparation/publication
helpers under one guard/deadline, without UUID assembly. Tree walks exclude .git/data-root paths; links and
incomplete observations refuse the current refresh. No admissions means INDEX_SELECTION_REQUIRED; old
retain-file rows are not promoted. The lower-level commands remain available:

The actual retained-file commands, using an already-current root, are:

    eliot-search retain-file --file "C:\example\input.txt" --data-root "C:\example\root"
    eliot-searchd --retain-file --source-file "C:\example\input.txt" --data-root "C:\example\root"

These are placeholder paths. The CLI uses the existing owned daemon child; it does not open the source itself.

Current code caps one source read at 8 MiB and has catalogue count/byte limits. A real empty file is retained as
a zero-length object. Missing files, unsupported native identity, changed handles, corrupt objects, unsupported
control schemas, and stale CAS outcomes are errors. W3 removes the source/count ceilings through streamed
inventory and segmented immutable objects; keep the same-handle identity and verified-byte contract, without
replacing the current constants with another corpus ceiling. The transport's 8 MiB frame remains a page size.

For W3 acquisition, open each selected file once and keep that handle through EOF. Capture native file identity,
length and change metadata from the handle before reading; stream bounded chunks from that handle into the
segmented object writer, then compare identity, length and change metadata from the same handle after EOF. A
short read, growth beyond the observed length, read error or changed observation leaves a typed changed or
unavailable outcome. Only after the final same-handle check and immutable object verification may the daemon
install the Source head in CONTROL. A failed check may leave unreferenced immutable segments, but cannot publish
them as current source evidence. These observations detect reported changes; they do not provide an atomic
filesystem snapshot or promise snapshot isolation against concurrent writers.

Index exclusion resolves data-root/candidate filesystem paths for containment. This does not canonicalize or
replace stored native locator identity/SourceId. Catalogue writes/preflight and publication reads enforce the
current count/byte bounds, including locator bytes; bounded legacy reconciliation is not a live query repair.
W3 replaces those bounds with paging/segmentation, not a new maximum. The Unix OsString import correction alone
is not Unix runtime qualification.

## Catalogue, collections and source outcomes

`CurrentSourceRecord` is the retained source head: a source identity, verified native file key, immutable Source
ObjectRef and row guards. It is not the catalogue and it does not record named collection membership. Current
Index admissions are one root-wide selected union; there is no current user-visible collection registry.

W3/W4 add the catalogue and named membership contract. Each named collection has a stable `CollectionId`
assigned at registration; its display name can change without changing that ID. Membership records carry the
root-relative locator and source class for that collection. Collections may overlap: within one data root's
source namespace, resolve a selected source once and attach its one declared SourceId to each matching
collection membership. Bodies and Qdrant points are not cloned merely to represent several memberships. A
shared physical Qdrant collection indexes the selected union. Compile scope through the scalar `scope_set_id` and
authoritative paged membership catalogue described in
[bounded scope compilation](../search-query/search-access/FUNCTIONS.md#bounded-scope-compilation): use bounded
source selectors for the selected union, and translate a precise path prefix into a backend path predicate only
when the filesystem-root plus collection-relative locator equality is proven. IDF remains fixed to all visible
points of each point kind; collection selection narrows source candidates without changing that population. The
source namespace is data-root-scoped, not newly minted for each collection directory: a matching path or content
digest in an independently registered namespace is not the same SourceId and is not globally deduplicated by
path, native key or content.

Resolve scoped exact paths, basenames and directory components/prefixes against the selected published
membership indexes, never draft current rows. SourceCard is a projection of the published source row; its
catalogue fields and exact Prepared metadata/structure retain their existing owners. Bounded Qdrant name units
index those fields, not the union of collection-relative paths. One tagged evidence lookup preserves each
original field/range binding; no duplicate Prepared-name store, whole-card payload or fake
body reference is needed. A source's membership in A cannot make a B-only path token an A path match; preserve which catalogue
membership supplied a location separately from the global name signal.

The catalogue must also preserve every selected source and its membership when there is no retained body: for
example, an inaccessible path, unsupported native identity or source acquisition failure. These are
metadata-only catalogue states, not a fabricated Source ObjectRef, an empty source, or a citation. If bytes
were retained but text preparation is unsupported or failed, the source card may bind the real Source ObjectRef
and report that status, but it still has no text excerpt or Read range. Keep source observation, acquisition
failure, unsupported representation and preparation Gap distinguishable. A partial/inaccessible
inventory does not prove deletion; preserve prior membership and state it as stale/unavailable. Remove unseen
members only after a complete authoritative observation. A failed source/subtree must not discard independent
complete observations. Current Index abort behavior is current implementation; W3/W8 define the per-source
publication and truthful status contract. Catalogue reconciliation and wire shape belong to the [central
plan](../../docs/implementation/README.md#w3), not this value/acquisition owner.

## Identity and current state

- **Current S1:** native retention generates SourceNamespaceId from the operating-system random source on the first successful source commit and independently generates SourceId. Served-baseline import preserves the archived portable identities.
- **Planned W3/W4:** root/registration establishes SourceNamespaceId before body acquisition, and catalogue admission assigns/persists SourceId before reading the file. A successful retain attaches its source head to that same ID; a failed acquisition preserves the selected member and typed processing state without inventing an ObjectRef. No second pre-body identity is introduced.
- The locator index maps native path bytes to SourceId; the path never becomes the ID.
- NativeFileKey records the opened file's platform identity. It is neither SourceId nor content identity.
- ObjectRef uses format version, source kind, exact byte length, and the maintained BLAKE3 digest.
- The current row and registration revisions guard stale completion atomically. Replacing a head never deletes its old immutable object.
- The original acquired buffer supplies the object writer through a byte slice. No mutable source path is reopened for retention.

The byte-slice handoff above describes the current bounded reader. W3 replaces it with the same opened-handle
stream described above; it must preserve the final stability check before the guarded CONTROL update and must
not claim an atomic snapshot.

Import preserves served Source/preparation revisions, refs/settings/outcomes, including a valid older input binding.
Imported NativeFileKey is historical evidence, not proof of a live destination file; no File/Tree admission is
created. The [import consumer](../search-runtime/search-retention/FUNCTIONS.md#explicit-restoreimport-into-a-fresh-destination)
uses retained objects and never re-prepares merely to copy the baseline.

A stale source-row or registration guard preserves the newer logical current row and its immutable object. The rejected object may remain unreferenced. A stale writable transaction need not preserve physical control.redb bytes. Read-only capture and pre-write observation/refusal are separate boundaries.

read_object uses the addressed retained bytes even after the live source changes. Missing or corrupt objects fail; the reader does not fall back to the live path or recreate the object. S1 native evidence includes a directory-junction refusal; the regular-file symlink case was NOT_RUN because Windows returned privilege error 1314. S1 registration-only stale-CAS coverage uses an external fixture transition, not an implemented unregister/re-add command.

## Retained-only preparation

P1 adds one separate command through the existing owned child:

    eliot-search prepare-source --source-id UUID --data-root "C:\example\root"
    eliot-search prepare-source --source-id UUID --unit 1 --data-root "C:\example\root"

Use the SourceId returned by retain-file. The daemon resolves the current source and selected settings in CONTROL, reads the verified retained Source ObjectRef, calls prepare_utf8, stores the complete Prepared artifact and decodes its retained bytes before guarded current-outcome installation. It emits one complete selected stored unit with actual text/ranges. The original pathname may have changed or disappeared; it is never reopened. Retain-file does not automatically prepare.

PreparationSettings affects output identity; fail-only execution ceilings do not. Settings selection is idempotent and prepare-source preserves an existing selection. Empty UTF-8 produces a complete zero-unit artifact; binary/invalid UTF-8 and current execution-ceiling refusals are distinct bound Gaps. W3 removes arbitrary source-size ceilings using streaming and segmentation; unsupported syntax and actual resource/I/O failures remain explicit status, not empty success or silent omission. Missing/corrupt retained objects, stale completion, cancellation and deadline remain errors. A missing/corrupt current Ready artifact is never rebuilt implicitly.

[Unitizer](../search-prep/search-unitizer/FUNCTIONS.md) owns the complete artifact and borrowed decoder; [CONTROL](../search-control-redb/FUNCTIONS.md#current-preparation) owns settings/outcome revisions and atomic expected-outcome CAS.

## Prepared corpus publication

    eliot-search publish-prepared --qdrant-url http://127.0.0.1:6334 --data-root "C:\example\root"
    eliot-search search --query "identifier" --qdrant-url http://127.0.0.1:6334 --data-root "C:\example\root"

Current code requires the operator to start local Qdrant (stable 1.20 or later). W2 supplies it on demand when
no explicit URL is configured. Q1 captures all retained sources and matching
preparations, publishes actual saved unit text, verifies the backend and checked canary, and installs current
plus a complete validated evidence snapshot. A source/settings/outcome mutation advances the shared non-reset
wanted guard atomically. Reference pages contain no text; publication hydrates each source's saved Prepared
object across adjacent pages per pass and returns generation state/counts, without user-query options.
The separate read-only search command verifies returned evidence and full units against Source/Prepared objects
from the same published snapshot; absent original paths or newer preparation do not replace that binding.
See [publication](../search-index-qdrant/search-publication/FUNCTIONS.md#current-q1-consumer) and
[evidence](../search-query/search-candidate-validator/FUNCTIONS.md).

R1 explicit index/refresh now uses these owners. Identical native key/ObjectRef preserves the logical head;
a changed key updates it even for identical bytes. Only confirmed in-scope absence removes the source from the
current selected inventory for new generations; admission/kind, retained objects and pinned evidence remain
for later re-add. An ignored but present file is not removal. Outside rows remain; inaccessible/partial
inventory cannot confirm absence. This is current admission/index behavior; W4 named collection membership is
a separate many-to-many catalogue relation.
Unrelated legacy unprepared rows still fail full publication rather than being prepared or omitted implicitly.
Admission/reload and foreground watch are implemented. Watch accepts no PATH and refreshes these saved
selections in one owned Index child at a time, with cleanup before the next interval. R1 acceptance and
unclaimed recovery/convergence/lifetime boundaries belong to the exact scopes in the
[work register](../../docs/audit/ANALYSIS_REGISTRY.md#evidence-status); do not infer universal qualification.
W8 replaces that foreground polling loop with observation of the same elected root worker used by CLI/MCP;
leaving a watcher does not stop the shared worker or create a competing reconcile owner.

## Ownership

| Responsibility | Owner |
|---|---|
| Explicit no-execute file acquisition and native identity | [Safe reader](search-safe-reader/FUNCTIONS.md) |
| Plain immutable bytes and verified object readback | [Object store](search-revision-store/FUNCTIONS.md) |
| Current source/ObjectRef/settings values | [Source values](search-source-registry/FUNCTIONS.md) |
| Namespace, locator index, source/preparation CAS in control/control.redb | [Control](../search-control-redb/FUNCTIONS.md) |
| Exact UTF-8 and complete artifact/unit ranges | [Materializer](../search-prep/search-materializer/FUNCTIONS.md), [Unitizer](../search-prep/search-unitizer/FUNCTIONS.md) |
| Root exclusion and shared no-clobber publication | [Root](../search-runtime/search-runtime-owner/FUNCTIONS.md) |
| Actual daemon and CLI caller | [Daemon](../../bins/eliot-searchd/FUNCTIONS.md), [CLI](../../bins/eliot-search/FUNCTIONS.md) |
