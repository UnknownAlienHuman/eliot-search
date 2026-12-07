# Working on immutable objects

Use the existing root no-clobber object publisher. V1 Source/Prepared objects remain readable; W3 adds a
versioned segmented v2 object for streams of any representable length. Segment and node sizes recorded in
each root bound memory only, never the logical source, prepared artifact or corpus. Verify the root-node commitment,
logical length and every consumed segment before installing current state.

Do not open the mutable source pathname, start a writer transaction across object I/O, overwrite a conflicting
object, create keys/ciphers/receipts, or delete prior immutable references. GC/archive/import must traverse the
v2 node graph (root, nodes, segments), and a corrupt/incomplete graph is retained/refused. The layout and API are in [FUNCTIONS.md](FUNCTIONS.md#object-format-2-w3b-segmented-retained-objects). The connected daemon is the actual
caller.
