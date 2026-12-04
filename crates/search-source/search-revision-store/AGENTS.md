# Working on immutable objects

Use the existing root no-clobber object publisher. V1 Source/Prepared objects remain readable; W3 adds a
versioned segmented v2 object for streams of any representable length. Fixed segment and manifest-page sizes
bound memory only, never the logical source, prepared artifact or corpus. Verify the manifest-root commitment,
logical length and every consumed segment before installing current state.

Do not open the mutable source pathname, start a writer transaction across object I/O, overwrite a conflicting
object, create keys/ciphers/receipts, or delete prior immutable references. GC/archive/import must traverse the
v2 manifest object graph, and a corrupt/incomplete graph is retained/refused. The connected daemon is the actual
caller.
