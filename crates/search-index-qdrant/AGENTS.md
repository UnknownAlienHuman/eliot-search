# Working on indexing and publication

Use the [family map](README.md), current delivery stage and affected owner recipe. Do not preload every package.
Follow [local scope](../../docs/architecture/LOCAL_SCOPE.md): the configured backend is on this machine.

This family is the selected engine. The [plan](../../docs/implementation/README.md#next-product-work) extends it:
W2 starts the packaged server on demand, W3 adds per-source publication with validity intervals, W4 and W5 add
name fields, filters, grouping and passage vectors.

## Selected baseline

One bridge connects to the configured or ELIOT-started server ([W2](../../docs/implementation/README.md#w2)). Do
not construct the old supervisor, provision a key or add a backend-mode selector. Connection and index readiness
are distinct;
the [bridge](search-qdrant-bridge/FUNCTIONS.md) owns both cases and the exact dependency/schema cut.

## Publication order

Use [publication](search-publication/FUNCTIONS.md) for fixed input, bounded metadata commit and view installation.
Stage 2/3A uses fresh immutable generations. Stage 3B per-source publication is selected in W3; follow its recipe.

## Lifetime and cleanup

Preserve exact old-view evidence, finite work and whole-generation cleanup. Never hold a redb writer or view
mutex over external I/O. Do not duplicate the publisher's recovery rules in another package.

## Optional processes/backends

Edge is not selected. Beyond W2's on-demand start there is no launcher service, platform containment, secret
lifecycle or generic backend trait. Recheck real callers before removing obsolete source and fixtures.
After code, use the [working guide](../../docs/implementation/WORKING_GUIDE.md#minimal-production-checks) for the
actual bridge/publication/query/daemon closure; a library-only or cfg-excluded check cannot qualify wiring.
