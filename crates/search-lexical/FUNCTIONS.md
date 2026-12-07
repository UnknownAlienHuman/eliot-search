# Lexical retrieval — explicit Qdrant 1.20 physical and query profiles

> **Retained policy: this package was removed. The retrieval profile is implemented server-side by [the
> bridge](../search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md) through the Qdrant Code tokenizer and BM25
> text index. The rules below are canonical; the API is not.**

This owner defines the concrete lexical meaning consumed by preparation, publication and query. It does not own
source identity, publication state, scope, evidence or Exact. R052 removes hidden Qdrant defaults and separates
physical index schema from query-time BM25 scoring. The [bridge](../search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md)
owns `body`/`name`/`relation` payload mapping and selected-scope filtering. The logical SourceCard is a view of the
versioned source row and its paged catalogue metadata. Point evidence uses the existing tagged `Body | Name`
mapping: a name entry points to an exact catalogue page/field/range or a real Prepared source mapping, without
copying Prepared text into another evidence record.

The former lexical Rust package is physically retired with its local analyzers, aliases, frozen profiles, sparse
encoders, numerical scoring and exclusive fixtures. This recipe remains canonical. The first publication caller
passes actual prepared-unit text directly; fixed SDK translation lives privately in the concrete bridge, without
a forwarding crate, profile registry or unused text composer.

## Physical text-index profile V1

Point kinds are `body`, `name` and `relation` (earlier text and current code say `unit`, and the planned `name_unit`; the payload keyword values belong to the bridge recipe). The selected W4 physical collection uses one vectorless collection and two text fields:

