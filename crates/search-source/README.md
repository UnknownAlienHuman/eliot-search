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

<a id="w3b-scan-staging"></a>
### W3b scan staging

Today Index collects every selected locator in `BTreeMap<Vec<u8>, PathBuf>` (`record_index_file`,
native_root_command.rs:185-195, with the `INDEX_SOURCE_LIMIT` check at :192) and compares two such maps in
`verify_index_scan` (:407-420). W3b replaces the map with a scratch redb, in a new daemon module
`bins/eliot-searchd/src/scan_staging.rs`:

| Part | Shape |
|---|---|
| File | `<parent of the data root>/.eliot-scan-<32 lowercase hex random>.redb`, created with `create_new` and removed on drop, the same placement and cleanup as `ObjectMarks::scratch` (object_marks.rs:279-330). Never inside the root, never CONTROL |
| Table | `scan_files: TableDefinition<&[u8], &[u8]>`; key = exact native locator bytes from `source_locator_bytes` (current_source.rs:723), value = `[1]` (schema byte). The path is recovered with `source_path_from_locator` |
| Order and dedup | redb byte order of the key, the same order as today's `BTreeMap<Vec<u8>, _>`; inserting an existing key is a no-op (today's `or_insert_with`) |
| Writes | inserts commit every `SCAN_BATCH = 4096` keys (a working-set default) and once at the end of the walk |
| API | `ScanStaging::create(scratch_dir, deadline, cancel)`, `insert(&mut self, locator: &[u8])`, `contains(&self, locator: &[u8]) -> bool`, `page(&self, after: Option<&[u8]>, rows: usize) -> Vec<Vec<u8>>` (cursor = last key, exclusive), `same_keys(&self, other: &ScanStaging) -> bool` (walks both in pages and compares), `len(&self) -> u64`, `close(self)` |

