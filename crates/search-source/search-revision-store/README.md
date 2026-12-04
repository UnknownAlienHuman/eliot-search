# Immutable plain-object store

This owner stores immutable Source bytes and Prepared artifacts beneath PlainRootGuard.object_dir using the root
owner's no-clobber publisher, versioned content commitments and exact logical byte length. V1 remains readable;
W3 v2 streams segment and manifest objects under fixed page-buffer bounds without a logical object-size cap.

Old objects remain immutable when a head advances. See [FUNCTIONS.md](FUNCTIONS.md) for the object graph,
streaming APIs, verification and GC/archive ownership.
