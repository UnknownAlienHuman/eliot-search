# Lexical retrieval — explicit Qdrant 1.20 physical and query profiles

> **Retained policy: this package was removed. The retrieval profile is implemented server-side by [the
> bridge](../search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md) through the Qdrant Code tokenizer and BM25
> text index. The rules below are canonical; the API is not.**

This owner defines the concrete lexical meaning consumed by preparation, publication and query. It does not own
source identity, publication state, scope, evidence or Exact. R052 removes hidden Qdrant defaults and separates
physical index schema from query-time BM25 scoring. The [bridge](../search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md)
owns `unit`/`name_unit` payload mapping and selected-scope filtering; the logical SourceCard and source-bound
metadata snapshot remain in CONTROL.

The former lexical Rust package is physically retired with its local analyzers, aliases, frozen profiles, sparse
encoders, numerical scoring and exclusive fixtures. This recipe remains canonical. The first publication caller
passes actual prepared-unit text directly; fixed SDK translation lives privately in the concrete bridge, without
a forwarding crate, profile registry or unused text composer.

## Physical text-index profile V1

The selected W4 physical collection uses one vectorless collection and two text fields, each on one point kind:

```text
retrieval_text  # body text on unit
name_text       # source-global metadata window on name_unit
```

Build the text index with every behavior/resource field explicit:

```rust
TextIndexParamsBuilder::new(TokenizerType::Code)
    .lowercase(true)
    .ascii_folding(false)
    .phrase_matching(false)
    .disabled_stemmer()
    .enable_hnsw(false)
    .memory(Memory::Cached) // selected W4 profile
    .bm25_scoring()
```

Stage 2's one-file profile used `Pinned`; W4 selects `Cached` for text/filter indexes. That resource-profile
change requires a fresh generation. Do not interpret the historical Stage 2 value as the selected large-corpus
profile.

Leave `stopwords`, `min_token_len`, `max_token_len` and `nested` absent and verify they read back absent. Do not use
the deprecated `on_disk` field.

Why every field is explicit:

- text indexes explicitly disable HNSW; only `scope_set_id` and `kind` payload indexes enable HNSW for the
  filtered semantic-vector lane, while other payload indexes disable it;
- index memory defaults to `Pinned`; W4 explicitly selects `Cached` for the text/filter profile;
- phrase matching would add a positional capability the baseline does not expose;
- stemming, stopwords, token-length clipping and ASCII folding can silently change identifier meaning;
- one-character identifiers and Unicode distinctions must not disappear through an implicit limit/normalization.

Apply the explicit Code text-index parameters to both fields. The physical profile includes field names,
tokenizer/normalization/index parameters, text composition, point payload/filter schema, ordinary shard count and
index residency. An incompatible physical-profile change creates a fresh never-reused generation; an old
collection is never reinterpreted. W5's compatible additive named-vector slots use the bridge's explicit
`CreateVectorName` operation and leave the existing text profile intact.

Stage 2 indexes only `retrieval_text`. W4 adds `name_text` on `name_unit` points, plus `kind`, `scope_set_id` and
`candidate_bucket` fields. These belong to the physical profile/readback. Do not append name metadata to body
text or silently claim that a legacy unit-only collection supports name search.

### Stage 3A resource profile

The selected W4 text/filter index memory is `Cached`. Set it explicitly instead of inheriting the server's
`Pinned` default. A different residency choice creates a new physical generation. The release matrix records
build/query latency, RAM/cache pressure and disk; it does not turn an unmeasured profile into a scale claim.

Stage 2 has one file and no candidate filter, so it creates only the text index. Stage 3A adds exact keyword/filter
indexes only for fields used by real source/path-kind filters. Set `enable_hnsw(true)` for `scope_set_id` and
`kind`, which participate in semantic HNSW filters; set it false for other payload indexes, including
`source_key` and `source_locator_key`. Use explicit `Cached` memory. Enable byte-prefix matching on
`source_locator_key` only for the component-boundary path-prefix query shape selected by scope compilation;
there is no tenant/access index.

## Retrieval text: no alias inflation

Each unit supplies one bounded `retrieval_text`: actual unit text plus finite selected structural context once.
Do not append snake/camel/acronym aliases.

Qdrant's 1.20 Code tokenizer:

- splits snake_case, SCREAMING_CASE, camelCase, PascalCase and acronym transitions;
- keeps letter+digit identifiers such as `utf8`, `sha256` and `x86` together where specified;
- indexes document subwords plus detached joined camel/snake identifier tokens;
- gives ranking queries both subwords and joined tokens when lowercase is enabled;
- gives full-text filter queries subwords only.

