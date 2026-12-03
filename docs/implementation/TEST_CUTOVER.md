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
the [next product work](README.md#next-product-work). Failed declared workloads justify changing the selected
mechanism; [Qdrant source-local deltas](#stage-3b--only-when-needed) are one conditional option.

## Stage 3B — only when needed

Only failed declared Stage 3A budgets justify adding Qdrant-specific occurrence/validity history. Then check fixed births/
closures, old-view evidence, readback, scoring convergence and compaction costs with the publisher's actual rules.
Do not add validity/sequence/occurrence machinery before measuring the simpler path. An engine replacement has
its own connected commit/read-snapshot tests against the same evidence and workload requirements; it need not
reproduce this Qdrant mechanism. Ordinary no-op/preparation reuse is independent of that history design.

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
| Known file/ref and range or heading | Directly read the requested material; no prerequisite ranked search, model call or live window |
| Unfamiliar Markdown collection | Find the relevant section through paths/headings/links and quote its supporting passage |
| Definition and callers with duplicate names | Read the right definition and supported relations; distinguish name matches and missing semantic coverage |
| Claim phrased without the source's exact terms | Reach the relevant passage or honestly fail; literal-marker recall alone does not qualify discovery |
| Several nearby hits/references | Batch selected reads, merge same-revision overlap and preserve distinct sources; count every follow-up call |
| Edit, restart and unavailable producer | Old exact refs keep their retained bytes/binding or report unavailable; missing backend/indexer is not a false empty success |

Record task correctness and evidence coverage first, then total calls, failed/repeated calls, model-visible
tokens/bytes, time to sufficient evidence and bytes read/hashed. Include loaded tool schemas/descriptions,
source/citation overhead, all returned context and repeated input across model turns; report host cache usage
separately where observable. Name the tokenizer/model when counting tokens; bytes or sampled estimates are not
measured model tokens. Keep core I/O, adapter output and actual host transcript as distinct measurements.

Measure known-ref reads with Qdrant stopped and after the emitting session/process exits. Test binding mismatch,
missing Source/Prepared, UTF-8/range boundaries, overlapping batch ranges, aggregate budget exhaustion and
cancellation through real CLI/MCP consumers. Inspect has a separate metadata-only I/O check. First-slice read
measurements must include the current full-object verification, not only the emitted range.

For the first slice, fix one repository revision and a real Markdown/source passage before running either path.
Give both agents the same initial excerpt and requested surrounding byte ranges; ELIOT gets its actual emitted
ref, file tools get the matching revision/path. Ask for the same supporting quotation and explanation. Close
the emitting session and stop Qdrant, then include two overlapping targets for that same representation whose
complete compact response fits the default budget. This read must use one call, preserve exact bytes and avoid
returning overlap twice; no discovery or live window is needed. Compare the complete transcript and actual
full-object I/O with bounded reads of the same saved file.

Exercise the default compact budget, a smaller caller budget and exhaustion inside a range and between targets.
The oversized/tight-budget cases may require explicit resume calls; count them separately from the fitting one-call case.
Include disjoint then bridging same-ref targets [0,2), [4,6), [1,5): the result's spans cover [0,6) once. If the
third target stops after adding [2,3), its delivered range is [1,3) and next offset is 3; the existing [4,6) span
does not hide the [3,4) gap. Verify this grouped-span/target correlation through SDK and actual output.
Verify complete parseable output with usable refs/remainder and no false completeness; the shared counter must
equal the actual returned compact bytes. Measure outer RPC and host-inserted context separately. For one-shot
Search, a budget stop must preserve a valid ranked prefix; it cannot mint refs for gaps or Raw-only evidence.
Use more distinct nominated groups than fit a small compact budget and count actual object reads: hydration
must stop with the prefix plus at most one group of sizing lookahead. A prefix stopped by that compact budget
but fitting the 8 MiB private frame must still serialize as OutputLimit. An unstopped nomination set stays
Complete; private-frame exhaustion stays OutputLimit. These checks exercise producer-to-codec propagation,
not only the final document's size.
Legacy Exact/windows keep their existing delivery/cursor semantics until their own connected budget change.
Correctness and byte caps are first-slice gates. Report a context/time advantage only when observed; otherwise
record the actual limiting read/projection cost and simplify it before adding optional retrieval/model/graph depth.

Report cold/warm costs and unchanged/small-edit indexing alongside interactive work for claimed corpus sizes.
Declare sizes before a run and do not shrink them to fit existing caps. An advantage must preserve correctness
and save total context/time or provide useful additional coverage. If it loses to targeted file reading without
that benefit, simplify that route before adding another retrieval/model/graph layer. Existing limits may remain
explicitly unqualified; a docs change or donor benchmark supplies no ELIOT performance result.

## Legacy-test disposition

Delete tests whose only purpose is freezing retired packages, waves, receipts, key rotation, grants or generated
source shapes. Move real data-integrity/range/cancellation/caller behavior with its implementation. Preserve an
old-data reader only for actual user-data access, not because old fixtures require it.

## Result discipline

Record exact commit, OS/target, toolchain, selected dependency versions/features, command and result. PASS, FAIL,
PARTIAL and NOT_RUN mean what they say. Static review and compiler output do not establish runtime correctness.
No broad test matrix, duplicated schema table or receipt generator is needed to record these facts.
