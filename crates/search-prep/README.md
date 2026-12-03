# Preparation — one retained input, one reusable result

<a id="preparation--one-derived-product-one-structural-unitset"></a>

Preparation produces source-backed text and ranges. It owns no object store, Qdrant effect or query session.
[Delivery order](../../docs/implementation/README.md#delivery-sequence) selects what to implement now.

## Connected baseline

```text
retained ObjectRef → verified owned bytes → one materialization → unit ranges
→ one bounded prepared encoding → shared object writer → guarded current outcome → publication
```

Start Stage 2 with one explicitly selected UTF-8 text/code file and unchanged text. Line-preferred ranges are
sufficient; an AST, structural manifest, tokenizer/model or old/new occurrence matcher is not a prerequisite.
Other formats join when their actual retained-input → preparation → evidence path is connected. Do not claim
support from the presence of a parser alone.

## First structural producer

The first guide-to-evidence outcome needs Markdown headings/sections and explicit links in the existing
preparation owner, connected to the direct reader and scoped path resolver. The
[inspected pulldown-cmark donor](../../docs/audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md#markdown-offset-iterator-released-fix-not-yet-adopted)
provides pull events with source byte ranges; it is not currently installed.

Current PreparedUtf8 v1 stores text and unit ranges, and its decoder rejects trailing bytes. Add structure through
an explicit artifact-version change in the existing unitizer/codec, preserving old text reads. Old artifacts have
unavailable structure until the selected source is upgraded and prepared again; ordinary Index currently reuses
its matching Ready outcome. A codec change alone will not regenerate it.

Add one structural-profile field to the existing PreparationSettings: 0 means no structure/legacy, and 1 selects
the first Markdown producer profile. That profile versions the donor/options and stored-record semantics;
utf8_version and line_unitizer_version keep their existing meanings. Bind the field in Prepared v2 and the existing
current-preparation row codec; decode old rows/artifacts as profile 0. Move readers, reuse checks and the fixed
settings encoding in [object_marks.rs](../search-control-redb/src/object_marks.rs) with that compatible codec
change, without a new CONTROL table or root migration framework.

Extend the existing [prepare-source route](../../bins/eliot-searchd/src/prepared_source.rs) with explicit
structural-profile selection. The [settings owner](../search-control-redb/src/current_preparation.rs) updates under
its existing revision/CAS guard, then the normal preparation path regenerates from retained Source because the old
outcome no longer matches. Repeating the same input/profile reuses it. Ordinary Index/ensure-settings preserves
existing settings; no hidden upgrade or query-time parse. The existing materializer/current-preparation owners
install the new outcome, and normal publication exposes it. Old exact refs read their old artifacts while retained.

Parse the exact retained UTF-8 once per input/profile. Keep heading level/title/range/parent records and link
use-site ranges with parsed destinations; reference-style links also retain the definition span from the donor's
reference_definitions map. A parsed destination may be unescaped/normalized and is not its raw spelling; its
definition can be outside the use-site range. A heading event spans the heading, not its whole section:
derive the section end from the next same-or-shallower heading or EOF. Keep code fences, Unicode, duplicate
headings and reference-style links correct through the donor, not regex-based Markdown parsing. Include an enclosing
paragraph range where the orientation consumer needs a link's authored reading cue. Titles/labels help selection;
actual purpose and why-to-read passages come through the same verified text reader. These records refer to the
source text; do not store a body copy per node, extract intent with a model or serialize a complete AST.

Charge derived record count and allocated/encoded bytes against finite preparation allowances before growth.
On overflow report structure unavailable/input-limit (or explicitly incomplete coverage); preserve the usable
plain-text representation. An empty or truncated relation list must not masquerade as complete structure.

Inspect exposes the outline and refs; a requested orientation can also read relevant authored cues. Read uses
the same ranges; Follow resolves a local path/fragment in the selected view, preserving unresolved/external
targets. Re-resolve destinations against that view even when the origin is unchanged. Generated heading slugs and
HTML anchors need a declared supported dialect/producer; a parser-provided heading ID is not automatically a GitHub anchor. Do not fetch linked
URLs or execute document code. A source link is evidence of a reference, not of agreement or factual support.

Place reusable structure alongside the same prepared input/profile and use CONTROL indexes only for actual
catalogue or reverse-link lookups. Storage stays with existing owners; format changes preserve retained originals
and old readable evidence. Ordinary UTF-8 reads/search do not depend on structural success. The
[first Rust outline](search-code-enricher/FUNCTIONS.md) selects Tree-sitter and the Rust grammar's maintained tags
query for named definition ranges. Precise references later consume a language indexer's data with
revision/configuration and coverage. No generic parser registry, graph database or language-server farm is required.

<a id="existing-code-disposition"></a>
<a id="boundaries"></a>
<a id="structure-and-reuse"></a>
## Read by change

| Change | Single rule owner |
|---|---|
| Retained read, transform, reuse, current outcome or retry | [Materializer](search-materializer/FUNCTIONS.md) |
| Unit ranges, representation storage or conditional occurrence matching | [Unitizer](search-unitizer/FUNCTIONS.md) |
| First Rust definition ranges and syntax coverage | [Code outline](search-code-enricher/FUNCTIONS.md) |
| Actual retrieval-text composition | [Lexical](../search-lexical/FUNCTIONS.md#retrieval-text-no-alias-inflation) |
| Bounded upload pages and matching evidence | [Projection](../search-index-qdrant/search-projection-planner/FUNCTIONS.md) |
| Immutable file I/O | [Object store](../search-source/search-revision-store/FUNCTIONS.md) |

<a id="removal-target"></a>
<a id="verification"></a>
## Removal and checks

Move actual consumers, then remove duplicate writers, adjacent parser replay and nested legacy manifests.
Do not first migrate every v3/v4/v5 format or construct optional enrichment. Keep the preparation result small;
packages may become private modules. Use minimal changed-owner/consumer check/Clippy after code and the owner's
later behavior cases. The old implementations and their earlier inspections are not a working-product claim.
