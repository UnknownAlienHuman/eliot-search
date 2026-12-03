# Product behavior

This directory defines user-visible outcomes, not package status or agent-control machinery. These are target
requirements; [the registry](../audit/ANALYSIS_REGISTRY.md#evidence-status) records what currently runs.

| Capability | Observable result | Owner |
|---|---|---|
| Search | Bounded ranked cards with exact source/revision/location, verified excerpt, nomination basis and gaps | [Query](../../crates/search-query/README.md) |
| Direct read | Bounded source-revision/range or structural reads, including batches, without a prior search match/window | [Agent workflows](AGENT_ANALYSIS_FRAMEWORK.md#read-known-evidence) |
| Inspect/follow | Bounded inventory/hierarchy and source-backed links, with unsupported relations explicit | [Agent workflows](AGENT_ANALYSIS_FRAMEWORK.md#required-user-workflows) |
| Exact | Stated raw/decoded/derived predicate over one pinned inventory, with actual coverage and incomplete/invalid outcomes | [Exact](../../crates/search-query/search-exact/FUNCTIONS.md) |
| Continue/Expand | Same-session paging and bounded context around an emitted item without rerunning the corpus or widening scope | [Window](../../crates/search-query/search-continuation/FUNCTIONS.md) |
| Orientation/comparison | Useful next reads and supported comparisons from real evidence, with ambiguity/unknown axes | [Agent workflows](AGENT_ANALYSIS_FRAMEWORK.md) |
| Documents | Supported representations with honest page/section/region coordinates, transformations and gaps | [Agent workflows](AGENT_ANALYSIS_FRAMEWORK.md) |
| Restart/update | Committed state survives; edits/removals converge within declared corpus budgets | [Delivery sequence](../implementation/README.md#delivery-sequence) |

The [workload/cost requirements](../architecture/README.md#workload-and-cost) cover the complete agent task and
unchanged/small-edit work. Current Stage 3A rebuilds complete generations while preparation can reuse artifacts;
it does not meet every large-corpus goal. Stage 3B is a conditional Qdrant-specific mechanism, not the only way
to satisfy those requirements. See [next product work](../implementation/README.md#next-product-work).

The [operation choices](AGENT_ANALYSIS_FRAMEWORK.md#choose-the-next-operation) keep known-source reading direct
and reserve discovery for unknown locations. [Context economy](../architecture/README.md#context-economy) applies
to the complete agent-facing output and tool descriptions, with a [targeted-file baseline](../implementation/TEST_CUTOVER.md#agent-navigation-comparison).

Ranked retrieval is navigation, not proof of identity, equivalence, independence, completeness or absence. Exact
retained-source operations own complete claims over what they actually evaluate. Deleting an obsolete package
does not delete its useful product requirement.

[Architecture](../architecture/README.md) defines invariants. Optional producers join the same evidence path when
selected. Historical package-status/wave/control graphs stay in Git history and are not regenerated.