Therefore local aliases duplicate index terms, alter TF/document length and can degrade ranking. A measured
alternative text composition is a new physical retrieval profile and fresh generation.

W4 stores the logical SourceCard in CONTROL. At admission, capture a paged, source-bound metadata snapshot for
the basename, available extracted titles/authors and actual identifier fields. Keep fields distinct; do not
concatenate them without field boundaries. Split every complete field value into fixed-byte-work UTF-8 windows
and publish each as a `name_unit` with its exact metadata revision, field and range binding. This partition is
independent of the embedding model: a later E5 input window may subdivide a name unit for vector preparation,
but it must not redefine the lexical chunks. Page metadata and point publication; do not drop a long field or
cap the number of name units. An empty, binary or unsupported body still has a logical card and can produce
name units. Later W6/W9 heading and symbol names use their own location-bound name units rather than enlarging
the logical card.

Native Code tokenization supplies basename/title/identifier components; do not append locally generated aliases
that duplicate terms. Do not put membership-relative paths in `name_text`: one logical card may appear at
several different paths. Resolve exact full paths, exact basenames and path-prefix requests through the pinned
catalogue and selected membership, preserving every ambiguous match. A typo or near-spelling guarantee for
metadata names or paths is not supplied by this Code/BM25 profile; there is no fuzzy membership-path ranking.
Names stay off body `unit` text: repeating a filename on every body unit inflates BM25 term frequency. A
`name_unit` nomination maps to the logical card and metadata binding, never to a fabricated body excerpt or
body line range. Source paths/statuses remain source-bound metadata, not content-vector cache keys.

The selected Code profile disables stemming to preserve identifier meaning. It does not provide natural-language
morphology/stemming. Treat natural-language stemming and typo/near-spelling discovery as product gaps until an
explicit, measured producer/profile supplies them; do not silently replace the Code tokenizer or add a second
ranking engine here. W5's E5 semantic lane also searches bounded `name_unit` text, but it is not a guaranteed
spelling-correction feature and does not search membership-relative paths.

Punctuation-sensitive identifiers/operators/strings remain retained-source Exact. Code tokenization does not make
`C++`, `C#`, `::`, quoted text or exact byte/location predicates exact.

## Query-scoring profile V1

BM25 `k` and `b` are request-time parameters, not index schema. The first query profile fixes:

```text
k = 1.2
b = 0.75
```

Validate client-side before dispatch:

```text
k is finite and k >= 0
b is finite and 0 <= b <= 1
```

Changing only `k`/`b` does **not** rebuild the collection. Capture the exact scoring profile in the admitted request
and any resulting live window/diagnostics. Do not expose tuning fields until a real consumer/measurement requires
them. No baseline `score_threshold`: use bounded top-k because absolute BM25 scores vary by corpus/profile.

## Ranking and filter semantics

`TextQuery` is any-token BM25 nomination. Free query text is not parsed as Boolean, phrase or negation syntax.
Body BM25 applies to `unit.retrieval_text`; name BM25 applies to `name_unit.name_text`. Each lexical lane's IDF
base is all visible points of its matching kind in the pinned physical generation, independent of selected
collections, path, class and candidate bucket. This deliberately uses generation-wide, kind-specific
statistics; it does not claim selected-scope IDF. Candidate filters still enforce the exact selected scope and
validity view before results are nominated.

If the product later exposes typed required/excluded text clauses, Qdrant full-text filters use **all query
subwords in any order**. With Code tokenizer they do not use joined identifier tokens and are not exact identifier
or phrase predicates. Phrase filters require a separately selected positional profile; exact identifiers remain
Exact or an explicit exact keyword producer.

Keep four active lanes independent when W5 is available: body BM25 on `unit`, name BM25 on `name_unit`, body
semantics on `unit`, and name semantics on `name_unit`. In document mode, group each active lane by `source_key`
with `group_size=1` before fusion so a source with many points cannot occupy the whole first page. Use each
lane's returned group order as its rank; group ranks and point ranks are different and must not be mixed in one
RRF batch. The continuation owner uses a point-query saturation probe under the same query window, selector page
and bucket after grouped nominations; a short grouped page does not prove that its interval is exhausted. In
passage mode, use bounded independent point lists for body BM25/semantics and keep name-unit hits as separate
source-navigation results. Fuse the selected
per-lane ranks with Qdrant's default Reciprocal Rank Fusion formula: `sum(1 / (2 + rank0))`, where each rank is
zero-based; ties use the stable result identity (source key in document mode, point ID in passage mode).
Preserve each nominated point's lane membership/rank when output names a contributing signal. The fused score
alone does not reveal which lane supplied a point. Never infer signal provenance from excerpt words or a final
fused score, and do not compare fused scores from different continuation batches.