The Index flow keeps its order with these replacements: `scan_selections` fills staging A; `verify_index_scan`
fills staging B and calls `A.same_keys(&B)`; `confirmed_removals` uses `A.contains(locator)` per CONTROL page;
`preflight_current_sources(observed, removed)` takes no selected list
([CONTROL paging](../search-control-redb/FUNCTIONS.md#w3b-paged-catalogue-and-capture)); the retain/prepare loop
walks `A.page(..)`; the final `verify_index_scan` fills a fresh staging and compares again. `INDEX_SOURCE_LIMIT`
is deleted. Memory is one page of locators plus one source in flight.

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
publication and truthful status contract.

<a id="source-status"></a>
**Source status** (W4), derived from the published source row and shown as `source.status` on
[`source_location` items](../search-provider-protocol/FUNCTIONS.md#items):

| Status | Published source row |
|---|---|
| `ready` | retained Source, nonzero length, Ready preparation outcome |
| `empty` | retained zero-byte Source with its Ready outcome (a complete zero-unit artifact) |
| `unsupported` | retained Source whose preparation Gap is a content refusal: binary content (`PREPARATION_BINARY_CONTENT`) or invalid UTF-8 |
| `preparation_gap` | retained Source with any other Gap: execution ceilings, producer failures, `PRODUCER_CRASHED` |
| `acquisition_failed` | no retained head: observation or acquisition failed (inaccessible path, unsupported native identity, read failure) |

A published row always has one of these: a retained head has a Ready or Gap outcome before publication. Catalogue reconciliation and wire shape belong to the [central
plan](../../docs/implementation/README.md#w3), not this value/acquisition owner.

<a id="collections-registration-membership-and-class"></a>
## Collections: registration, membership and class

Current code has no collection registry and no `CollectionId`: Index admissions are one root-wide union, and the
source class is computed in [published_corpus.rs](../../bins/eliot-searchd/src/published_corpus.rs)
(`source_class`/`classify_path`) from the absolute path of the source. That heuristic misclassifies a project that
lives under a `vendor` directory (every file becomes `Vendor`). Target shape:

| Surface | Behavior |
|---|---|
| `eliot-search collection add NAME PATH` | Allocates a `CollectionId` (128-bit random from the OS source, as SourceId), stores NAME and the root locator, and admits PATH (a directory tree or one file) through the same admission as `index PATH`. NAME is non-empty, has no control characters and is unique after Unicode lowercase; duplicates fail. Prints the id (canonical lowercase hyphenated UUID text, as source IDs on the query wire), name and root. |
| `eliot-search collection rename OLD NEW` | Changes only the name in the same row; id, membership and points are untouched. |
| `eliot-search collection remove NAME` | Deletes the collection row and its memberships under one CONTROL guard. A source with no remaining membership leaves the selected inventory for new generations; retained objects stay until maintenance; user files are never touched. |
| `eliot-search collection list` | One JSON object per line: `{"id": "<uuid>", "name": "...", "root": "<native path>", "namespace": "<uuid>"}` (canonical UUID text). |

CONTROL table `collections` (the [CONTROL recipe](../search-control-redb/FUNCTIONS.md) owns key/row bytes and the
CAS; logical shape here): key = `CollectionId`; value = `{name: UTF-8, root_locator: native path bytes,
member_namespaces: [SourceNamespaceId], revision: u64}`. The name is an editable label and never a key. The first
entry of `member_namespaces` is the data root's file namespace; each `history add` appends one history namespace
(below). `collection list` prints the first entry as `namespace`.

Membership row: `(CollectionId, SourceId, collection_relative_locator, class)`. Overlapping collections resolve one
SourceId and several rows. The collection-relative locator is the native path below the collection root, never an
absolute path.

**Class rule** (computed from the collection-relative path when the membership is written; stored on the row):

| Class (existing `SourceClass` in [model.rs](../search-index-qdrant/search-qdrant-bridge/src/model.rs)) | Rule, first match wins, ASCII case-insensitive |
|---|---|
| `Vendor` | any directory component of the relative path (the final file name excluded) equals `vendor` |
| `Documentation` | extension is `md`, `markdown`, `rst` or `adoc` |
| `Primary` | everything else, including an unparsable locator |

The collection root and its ancestors do not take part, so a collection located inside a `vendor` directory keeps
its own files `Primary`. Change `classify_path` to take the relative path and `source_class` to strip the membership's
root first. W11 adds a fourth class `History` that is assigned only to sources of a history namespace (never by path); its
ranking factor is 0.65 and the scope value is `history`.
A different rule is a new rule version and rewrites membership rows through ordinary reconciliation.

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

<a id="history-acquisition"></a>
## History acquisition (W11)

Each commit is one source in a per-repository history namespace. Implementation: the Rust `gix` crate (at least the
inspected 0.91, [register](../../docs/audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#code-and-history-donors)); no
`git` executable, no child process. Source class `History`; the locator is the bytes `git:<oid hex>` in that
namespace's locator index (not a path).

**Selection.** Explicit per repository root, separate from the tree walk (which still excludes `.git`):

| Command | Behavior |
|---|---|
| `eliot-search history add COLLECTION PATH` | PATH must be a work-tree or bare repository root. Allocates a history `SourceNamespaceId` for it, records it in the collection's `member_namespaces` list, and admits its commits |
| `eliot-search history remove COLLECTION PATH` / `history list` | Detach (sources leave the inventory like `collection remove`) / one JSON line per repository with namespace, root, refs and last tip |

**Dependency.** `gix` in `bins/eliot-searchd/Cargo.toml` with `default-features = false, features = ["blob-diff",
"sha1"]` (add `sha256` when a SHA-256 repository must be read); `gix::diff::Rewrites` is re-exported, so no
separate `gix-diff`. No network, credential or worktree-mutation feature. If `cargo check -p eliot-searchd` needs
another feature for the calls below, add it here in the same change. The choice and its evidence are recorded in
the [donor register](../../docs/audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#code-and-history-donors); this
project has no separate dependency-policy file, and the register is where dependency decisions go.

**Reading.** Before opening, read `<git dir>/objects/info/alternates` if it exists: any entry that resolves outside
the repository's own directory refuses that repository with `HISTORY_ALTERNATES_EXTERNAL` (gix follows alternates
on its own, so the check comes first). Then `gix::open_opts(path, gix::open::Options::isolated())` (no system,
global, user or environment config). No hooks run on read; no filters, textconv or diff drivers apply, because only
objects are read, never worktree files or attributes. Changed paths come from
`repo.diff_tree_to_tree(parent_tree, commit_tree, gix::diff::Options::default().with_rewrites(Some(gix_diff::Rewrites::default())))`
(gix 0.91, `repository/diff.rs`), which reads objects only. No network ever. Shallow boundaries
and missing (partial-clone) objects are reported as gaps `HISTORY_SHALLOW_BOUNDARY` / `HISTORY_OBJECT_MISSING`
naming the commit; a reached-but-absent parent never ends the walk silently.

**Incremental, paged.** CONTROL keeps `(history namespace, ref name bytes) → last recorded tip oid` for
`refs/heads/*`, `refs/remotes/*`, `refs/tags/*` (peeled) and `HEAD`. A run walks from each current tip and stops a
branch at a commit that is already a source. Pages: default 1000 commits per CONTROL transaction (configurable);
no count cap. A rewritten ref leaves old commits as sources and moves the tip row; nothing is deleted.

**Canonical commit record.** The retained Source bytes of a commit, UTF-8 unless the message/ident bytes are not:

```text
commit <oid hex>\n
parent <oid hex>\n                       (zero or more, in commit order)
author <name> <email>\n                  (as `Name <email>` in the commit, angle brackets kept)
author-date <RFC3339>\n                  (commit's own offset, seconds precision: 2026-11-02T10:11:12+02:00)
message-length <decimal byte count>\n
\n
<message bytes exactly as stored>\n
\n
<status>\t<blob>\t<path>[\t<old path>]\n  (zero or more, sorted by path bytes)
```

`<blob>` is the new blob id in lowercase hex (40 hex for SHA-1, 64 for SHA-256 repositories), or `-` for `D`.

`message-length` is the one line beyond the minimal header: it makes the message/path boundary unambiguous when
the message contains blank lines. The `\n` after the message belongs to the format, not the message. Status is one
of `A`, `M`, `D`, `T` (type change) or `R` (rename; `old path` present). A merge lists changes against its first
parent; a root commit against the empty tree. A rewrite reported by the diff above is `R`; anything it does not
pair stays `D` and `A`. Bytes are stored losslessly: a non-UTF-8 message, ident or path stays as bytes in the
retained object (Raw Exact works) and preparation records the ordinary InvalidUtf8 gap with the detail
`HISTORY_NON_UTF8`; a path containing TAB or LF is likewise a gap (`HISTORY_PATH_NOT_REPRESENTABLE`) and its line is
omitted. The commit's own identity is its oid in the record and locator, not the source digest.

**Preparation and relation points.** A commit source gets `structural_profile` 3 at admission. Its producer
(`producer` 6) parses the record and writes one RELATION kind 7 (`commit`, `coverage` 4) per path line, with the
field use of the [codec's per-kind table](../search-prep/README.md#prepared-codec-2); each becomes a Qdrant
`relation` point with `path_key` = the path and `blob_id` = the new blob id (absent for `D`). No gix call happens
after acquisition.

**Binding a file revision to a commit** (at Follow time). ELIOT computes the git blob id of the retained file bytes
by streaming `"blob <len>\0" + bytes` through SHA-1 (SHA-256 when the repository's object format is sha256). The
file's commits are the `commit` relation points in the pinned view whose `path_key` is the file's
repository-relative path, newest `author-date` first (read from each result's retained commit record, page by
page). A point whose `blob_id` equals the computed id is `blob_bound` (that
commit produced exactly these bytes); the others are `path_only`. No equal id at all, for example under
autocrlf or a clean filter (the working-tree bytes differ from the stored blob), leaves every result `path_only`
with that cause, never a guess. The lookup is paged with the query's deadline and continuation and makes no claim
for content the repository never stored.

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
