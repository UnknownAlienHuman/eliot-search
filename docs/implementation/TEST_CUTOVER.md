# Verification after the connected implementation

During implementation, use only the [minimal check/Clippy closure](WORKING_GUIDE.md#minimal-production-checks).
This page is the later behavior checklist, not a reason to build a test platform before the product.
Checklist rows are not execution claims. [The registry](../audit/ANALYSIS_REGISTRY.md#evidence-status) records actual runs and their scopes.

## Stage 1 — Foundation

Help/version have no filesystem effects. Existing/empty/unsupported/busy roots are distinguished. Initialize
manifest-last; reopen exactly; a second process gets Busy. Keep the same lock file through cleanup/restart.
No keys, profile selection, owner epochs or init replay. Unknown/user data is never removed to make init succeed.
Check private same-directory no-clobber publication, conflict and interruption on each supported OS. Report actual
durability rather than inferring it from successful readback. [Root](../../crates/search-runtime/search-runtime-owner/FUNCTIONS.md) owns details.

## Stage 2 — one file to one CLI excerpt

Run the actual binaries through acquisition → retained object/current row → preparation → real Qdrant → matching
published evidence → verified CLI excerpt. Check exact bytes/ranges, empty input, corrupt/missing evidence,
oversize input and cancellation. A mock backend or old local index is not that result.

[Lexical](../../crates/search-lexical/FUNCTIONS.md) and
[bridge](../../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md) own the exact schema, scoring, canary
and client/server version. Check those fields there instead of copying a second table into this checklist.
No watcher, encryption, permission framework or incremental point history is a prerequisite.

## Stage 3A — convergence and resources

Restart/reopen; edit/removal; partial inventory; stale acquisition/preparation and ABA; lost wake-ups; complete
fixed-input generation; commit/install interruption; old pinned view; whole-generation cleanup. Confirm scope
filters and IDF use the intended population and never widen an unknown/empty selection.

#### Predeclared Stage 3A corpus qualification profile

This profile was predeclared before benchmarking; corpus and acceptance limits below are unchanged.
The 9e574180 optimized RELEASE fixed-input run is FULL_RELEASE_PASS at its recorded sampling/evidence scope;
[the registry](../audit/ANALYSIS_REGISTRY.md#release-fixed-input-resource-evidence) records pins, measurements,
UNKNOWN unsampled peaks and unexercised replacement. Earlier DEBUG failures/incomplete runs remain distinct.
This is not universal peak, replacement-workload, platform or whole-product qualification.

**Corpus class `ordinary-repo-1`:** exactly 1000 unique UTF-8 code/text/JSON files totalling exactly 128 MiB;
exactly one 8 MiB boundary file and every other file at most 256 KiB. Content derives from representative
project source/docs/JSON with deterministic unique markers, never identical duplicate bodies. Qdrant 1.20
text index residency is explicit **Pinned** for this class.

**Acceptance limits (pre-measurement proposals, parent-approved):**
Full Index <=120 s (the existing single-operation budget; no new allowance), noop <=60 s; sequential search
p95 <=500 ms / max 2000 ms and at least 2 queries/s; full throughput at least 1.1 MiB/s and 8.4 files/s.
Product combined CLI+daemon average CPU <=8.0 core-equivalents, Qdrant <=16.0; whole-machine utilization
<=80% average on 32 logical cores is an environment-validity condition, not product-regression proof.
Working set / handles: product combined <=4 GiB / 512, Qdrant <=8 GiB / 1024. Disk for Source/Prepared/CONTROL
<=2x corpus + 1 GiB. Separately, Qdrant storage <=8x corpus + 1 GiB after convergence and 10 min of cleanup;
transient replacement storage high-water <=16x corpus + 2 GiB. These backend bounds cover all current and
retained generations, WAL/index/payload and any snapshots. Measure on dedicated, initially empty benchmark
storage; report total Qdrant storage and all generations, not only live point count. The fixed-input run
measured total storage/observed high-water; generation-replacement high-water remains unexercised.
Stable known cleanup backlog is 0 beyond the current generation after 10 min; no partial generation is visible.
Retained caps remain the existing source caps; no application/model quota changes.

Resource counters use actual available peaks where possible and are reported as sampled maxima; an unknown peak
is UNKNOWN, never verified. This historical corpus class does not qualify all large/mixed collections or close
the [next product work](README.md#next-product-work). The selected mechanism for those requirements is the
embedded index of [W3](README.md#w3).

## Stage 3B — only when needed

Retired. [W3](README.md#w3) provides incremental publication and old-view reads through index commits; do not add
Qdrant-specific occurrence/validity history. The embedded index has its own connected commit/read-snapshot checks
against the same evidence and workload requirements, listed with the [seed tasks](#seed-tasks). Ordinary
no-op/preparation reuse is independent of that history design.

## Later stages

Exact: representation-specific scan, cross-block matches, no cross-source matches, integrity and truthful gaps.
Session: complete terminal before display, cursor commit, expiry, cancellation, backpressure and child reap.
Maintenance: stopped-root marking, archive/import isolation, interrupted copy and original preservation.
Git/documents/models/adapters: only selected consumers; no-execute input and actual bounded behavior.
Application encryption and remote/restricted-client systems are outside [local scope](../architecture/LOCAL_SCOPE.md).

## Agent navigation comparison

Run a small fixed set of real code and document tasks after each connected navigation slice. Use the same
corpus revision, question, starting knowledge, model/client and quality checks for both paths:

- competent file tools: path/glob lookup, rg and bounded line/section reads, using existing README/Markdown links;
- ELIOT's actually delivered tools, including any initial scope discovery and all follow-up reads.

Do not compare ELIOT with dumping the whole corpus or give it known answer locations withheld from the baseline.
An indexed retained revision and a newer working tree are not comparable inputs. For extracted documents, include
the same retained extracted text in the baseline and account separately for extraction/index preparation.

| Task | Check the useful outcome |
|---|---|
| Understand an unfamiliar project | Explain its purpose, relevant responsibilities and constraints from sources; choose a useful next read with a reason, not just a file list |
| Explain a behavior or proposed change | Trace the relevant entrypoint, owner, caller and failure path; identify what would change and which evidence/tests would check it |
| Navigate a research/document collection | Reach the question, relevant claim, supporting method/result and limitations through sections/references; distinguish a citation from support |
| Missing, obsolete or conflicting guidance | Use available structure/discovery; preserve conflicts and distinguish authored intent, actual code and agent inference; no custom map is required |
| Known file/ref and range or heading | Read directly; no prerequisite ranked search, model call or live window; combine overlapping same-revision reads without losing requested material |
| Definition and callers with duplicate names | Reach the right definition and supported relations; distinguish name matches and missing semantic coverage |
| Right file, wrong plausible wrapper | Compare the relevant definitions/sections and reach the actual owner; a wrapper or same-named neighbor is not accepted merely because the file is correct |
| Claim phrased without the source's exact terms | Reach supporting evidence or honestly fail; literal-marker recall alone does not qualify discovery |
| Return after an edit or restart | Reuse available structure/routes; changed inputs/targets are handled, old refs read old retained bytes or report unavailable; count repeated discovery and reading |

Record task correctness and evidence coverage first, then total calls, failed/repeated calls, model-visible
tokens/bytes, time to sufficient evidence and bytes read/hashed. Include loaded tool schemas/descriptions,
source/citation overhead, all returned context and repeated input across model turns; report host cache usage
separately where observable. Name the tokenizer/model when counting tokens; bytes or sampled estimates are not
measured model tokens. Keep core I/O, adapter output and actual host transcript as distinct measurements.

For the first connected outcome, use an authored project guide to choose a responsibility, inspect its relevant
section/link cue, follow a local reference into code or a document, then read enough evidence to explain a real
behavior and a failure or counterfactual change. Check every material claim against source. A handler that only
returns an inventory or hides the same broad reads behind a small reply does not pass. Include a task without a
curated project map, and do not silently convert a missing structure/relation producer into an empty result.
Without authored purpose, accept a supported provisional role or purpose-undetermined with concrete locations
for investigation; do not demand invented certainty. An unmarked older guide remains authored evidence tied to
its revision, not automatically stale or authoritative. Direct code reads can establish a particular caller/path;
this does not qualify precise caller enumeration without a language producer.

Exercise the actual Markdown producer and versioned prepared reader: purpose/link cues preserve their source
ranges. Start with an unchanged guide already prepared as v1; explicit profile selection must regenerate structure,
same-input/profile reuse must avoid redoing it, and the old ref must still read v1 text. Follow uses the stored link occurrence/destination, not arbitrary caller
text. After publishing a target edit/removal, the old expected namespace/sequence returns view-changed; after
reorientation, the unchanged origin is resolved against the new view/target state. Check origin binding and both
view fields; no silent retargeting. This first document-link route does not qualify code caller navigation.
Use the definition/caller task when its actual language producer is connected.

Check fragment-to-container navigation on a range inside a section and one crossing sibling boundaries. Follow
the emitted Read arguments unchanged, including Unicode before/inside the range; the agent must not compute byte
offsets. A container read may cross retrieval-unit boundaries. Preserve the original hit and rank, distinguish
heading/name spans from body/section spans, and keep old profile-0 text readable when structure is unavailable.
Include a retrieval unit spanning two elements with its displayed excerpt inside one: automatic context follows
the excerpt, while inspecting the whole unit preserves both. DecodedUtf8 Exact uses its match range, not its excerpt.
Raw-source offsets require a checked mapping before this lookup; never apply them directly to transformed text.
Compare a useful local cue with the same task using a full outline: more structure is not automatically cheaper.
Do not require a particular tool sequence if a different route reaches sufficient correct evidence.

Task correctness comes before savings: a shorter answer with an incorrect causal explanation is a failure. Compare
all work needed to finish, including repeated reads when returning to a known area. Corpus size is a declared
property of a scale experiment, not a task invented from a numerical example. The existing source caps, whole-body
verification and publication costs are defects that [W3](README.md#w3) removes; removing one does not establish
useful understanding. No fixed corpus-count requirement qualifies this navigation outcome.

<a id="seed-tasks"></a>
### Seed tasks

The first fixed set, with this repository as the code corpus. [W1](README.md#w1) records both paths for each
task and adds matching tasks for one document collection. The first eight were observed on 2026-12-03 against the
stale installed build ([record](../audit/ANALYSIS_REGISTRY.md#navigation-baseline-2026-12-03)); keep them, so that
every later item is measured on the same questions. Expected evidence names a place at the indexed revision. A
task passes when that place, or one that supports the answer equally, is reached and the explanation is correct.

| # | Task as the agent states it | Expected evidence | Exercises |
|---|---|---|---|
| S1 | Where is `MCP_ROOT_BUSY` produced? | `bins/eliot-search-mcp/src/server.rs` and `window.rs` | Identifier |
| S2 | What happens when a second process takes the root lock? | `acquire_lock` in `crates/search-runtime/search-runtime-owner/src/plain_root.rs` | Words |
| S3 | Why was encryption removed from the product? | `docs/architecture/LOCAL_SCOPE.md` | Rationale |
| S4 | Where is text split into chunks? | `choose_end` in `crates/search-prep/search-unitizer/src/layout.rs` | Idea in other words: the source says "unit" |
| S5 | How do I add support for PDF files? | The preparation recipe and the document item of the plan | Topic absent from code |
| S6 | What is this project for? | `README.md` and `docs/architecture/README.md` | Orientation |
| S7 | Open `framed_search.rs` | `bins/eliot-searchd/src/framed_search.rs` itself | File by name |
| S8 | Как устроена публикация индекса? | The publication source and its recipe | Russian query over English sources |
| S9 | What happens when two agents query at the same time? | Root lock and MCP busy handling | No lexical overlap |
| S10 | Which function decides where a retrieval unit ends, and what calls it? | `choose_end` and its caller | Definition and caller |
| S11 | Why did a named behavior change? Use one commit of the last month | That commit's message | History |
| S12 | Read lines of a known file from a reference emitted in an earlier session | The same bytes as that revision | Direct Read after exit |

Scale and concurrency cases for [W3](README.md#w3): at least 100,000 files; one file of at least 1 GiB; a
one-file edit; a no-op run; two parallel searches during an Index run. Record time, working memory and disk.
These sizes are test cases, not limits.

Measure known-ref reads with Qdrant stopped and after the emitting session/process exits. Test missing
Source/Prepared, binding mismatch, UTF-8/range boundaries and cancellation through actual CLI/MCP. Emitted references
can still name unavailable evidence; Read must report its real missing/corrupt state, not a new revision or a
fabricated quotation. Standalone Read performs no corpus-summary/source-info lookup.

For the read comparison, fix a real Markdown/source passage and the same requested surrounding ranges for both
paths. ELIOT receives its emitted ref; file tools receive the matching revision/path. Ask for the same quotation
and explanation. Two overlapping ranges whose complete response fits the real transport must take one Read call,
return all requested bytes and omit repeated overlap. Include same-ref targets [0,2), [4,6), [1,5): shared spans
cover [0,6) once while every target remains correlated. No model-size or aggregate-read quota can omit a target.
Measure whole-object verification, working memory and actual returned context, not just the tiny emitted range.

Exercise real transport paging separately with oversized requested ranges. Preserve the original target set,
exact delivered spans and the usable remainder; consume it and verify that the combined delivery contains every
requested byte. A gap cannot be hidden by later spans. A fitting partial page stays incomplete through the codec;
no serialized clipping or false Complete. Check the actual new navigation/read result shapes through the real
codec. Hard capacity errors and deadlines must remain failures/unfinished
work, not successful smaller queries. Do not introduce artificial low context caps merely to make tests pass.

Report cold/warm costs and unchanged/small-edit indexing alongside interactive work for claimed corpus sizes.
Declare sizes before a run and do not shrink them to fit existing caps. An advantage must preserve correctness
and save total context/time or provide useful additional coverage. If it loses to targeted file reading without
that benefit, simplify that route before adding another retrieval/model/graph layer. Existing limits may remain
explicitly unqualified; a docs change or donor benchmark supplies no ELIOT performance result. Exact scanning keeps
its separate coverage contract.

## Legacy-test disposition

Delete tests whose only purpose is freezing retired packages, waves, receipts, key rotation, grants or generated
source shapes. Move real data-integrity/range/cancellation/caller behavior with its implementation. Preserve an
old-data reader only for actual user-data access, not because old fixtures require it.

## Result discipline

Record exact commit, OS/target, toolchain, selected dependency versions/features, command and result. PASS, FAIL,
PARTIAL and NOT_RUN mean what they say. Static review and compiler output do not establish runtime correctness.
No broad test matrix, duplicated schema table or receipt generator is needed to record these facts.
