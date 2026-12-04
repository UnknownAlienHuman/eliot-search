# search-result-projector — retired package

The Rust package and API were removed. Result projection is inlined in the daemon/protocol consumer; this README
only routes to the owners of the retained behavior:

## Verified current source

- [Projection policy](FUNCTIONS.md) owns ordering, bounded output, and the distinction between verified body
  evidence and metadata locations.
- [Evidence resolution](../search-candidate-validator/FUNCTIONS.md) owns the pinned source binding and typed
  location resolution.
- [Query windows](../search-continuation/FUNCTIONS.md) own paging and emitted-item lifetime.

## Target

This page defines no parallel API, result model, or storage.

## Removal

The removed crate has no source or normal query caller.

## Completion

Use the linked rule owners when changing current result projection, evidence resolution, or windowing.
