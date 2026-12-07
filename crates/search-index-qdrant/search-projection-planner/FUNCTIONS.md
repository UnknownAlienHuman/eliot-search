# Projection — complete generations and per-source deltas

> **Retained policy: this package was removed. Page construction and point identity now live in the daemon
> publisher [published_corpus.rs](../../../bins/eliot-searchd/src/published_corpus.rs) and
> [CONTROL](../../search-control-redb/src/publication.rs). The rules below are canonical; the API is not.**

Projection turns prepared units into bounded uploadable pages and matching evidence bindings. It owns no
redb/Qdrant effect, publication state or recovery ledger. Keep it inside preparation/publication unless a
substantial independent algorithm justifies the package.

## Current assembler

Q1's actual assembler is [stage_source/stage_complete_page](../../../bins/eliot-searchd/src/published_corpus.rs)
with the [bounded CONTROL page codec](../../search-control-redb/src/publication/codec.rs).
It consumes verified saved UTF-8 descriptors, persists complete unit text, and checks both actual durable page
bytes and the bridge's real SDK encoded request size before persistence. Units are split between pages only.
Stage 2/3A point IDs are bound to their never-reused physical generation and collection-wide ordinal; collision/
contiguity and retained source/input/Prepared/unit/range bindings are checked by staging and the complete RO
graph validator. Stage 3B uses a distinct PublicationSeq and a per-physical-generation durable point-ID
high-water. Live point count is not the ID high-water. SourceId is never an ordinal.
No planner crate, full-plan object, vector or alias producer was restored.

## Current source seam

The baseline audit at `c8e38b6` found `plan_projection`/`PublicationAdmissionOwners` connected to fixtures rather
than a publisher; `PointSpec` discarded uploadable input for digests and cloned manifests. Recheck actual callers
at the code cut. Do not repair that proof protocol or preserve it through wrappers.

## Stage 2/3A assembler

Consume one complete captured inventory of preparation outcomes: exact source/prepared/ObjectRefs, explicit gaps,
unit text/ranges, selected structural context, physical profile and actual scope fields.

[Unitization](../../search-prep/search-unitizer/FUNCTIONS.md#representation-and-ownership) supplies one representation
with bounded descriptors, not another point model. Compose the selected retrieval text from those ranges into each
bounded page; no reparse or whole-document/per-unit string duplication. Derive backend IDs here, not in reusable
prepared artifacts. Bind the already-persisted prepared ObjectRef in evidence; never require a self-reference.

Stream bounded pages containing actual retrieval_text, required routing/filter payload and matching evidence.
A digest is not uploadable input. Validate complete selected outcomes and point/byte ceilings before effects;
an oversized source produces an explicit gap or build refusal, not silent partial-source completeness.

Derive deterministic collision-checked IDs within the never-reused physical generation. The key may include
generation, source/prepared identity, unit occurrence and role. Cross-generation continuity is unnecessary.
Sort/page only as required for deterministic build/readback; do not copy the whole corpus or create canonical
value trees, full-manifest caches or a baseline retain/close plan.

## Physical profile versus query scoring

The [lexical owner](../../search-lexical/FUNCTIONS.md) defines these separately:

- Physical profile: retrieval-text composition, tokenizer/index/resource settings and payload/filter schema.
  An incompatible physical-profile change creates a fresh generation; W5's compatible additive vector slots
  follow the bridge's explicit schema operation without changing text-point identity.
- Query scoring: request-time BM25 k/b. Changing only k/b does not change projection input, point identity,
  pending build, physical collection or durable current view.

The bridge owns vendor schema conversion. Baseline pages contain no sparse BM25 inference vectors, fixed local
avg_len or locally generated identifier aliases.

<a id="stage-3b--only-after-failed-stage-3a-budgets"></a>
## Stage 3B — complete replacement of changed sources

The [delivery sequence](../../../docs/implementation/README.md#3b-measured-incremental-publication) selects the
per-source delta in W3. A changed text projection has no retained unit occurrences: its exact old text point IDs
are the old source row's ordinal ranges (closed by range, no close-ID pages), and all new units stream into
durable `insert_pages` ([CONTROL delta lifecycle](../../search-control-redb/FUNCTIONS.md#w3c-table-layouts-and-delta-lifecycle)). Added sources have no text closes; removed, Empty and Gap outcomes have no text inserts.
Catalogue members still have source cards when empty, unsupported or unavailable. Close/replace a changed
metadata card by its exact ID in the same pending delta; a failed refresh can update its status while preserving
the prior served text projection. Remove the card only after confirmed removal of the source's last membership.
Unchanged sources keep their existing point IDs and evidence intervals. No unit/text/ordinal matching or `O(m log m)`
whole-delta map is needed.

Use a bounded descriptor cursor and one source segment/page at a time. The delta pages are fixed and sealed
before Qdrant effects, include exact point IDs and evidence, and survive restart unchanged. No source-size or
delta-size trigger may create an explicit gap or force a size-based whole-corpus rebuild. An incompatible physical
profile change still uses the complete-generation path. Content-derived prepared output or embeddings may be
reused only under a key binding all input bytes and output-affecting settings/model identity; every replacement
point still gets new identity/evidence for its source binding.

No custom per-source shards are used. Publication remains one physical Qdrant collection per physical profile,
with PublicationSeq validity intervals across its point updates.

## Removal and verification

Delete whole ProjectionPlan/manifest copies, dual diff maps, digest-only output, revision-bound scoring IDs and
fixture-only admission/codec APIs with callers. Keep source ranges and collision checks.

After code run minimal locked check/Clippy for actual preparation/publication/bridge/evidence consumers. Then
check complete/empty/gap inventory paging, deterministic IDs, exact payload/evidence and bounded memory. Stage 3B
adds duplicate/shift/reorder/context/replay cases.