```text
retrieval_text  # body text on body points
name_text       # name points: metadata window; relation points: target name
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

Stage 2 indexes only `retrieval_text`. W4 adds `name_text` on `name` points (W10 also on `relation` points) and
`scope_set_id`; W3c adds validity; `kind` and `source_key` come with whichever of W3c or W4 lands first; W3d adds
`candidate_bucket` (bridge
[tokens](../search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md#physical-profile-identity)). These belong to the physical profile/readback. Do not append name metadata to body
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

W4 exposes a logical SourceCard from the versioned CONTROL source row and its metadata-page root. At admission,
capture paged, source-bound fields for the basename, available extracted titles/authors and actual identifier
values. Keep fields distinct; do not concatenate them without field boundaries. Split every complete field value
into fixed-byte-work UTF-8 windows and publish each as a `name` with its exact catalogue revision, field and
range binding. The tagged name-evidence entry points to those immutable pages or, for a genuinely source-mapped
heading, to the exact Prepared reference/range; it does not duplicate the text. This partition is independent of
the embedding model: a later E5 input window may subdivide a name unit for vector preparation, but it must not
redefine the lexical chunks. Page metadata and point publication; do not drop a long field or cap the number of
name units. An empty, binary or unsupported body still has a logical card and can produce name units. Later W6/W9
heading and symbol names use their own location-bound name units rather than enlarging the logical card.

Native Code tokenization supplies basename/title/identifier components; do not append locally generated aliases
that duplicate terms. Do not put membership-relative paths in `name_text`: one logical card may appear at
several different paths. Resolve exact full paths, exact basenames and path-prefix requests through the pinned
catalogue and selected membership, preserving every ambiguous match. A typo or near-spelling guarantee for
metadata names or paths is not supplied by this Code/BM25 profile; there is no fuzzy membership-path ranking.
Names stay off body text: repeating a filename on every body unit inflates BM25 term frequency. A
`name` nomination maps to the logical card and metadata binding, never to a fabricated body excerpt or
body line range. Source paths/statuses remain source-bound metadata, not content-vector cache keys.

The selected Code profile disables stemming to preserve identifier meaning. It does not provide natural-language
morphology/stemming. Treat natural-language stemming and typo/near-spelling discovery as product gaps until an
explicit, measured producer/profile supplies them; do not silently replace the Code tokenizer or add a second
ranking engine here. W5's E5 semantic lane also searches bounded `name` text, but it is not a guaranteed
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
Body BM25 applies to `body.retrieval_text`; name BM25 applies to `name.name_text`. Each lexical lane's IDF
base is all visible points of its matching kind in the pinned physical generation, independent of selected
collections, path, class and candidate bucket. This deliberately uses generation-wide, kind-specific
statistics; it does not claim selected-scope IDF. Candidate filters still enforce the exact selected scope and
validity view before results are nominated.

If the product later exposes typed required/excluded text clauses, Qdrant full-text filters use **all query
subwords in any order**. With Code tokenizer they do not use joined identifier tokens and are not exact identifier
or phrase predicates. Phrase filters require a separately selected positional profile; exact identifiers remain
Exact or an explicit exact keyword producer.

The [continuation owner](../search-query/search-continuation/FUNCTIONS.md) is canonical for the active lane set,
document grouping before truncation, passage nominations, same-filter saturation probes, query-window and
selector-page progress, hash-bucket continuation, RRF/rank provenance and the source-class preference. This
recipe supplies only the lexical text-field, tokenizer and BM25 meanings used by those lanes; do not implement a
second ranking or progress policy here.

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
return `retrieval_text` or `name_text` as body excerpts. A `body` point resolves to retained body evidence; a
`name` resolves to its exact source-bound metadata field/range and logical card. Neither the vector match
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

After code and minimal check/Clippy, verify exact schema readback including text HNSW disabled, payload
HNSW enabled only for `scope_set_id`/`kind`, `Cached` text/filter memory, disabled stemmer/phrase, absent
stopwords/length/nested and Code tokenizer subword/joined behavior. Verify bounded lossless `name`
partitioning with exact metadata bindings, all-token filter behavior, k/b validation, no score threshold, minimal
payload/no vectors, kind-specific generation-wide IDF, punctuation Exact separation, canaries only for token-bearing
kinds, exact tokenless/zero-kind readiness, and cold/warm resource cost. The continuation recipe owns ranking and
progress integration checks. R052 changes docs only.

## Name windows, relation names and batches

Defaults, not ceilings; each is recorded in the generation's physical-profile record so a reader knows what built it,
and is configurable per build (changing one is a fresh generation of the affected kind):

| Parameter | Default | Rule |
|---|---|---|
| `name_window_bytes` | 4096 | A metadata field value, heading label, symbol name or relation name longer than this is cut into consecutive windows of at most this many UTF-8 bytes. Each cut is at a scalar boundary, preferring (within the last 256 bytes of the window) a boundary after a non-alphanumeric byte so Code-tokenizer tokens are not split; no overlap, no gap, no dropped tail. Every window is its own `name` point with exact field/range binding, so concatenating the windows reproduces the field |
| `point_batch` (B) | 128 points per InsertOnly call | The bridge's `MAX_PAGE_POINTS` today; the call is also limited by its request-byte page. Work is split into batches of B and every batch is `wait=true`; B bounds one request, never the number of points |

`relation` points: one point per RELATION record ([codec 2](../search-prep/README.md#prepared-codec-2)).
`name_text` by kind: code kinds 1–5 use the target name, followed on a new line by the `target_qualified` value when
present (a field boundary, not an alias); kind 6 `citation` and kind 7 `commit` use `target_path` (the cited or
changed path; never the `read_ref` or blob id, which are opaque digests). Each LINK record also becomes one
`relation` point (`relation_kind` `link`) whose `name_text` is the parsed destination. A relation name over `name_window_bytes` is windowed like any
name. The point's evidence is the RELATION record (origin range, kind, coverage), never `name_text`: a hit is a lead
to the use site, labelled `name_resolved`, `graph_resolved` or `unbound`. `unbound` records are projected too and
stay marked. Relation names stay out of body text for the same TF reason as file names. A record whose name text
is empty still produces its point with an empty `name_text`: Follow and incoming counts need every relation.
