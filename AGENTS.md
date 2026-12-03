# Working on ELIOT Search

Read the [next task](docs/audit/ANALYSIS_REGISTRY.md#resume), its row in
[next product work](docs/implementation/README.md#next-product-work), then only its owner recipe and actual callers.
The [working guide](docs/implementation/WORKING_GUIDE.md) gives commands, checks and update rules;
the [code map](docs/implementation/CODE_MAP.md) identifies real entrypoints.
Read the linked section first; follow another owner only to resolve a boundary this change touches. Historical
qualification, the full package map and every linked recipe are not startup context. Delegate bounded questions
with paths; return findings and source locations rather than copies of the documents. Stop discovery once the
input, owner, output, failures and check for the selected change are known.

## Product boundary

Follow [architecture](docs/architecture/README.md): a local search and navigation system that lets agents
understand large code/text/research collections and find things by name, words or meaning, through shared scoped
navigation, direct reading and exact evidence. Reuse maintained donors; keep owned code focused on those
consumers. [Local scope](docs/architecture/LOCAL_SCOPE.md) keeps one OS account and plain storage. Same-host
Qdrant and the exclusive root lock are today's implementation; the selected target is the embedded index of
[W3](docs/implementation/README.md#w3), so build nothing new on them. No application encryption, key platform,
pairing/grants, remote users or multi-tenant policy.
Keep data integrity, no-execute input handling, bounded working memory and preservation of user files. Never add
a size or count ceiling on user data: stream, segment, page and continue instead.

## Implement

Use one manager-owned worktree. Delegate only disjoint reads/edits; one manager owns interfaces and integration.
Leave unpublished #598 work untouched; it is not a prerequisite or selected crypto integration.

Trace entrypoint → effect/state owner → immediate consumer. Implement that connected change and remove the
replaced route with callers. Keep a crate/trait/worker only for a concrete consumer or substantial responsibility.
Use the [implementation choices](docs/implementation/WORKING_GUIDE.md#implementation-choices): private functions
and concrete state first; abstractions must solve an actual ownership, dependency or duplication problem.
Do not replace code with receipts, hashes, status tables or a new lifecycle framework. No file/line quotas.

## Check and publish

After code, run the smallest locked check and Clippy for changed owners and real consumers; include real binaries
when wiring changes. Before landing source, run the [merge gate](docs/implementation/WORKING_GUIDE.md#merge-gate).
Broad native/relevance/scale qualification has its own scope; prose-only edits require no Rust run.
For docs, check links/anchors, whitespace, source claims and agreement with the owning rule.

Update the owning recipe once, its affected incoming links and the existing registry's next step/checks. Recheck
branch heads before publishing. Land coherent docs/code changes independently; do not grow a permanent PR.
No source/manifest/workflow changes are hidden inside a documentation-only landing.

## Current versus historical

Main contains new instructions and older implementation. #610 is separate unmerged source work: its deletions,
parser upgrade and compiler evidence are not automatically main state. Inspect the current checkout.
The old 8.4/P00/wave/swarm tooling and unused revision-crypto package are removed. Historical Git content
is inspection material only, never a current requirement. Use the work register, not an old branch task queue.

Do not mark a task done from prose or a passing helper. Record the actual consumer path, removal and command outcome.
After two failed attempts, compare the concrete errors and change approach; do not add a fallback or suppress the failure.
