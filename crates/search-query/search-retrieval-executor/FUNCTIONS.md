# Retrieval execution — one bounded query

The Rust package, manifest and exclusive fixtures are removed. Actual execution lives in
[verified_query.rs](../../../bins/eliot-searchd/src/verified_query.rs) and the
[concrete bridge](../../search-index-qdrant/search-qdrant-bridge/FUNCTIONS.md).

<a id="request-construction"></a>
<a id="execution"></a>
The [query recipe](../README.md#next-slice-direct-retained-read) owns the planned navigation/read additions.
Current Search returns verified passage excerpts and can emit their exact Prepared refs for direct reads.
It need not change grouping or result units to support that path. This removed package is not another executor
or implementation route; only ranked discovery needs the retrieval engine.

<a id="semantics-and-ranking"></a>
[Selection](../search-access/FUNCTIONS.md) owns candidate versus IDF scope; the bridge owns exact SDK requests.
Use the original deadline/cancellation and preserve the selected order/count through protocol and presentation.
A top-k nomination does not prove an exact textual predicate, complete coverage or absence.

<a id="remove-and-verify"></a>
Change real callers together, remove their displaced route and use the
[working guide](../../../docs/implementation/WORKING_GUIDE.md#minimal-production-checks) for source checks.
The [task comparison](../../../docs/implementation/TEST_CUTOVER.md#agent-navigation-comparison) is the acceptance
criterion; this policy page supplies no runtime or efficiency result.
