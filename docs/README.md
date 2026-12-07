# Documentation index

Keep the [Vision](architecture/README.md#vision), then read the assigned
[implementation program](implementation/README.md#read-one-task), its rule section and actual code.
If no task was assigned, use [NEXT](audit/ANALYSIS_REGISTRY.md#resume). Other pages are reference by need.

## Read by task

| Task | First section |
|---|---|
| Understand purpose and working principle | [Vision](architecture/README.md#vision) |
| Implement W1, W3c, W7 or another planned area | [Program lookup](implementation/README.md#read-one-task) |
| Locate actual files/callers | [Code map](implementation/CODE_MAP.md#work-by-path) |
| Make/check/publish a change | [Working guide](implementation/WORKING_GUIDE.md) |
| Remove or consolidate a package | [Workspace map](audit/WORKSPACE_MEMBER_DISPOSITION_2026-10-21.md#package-register) |
| Change configuration | [Settings](../crates/search-config/FUNCTIONS.md) |
| Change root/process/file ownership | [Root](../crates/search-runtime/search-runtime-owner/FUNCTIONS.md) |
| Change retained objects | [Object store](../crates/search-source/search-revision-store/FUNCTIONS.md) |
| Change acquisition, catalogue or source state | [Sources](../crates/search-source/README.md) |
| Change preparation | [Preparation routing](../crates/search-prep/README.md#read-by-change) |
| Change indexing or SDK mapping | [Qdrant bridge](../crates/search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md) |
| Change publication/recovery/cleanup | [Publisher](../crates/search-index-qdrant/search-publication/FUNCTIONS.md) |
| Change query/navigation/session output | [Query](../crates/search-query/README.md) |
| Change wire framing | [Protocol](../crates/search-provider-protocol/FUNCTIONS.md) |
| Check an upstream assumption | Relevant [donor entry](audit/DONOR_VERIFICATION_REGISTER_2026-10-09.md), then the named API/caller |
| Qualify the connected product | Relevant [behavior cases](implementation/TEST_CUTOVER.md) |

## Authority and maintenance

Architecture owns the compact Vision and detailed product requirements; local scope owns deployment boundaries.
Implementation owns task dependencies and connected programs.
Each owner's FUNCTIONS.md owns its algorithm and failure behavior; the query README currently owns the first
direct-read integration recipe. AGENTS.md owns editing constraints;
READMEs route readers; the registry records current evidence and next work. Do not copy an algorithm into them.

[Update rules](implementation/WORKING_GUIDE.md#what-to-update) specify which files change with each kind of work.
A code map is an inspection aid, not a mandatory crate graph. Fix conflicting text at its owner and incoming
references in the same change. Keep useful section anchors or update callers of them.
Active issues and open PRs link to these main owners; they must not copy algorithms or name an old branch as
current authority. Link current status to the registry without duplicating its checkpoint number. Fixed SHAs
remain appropriate for historical evidence. When changing a scope or delivery instruction, update conflicting active issue/PR text too; ordinary wording edits do not require a repository-wide audit.

## Published documentation versus code

Main's source still includes legacy implementations. PR #610 was closed unmerged: its removals and dependency
changes are not main state. An absent caller in an old audit is not permission to delete current code.
Read actual manifests, dispatch and consumers before acting. "#598 work" means the local `codex/598-*`
branches of the closed, not-planned encrypted-storage issue: leave them untouched and never integrate them.

Old Architecture 8.4, P00, swarm, wave packets, generated coverage maps and their xtask/workflow consumers
have been removed together. [Pre-cleanup history](https://github.com/UnknownAlienHuman/eliot-search/tree/f3d710131aa3b06a63198694bed7ec82b1e251df) is available only for a specific source investigation;
it cannot restore encryption, grants, compatibility promises or acceptance gates.

## Supporting navigation

[Product workflows](product/AGENT_ANALYSIS_FRAMEWORK.md) · [Code/rule map](implementation/CODE_MAP.md#work-by-path) ·
[Dependency/lifetime graph](handoff/DEPENDENCY_GRAPH.md) · [ADRs](adr/README.md) · [Audit](audit/README.md)