The window owner sends bounded UTF-8 query windows through every active lexical lane and records each exact byte
range. It must continue through the entire query input instead of truncating it. Each E5 lane additionally uses
the selected tokenizer to keep `query: `, special tokens and query text within 512 input tokens per window.
Document mode ranks source groups before RRF; it does not take a point prefix and deduplicate it. The query
result owner applies the existing source-class preference once after unit-weight RRF, deriving class only from
memberships that satisfy the request; class preference is not another lane weight. See the
[window owner](../search-query/search-continuation/FUNCTIONS.md#ranked-nominations-and-document-diversity) for
group-underfill probing, bucket continuation and point-list rank provenance.

## Scope and IDF

The [source-selection owner](../search-query/search-access/FUNCTIONS.md#bounded-scope-compilation) defines
candidate narrowing and explicit-empty behavior. The local IDF base is the pinned physical generation's visible
points of the matching kind, as stated above; selected collections and path/class/bucket predicates filter
candidates without changing those statistics. There is no session-access or tenant predicate to implement. All
candidate filter fields are indexed. BM25 statistics remain shard-local; the baseline uses one ordinary shard
and no per-source custom-shard portfolio.

## Visibility and response economy

Create/verify both text indexes before their corresponding point ingestion. Build with explicit `InsertOnly` and
`wait`, then verify schema, point payload/count and a deterministic `TextQuery` canary for each point kind that
has token-bearing text before publication commits the view. For a tokenless kind, prove tokenlessness from all
actual inputs; for a true zero-point kind, prove exact zero count plus complete saved inventory/evidence/schema.
Neither case uses a sentinel or treats an empty canary response as proof.

Query requests explicitly return no vectors and only the routing payload required for evidence lookup
(`source_namespace_id`, `source_id`, canonical `source_key`, point `kind`; point ID comes from the result). Do not
return `retrieval_text` or `name_text` as body excerpts. A `unit` resolves to retained body evidence; a
`name_unit` resolves to its exact source-bound metadata field/range and logical card. Neither the vector match
nor its metadata text authorizes a fabricated body quote or line range.

The text indexes do not create HNSW links. W5's separate MaxSim vector slot retains HNSW; the bridge owns and
reads back that vector-specific configuration and query settings. Pinned Qdrant 1.20 has a
[filtered multivector HNSW test](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/segment/tests/integration/multivector_filtrable_hnsw_test.rs)
and a [quantized multivector HNSW test](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/segment/tests/integration/multivector_quantization_test.rs).
Its [dispatch](https://github.com/qdrant/qdrant/blob/v1.20.0/lib/segment/src/index/hnsw_index/hnsw/read_view/dispatch.rs)
may choose a plain scan for small/unindexed segments, selective filters or exact queries. A bounded response
limit does not cap vector comparisons or other backend work. The selected semantic request uses
`exact=false`, `indexed_only=false`, `hnsw_ef=128` and quantization rescoring with oversampling 1.0; these
settings keep newly filled vectors eligible and prefer the indexed path but do not guarantee it. See the
[bridge's W5 slot profile](../search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#w5-named-vector-slots).

Qdrant text statistics and optimization can change observed ranking. Safe cleanup may retain closed points while
old views remain pinned. Do not promise immediate deletion or frozen BM25 scores.

## Remove with callers

Remove local postings/numerical BM25, sparse `qdrant/bm25` inference, fixed local `avg_len`, alias expansion,
frozen analyzer/qualification receipts, score-normalization profiles and duplicate encoders. Keep only a small
retrieval-text composer if real callers justify it; inline it otherwise.

## Focused verification

After code and minimal Rust 1.98 check/Clippy, verify exact schema readback including text HNSW disabled, payload
HNSW enabled only for `scope_set_id`/`kind`, `Cached` text/filter memory, disabled stemmer/phrase, absent
stopwords/length/nested and Code tokenizer subword/joined behavior. Verify bounded lossless `name_unit`
partitioning with exact metadata bindings, all-token filter behavior, k/b validation, no score threshold, minimal
payload/no vectors, kind-specific generation-wide IDF, source-distinct document nomination and its point-query
saturation probe, punctuation Exact separation, canaries only for token-bearing kinds, exact tokenless/zero-kind
readiness, and cold/warm resource cost. R052 changes docs only.
