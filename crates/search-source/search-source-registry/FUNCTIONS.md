# Source and preparation values

## Current types

| Type | Responsibility |
|---|---|
| CurrentSourceRecord | Persisted current source identity, locator, native file key, ObjectRef, row revision, and registration revision. |
| ObjectRef / ObjectKind | Version 1, Source (tag 1) or Prepared (tag 2), maintained BLAKE3 and exact byte length. Source rows accept only Source references. |
| NativeFileKey | Exact Unix device/inode or Windows volume/file-index pair. Unsupported native IDs are not replaced with path or digest guesses. |
| PreparationSettings | Settings owner. Output-affecting UTF-8/unitizer versions and preferred/hard unit byte sizes, shared by CONTROL and unitizer. Prepared codec 2 adds `structural_profile`, `extraction_profile`, `relation_profile` (`u16`, default 0), see [the field table](../../search-prep/README.md#settings-fields). |

search-control-redb owns table definitions, random ID creation, locator lookup, row encoding, and the atomic CAS. This crate supplies no registry, journal, compatibility codec, admission receipt, history, or replay API.

Current preparation versions are 1/1 (`is_supported()` requires them and the size relation; it also accepts only profile ids known to the build), with 0 < preferred_unit_bytes <= max_unit_bytes <= 65536. Defaults are 16384/65536 bytes. Fail-only execution ceilings belong to PreparationLimits in the unitizer and do not change successful artifact identity. Current code also supplies the 8 MiB Source limit and the 397312-byte complete-unit JSON response bound consumed by both binaries. W3 removes the source-body ceiling through segmented objects and replaces complete-unit response caps with paged range delivery; these current constants are not limits on admissible corpus size. The unitizer continues to report actual unsupported syntax or resource/I/O failures explicitly. This crate owns no preparation encoder, object writer or durable settings/outcome revision.

MAX_PUBLICATION_RESPONSE_BYTES is 64 fixed-field evidence hits at 2048 serialized bytes each plus 4096 bytes
of generation/framing metadata: 135168 bytes. Both binaries consume this bound. Publication metadata carries
no unit text; U1's later framed text budget is a separate actual consumer.

## Concurrency contract

**Current S1:** the source namespace and SourceId are generated from the OS random source and persisted with the first successful source commit. A path locator indexes a stored SourceId but does not determine it. A retained-row update advances row_revision and checks both row_revision and registration_revision in the same redb write transaction. IDs are not inferred from content or native file keys. Current S1 has no removal operation.

**Planned W3/W4 identity transition:** root/registration establishes and persists the root's SourceNamespaceId before source body acquisition. Catalogue admission allocates and persists the stable SourceId and collection membership before reading the file. Acquisition, preparation and publication outcomes update that same member identity; a successful retain attaches a current retained head to the same SourceId, and an acquisition failure keeps the member with no Source ObjectRef. Do not create a second pre-body/member ID or infer identity from content, native file key, class or collection display name. Overlapping collections in one namespace resolve to one SourceId and multiple membership records. Independently registered namespaces remain distinct.

## Catalogue and membership boundary

The current `CurrentSourceRecord` describes a retained source head only. It requires a verified native key and
Source ObjectRef, so it cannot represent a selected but inaccessible source without inventing a body reference.
It also has no collection ID, class or membership paths. Current Index admissions resolve to one root-wide
selected inventory. W3/W4 catalogue admission gives a selected member its stable SourceId and membership first;
the retained source head is optional and is attached after successful acquisition.

W3/W4 assign each named collection a stable `CollectionId` independent of its editable display name, and store
many-to-many collection/source membership with root-relative locator and source class per membership. Within
one registered data-root namespace, the same declared source identity is represented once even when several
collections select it; one shared physical Qdrant collection indexes that union, and query predicates preserve
the exact requested membership. A separate data root has a separate source namespace; collection directories
inside one data root share that namespace. This crate does not promise
cross-root path/content deduplication. The catalogue owner must carry metadata-only selected sources and typed
observation/acquisition/representation/preparation outcomes separately from the optional retained head and
`ObjectRef`, while keeping the one SourceId allocated at admission. Those durable catalogue values and
transitions belong to CONTROL and the W3/W4 plan, not to this
values-only crate. Do not add unconsumed value types here ahead of their concrete callers.

## Settings additions (Prepared codec 2)

Add to `PreparationSettings` in this crate: `structural_profile: u16`, `extraction_profile: u16`,
`relation_profile: u16`; `Default` sets all three to 0 and the existing four fields keep their values. Encoding is
the existing 12 bytes followed by the three `u16`, 18 bytes, in the artifact header, the CONTROL current-preparation
row and the object-mark row; each reader keeps accepting the 12-byte form (fields 0). Profile ids and their meaning
are defined in the [preparation recipe](../../search-prep/README.md#settings-fields); this crate only holds the
values and the support check. The class rule is not here: it belongs to the catalogue
([collections](../README.md#collections-registration-membership-and-class)).
