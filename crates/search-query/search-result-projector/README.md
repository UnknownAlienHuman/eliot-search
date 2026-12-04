# search-result-projector — format verified evidence or disappear

This package is not a ranking, authorization, evidence or handle owner. It may format already ordered,
already verified body or metadata evidence into bounded public cards. If that transformation remains small, fold
it into the query handler and delete the package.

Read the [query cutover](../README.md), [evidence map](../search-candidate-validator/FUNCTIONS.md) and
[query-window map](../search-continuation/FUNCTIONS.md).

## Verified current source

`src/lib.rs` is 10,337 bytes. `project_candidate_set` receives a complete vector, re-sorts it by raw score,
receives already verified source bytes and an already minted `SearchSourceHandle`, applies limits only after
that work and returns the old handle-oriented result family. `verify_handle_target_binding` compares three
supplied IDs but resolves no handle or evidence.

Repository search finds the projector in its own source, an old swarm assignment and the indexed process
fixture; no normal product query caller was found.

## Target

Input is final-order, already resolved body or metadata evidence selected before body-source I/O:

```text
VerifiedEvidenceItem = VerifiedBodyEvidence | VerifiedNameEvidence

VerifiedBodyEvidence {
  stable unit/evidence identity
  source/revision/representation/body location
  excerpt copied from the verified retained source range
  final rank and optional branch contributions
}

VerifiedNameEvidence {
  stable name_unit/evidence identity
  logical source-card identity and source locator/status
  exact metadata snapshot revision, field and field range
  optional exact source/Prepared mapping when one exists
  final rank and optional branch contributions
}
```

Projection may:

- preserve input order exactly;
- enforce remaining item/encoded-byte limits before retaining output;
- truncate body excerpts according to the explicit response contract;
- format body evidence cards with the verified source excerpt and body location;
- format name evidence as metadata location/field evidence, clearly marked as metadata;
- sample bounded gap details while reporting aggregate omitted counts;
- attach optional `WindowItemRef(window_id, item_index)` supplied by the query-window owner.

Projection may not:

- compare or sort raw backend scores;
- resolve scope, manifests, handles or retained objects;
- mint tokens or lifecycle records;
- turn a `name_unit` or metadata field range into a body quote, source byte range or line range;
- claim that a metadata match proves body-content evidence;
- accept caller coverage/proof Booleans as authority;
- manufacture complete-negative coverage from top-k;
- rebuild another result identity or plan digest.

The logical SourceCard is stored in CONTROL, not as a duplicate Qdrant point. Bounded `name_unit` points map to
that card through exact source-bound metadata evidence. A name-only result remains useful for a binary, empty or
unsupported source: it reports the source locator/status and metadata field/range that matched. If an exact
source/Prepared mapping exists, expose it as a separate optional location; do not substitute it for the
metadata evidence that nominated the card.

## Removal

Delete `CandidatePublicMetadata`, mandatory `SearchSourceHandle`, handle-binding helpers, raw-score sorting,
old candidate-set envelopes and one-omission-record-per-rejection behavior with their callers. Change the
current protocol/result types directly; do not add a V3 projector family or forwarding adapter.

## Completion

Final retrieval order reaches output unchanged, output limits are charged before allocation/retention, body
cards contain the actual verified excerpt/location, name-result cards contain metadata location/field evidence without
a fabricated body excerpt, and paging/item locators are owned by the single `QueryWindow`.
