# Work register

Current work and scoped evidence only. Start at the next task; open a historical record only for a fact that
changes the selected implementation. Detailed measurements and handoffs remain in immutable Git history.

<a id="resume"></a>
<a id="resume-after-interruption"></a>
## Next task

**NEXT: W1 — ship main to the agents and record the baseline.** Read [W1](../implementation/README.md#w1) and
the [seed tasks](../implementation/TEST_CUTOVER.md#seed-tasks). The installed agent package predates main: on
2026-12-03 it still returned whole retrieval units, and its operator-started Qdrant was not running, so ranked
Search failed for every client ([observation](#navigation-baseline-2026-12-03)). Package and reinstall main,
then record the seed tasks for file tools and for ELIOT.

After W1 take the [planned order](../implementation/README.md#next-product-work): W2 direct Read, then W3, the
embedded index that removes the separate server, the exclusive lock, whole-generation updates and every size or
count ceiling. Do not preload completed stages, donor audits or this page's evidence index.

Direct Read, name and scoped discovery, semantic discovery, structure, document extraction, code relations,
history and notes are unimplemented. Prepared v1 has no outline/link records and only UTF-8 text is prepared.
Update schemas/examples/Skill with actual handlers. No runtime or context saving is claimed here.

<a id="work-register"></a>
<a id="delivery-remaining"></a>
## Remaining work

| Work / status | Existing owner | Next outcome |
|---|---|---|
| [W1](../implementation/README.md#w1) Ship main, baseline / NEXT | Package source, MCP, test cutover | Installed MCP shows main's behavior; seed tasks recorded both ways |
| [W2](../implementation/README.md#w2) Direct Read / READY | Query, protocol/client, daemon, CLI/MCP | An emitted reference is read after the emitting process exited |
| [W3](../implementation/README.md#w3) Embedded index / PLANNED | Index (replaces bridge and publisher), CONTROL, root, daemon | No server; parallel reads during indexing; incremental update; ceilings removed |
| [W4](../implementation/README.md#w4) Names, paths, scope, Exact at scale / PLANNED | Index, selection, protocol, Exact | A file is found by name; scope before ranking; complete Exact without a full scan |
| [W5](../implementation/README.md#w5) Semantic discovery / PLANNED | Preparation (vectors), index, query | Evidence reached without lexical overlap and across languages |
| [W6](../implementation/README.md#w6) Structure, Inspect, Follow / PLANNED | Preparation, query, CLI/MCP | Guide → section/link → evidence → explanation |
| [W7](../implementation/README.md#w7) Research documents / PLANNED | Preparation (Extracted), Exact, query | A PDF question answered with page-cited evidence |
| [W8](../implementation/README.md#w8) Continuous freshness / PLANNED | MCP, watch, source acquisition | An edit is searchable without a command; freshness shown |
| [W9](../implementation/README.md#w9) Code outline / PLANNED | Preparation, query | The right definition with its owner among same-named ones |
| [W10](../implementation/README.md#w10) Precise relations / PLANNED | Preparation (SCIP ingest), query | Definitions and references with explicit coverage |
| [W11](../implementation/README.md#w11) History / PLANNED | Source acquisition, query | From a line to the commit message that explains it |
| [W12](../implementation/README.md#w12) Notes and structural map / PLANNED | Source, preparation, query | Notes with staleness; orientation without guides |

Qdrant is the current engine only until the W3 cutover. The 4096-source/8 MiB source-object caps, UTF-8 identity
preparation, whole-generation publication, whole-object verification and exclusive root ownership are defects
scheduled in W3 and W7, not accepted limits. Larger mixed corpora, concurrent readers/updates and the new
handlers are not qualified by the earlier V1/AD1 runs.

The [package register](WORKSPACE_MEMBER_DISPOSITION_2026-10-21.md#package-register) is needed only for an actual
package/dependency change. Existing issues track this work; this page does not create a parallel task system.

<a id="established-decisions--do-not-rediscover"></a>
<a id="decisions-and-owners"></a>
## Preserved decisions

[Architecture](../architecture/README.md) owns product purpose and cost;
[local scope](../architecture/LOCAL_SCOPE.md) keeps one OS account, plain storage and no-execute input handling.
Reuse existing state owners, retained integrity checks and finite work. Preserve user data and unpublished branches.

<a id="coverage-ledger"></a>
<a id="changed-documentation"></a>
## Cleanup delivered

Retired controller, crypto, preparation/query frameworks and exclusive legacy consumers remain removed. Their
policy pages do not require recreating old crates. Exact removal counts, historical workspace sizes and source
revisions are in the [cleanup record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#coverage-ledger).
Use current manifests and callers for a new code decision; historical counts are not current package inventory.

<a id="evidence-status"></a>
<a id="execution-evidence"></a>
## Verification and known blockers

C0/F1/F2/S1/P1/Q1/U1, R1, X1, M1, V1 and AD1 retain their recorded delivered scopes. In particular, R1 is
accepted in the recorded functional and optimized RELEASE profile; old R1-open statements are superseded.
V1/AD1 completion does not complete the new navigation work. No fresh build, all-platform, cold-cache,
unsampled-peak or universal process/power-loss qualification follows from the records below. Current checkout
checks belong to the change that executes them; a prose edit does not inherit a historical PASS.

<a id="navigation-baseline-2026-12-03"></a>
### Navigation baseline observation, 2026-12-03

Installed agent package `package-v4` (binaries built 2026-11-08, older than main `e3f4883d`) against its saved
corpus of this repository: 366 sources, 553 units, generation 3, Qdrant 1.20.0, Windows. One run; it is neither
current main nor a controlled agent comparison. [W1](../implementation/README.md#w1) replaces it with the real baseline.

- Ranked Search returned BACKEND_TRANSPORT_FAILED until the operator-owned Qdrant was started by hand. Exact
  worked without it.
- A second MCP call issued in parallel returned MCP_ROOT_BUSY.
- `eliot-search search --query Q --limit 5` took 34–49 ms per query after the first (290 ms) and returned
  38.7–68.8 KB per query, because that build returns whole retrieval units. `rg -n -F MCP_ROOT_BUSY` on the same
  repository returns 1.0 KB.
- Qdrant storage held 3,651 MB for six collections, four of them with one to four points.
- Building main in the shared target directory failed twice with os error 32 on an `.rlib` rename. It is a file
  lock, not a compile error, and it is unresolved; no current-head build or test result is claimed.

| Query | Expected evidence | Outcome |
|---|---|---|
| `MCP_ROOT_BUSY` | MCP window/server source | Reached at rank 5, after four audit passages that mention it |
| root lock busy second process | `plain_root.rs` | Reached at rank 2 |
| why was encryption removed from the product | `LOCAL_SCOPE.md` | Reached at rank 2 |
| where is text split into chunks | unitizer `layout.rs` | Not reached; vendored code ranks first |
| how do I add support for PDF files | preparation README | Not reached; vendored file-type list, licenses, changelog |
| what is this project for | `README.md` | Not reached; test plan and license files |
| `framed_search.rs` | the file itself | Not reached; only documents that mention it |
| как устроена публикация индекса | publication source or recipe | Not reached; only Russian-language documents |

<a id="qdrant-update-2026-11-17"></a>
### Qdrant update, 2026-11-17

Qdrant/native client update and its recorded source/native checks.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#qdrant-update-2026-11-17).

<a id="source-class-ranking-2026-11-17"></a>
### Source-class ranking, 2026-11-17

Source-class weighting on selected Search/Research corpora; not general ranked scope.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#source-class-ranking-2026-11-17).

<a id="ranked-excerpts-2026-11-17"></a>
### Ranked excerpts, 2026-11-17

Short verified ranked excerpts, actual response sizes and retained-byte readback.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#ranked-excerpts-2026-11-17).

<a id="publication-interruption-2026-11-17"></a>
### Publication interruption, 2026-11-17

Selected interruption/retry observations; not a universal process-loss or power-loss proof.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#publication-interruption-2026-11-17).

<a id="root-child-recovery-2026-11-17"></a>
### Root and child recovery, 2026-11-17

Guarded recovery, one-shot child deadlines and selected cancellation cases.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#root-child-recovery-2026-11-17).

<a id="expand-adjacent-ranges-2026-11-17"></a>
### Expand adjacent ranges, 2026-11-17

Separately cited new before/after ranges around the original retained anchor.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#expand-adjacent-ranges-2026-11-17).

<a id="ranked-source-diversity-2026-11-17"></a>
### Ranked source diversity, 2026-11-17

Two-unit-per-source cap in the recorded Search and Research runs.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#ranked-source-diversity-2026-11-17).

<a id="exact-line-context-2026-11-17"></a>
### Exact line context, 2026-11-17

Literal-match context and retained coordinates in the selected native scope.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#exact-line-context-2026-11-17).

<a id="exact-scoped-inventory-2026-11-17"></a>
### Exact scoped inventory, 2026-11-17

Saved-path/class Exact narrowing and its recorded inventory checks.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#exact-scoped-inventory-2026-11-17).

<a id="native-pipe-deadline-2026-11-17"></a>
### Native pipe deadline, 2026-11-17

Production pipe owner exercised by the recorded native deadline regression.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#native-pipe-deadline-2026-11-17).

<a id="mcp-window-owner-2026-11-17"></a>
### MCP window owner, 2026-11-17

Native stdio paging, Close, TTL and EOF through the revised window owner.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#mcp-window-owner-2026-11-17).

<a id="storage-capacity-2026-11-17"></a>
### Storage capacity, 2026-11-17

Observed data-root and Qdrant storage are separate measurements, not capacity guarantees.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#storage-capacity-2026-11-17).

<a id="research-agent-workflow-2026-11-17"></a>
### Research agent workflow, 2026-11-17

Recorded Research corpus queries and workflow observations; not a controlled agent/file-navigation comparison.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#research-agent-workflow-2026-11-17).

<a id="agent-delivery"></a>
### AD1 agent delivery — DONE in recorded native scopes

Five accepted native-client scopes, package/config provenance and answer corrections. Later source changes do not inherit those binary/model runs.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#agent-delivery).

<a id="a10-v1-candidate"></a>
### A10 and V1 candidate evidence, source 9cfa3467

Selected Windows/Release ordinary-repo-1, real-repository and installed-pair evidence, with separate CPU/observed-disk supplements and retained UNKNOWN limits.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#a10-v1-candidate).

<a id="m1-import-delivery"></a>
### Served-baseline import delivery, Windows/Release

Selected source708 import/retry/recovery checks; stronger failure claims remain unverified.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#m1-import-delivery).

<a id="core-corrections-and-archive-export"></a>
### Core corrections and archive export, source 597 / rebased 6137

Exact source-equivalence and selected archive-export observations.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#core-corrections-and-archive-export).

### Stopped-root collector evidence, source f01809bc

Selected Windows/Release collection, preservation and Busy/import-marker refusals.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#stopped-root-collector-evidence-source-f01809bc).

### Session-window qualification, Windows/Release

Selected Raw/Decoded/ranked window, expiry, cancellation, framing and cleanup evidence; not universal release timing.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#session-window-qualification-windowsrelease).

### Retained DecodedUtf8 evidence, source c9a5f1c1

Saved identity-representation bytes, Source/Prepared integrity and selected native outcomes.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#retained-decodedutf8-evidence-source-c9a5f1c1).

### FIRST RAW evidence, source 6ced3349

Retained raw inventory, verified matching/negative and gap semantics at the recorded source.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#first-raw-evidence-source-6ced3349).

<a id="release-fixed-input-resource-evidence"></a>
### ordinary-repo-1 RELEASE fixed-input resource evidence

Recorded resource profile and earlier foundational source/native handoffs. Historical R1-open/no-ready statements in this record describe their checkpoint, not the current queue.
[Exact record](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md#release-fixed-input-resource-evidence).

## Update and finish a task

Replace the next step when its actual consumer is delivered. Record the source revision, exact commands,
results and unresolved limits once; link the detailed evidence from the landing change instead of appending
another transcript. Keep current facts and historical checkpoints distinct. Compilation alone does not prove
runtime behavior, useful retrieval, context economy or scale.

<a id="evidence-index"></a>
<a id="prior-evidence"></a>
## History

The [complete previous register](https://github.com/UnknownAlienHuman/eliot-search/blob/87215540c5ea5f75716d4f582556c4b0d85cdb81/docs/audit/ANALYSIS_REGISTRY.md) preserves all original evidence and handoffs.
Its former next-task statements are historical. Earlier pre-cleanup history remains linked from that record;
deleted paths, feature instructions and old task queues do not become current requirements.
