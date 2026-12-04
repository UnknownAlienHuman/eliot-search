# Safe reader — explicit source acquisition

## Current operation

| Symbol | Behavior |
|---|---|
| acquire_file | Opens one explicit path once without following the final reparse/symlink component, captures native identity/length/change metadata from the handle, reads at most 8 MiB into one buffer, then rechecks the same handle. |
| same_handle_read_core | Owns the bounded allocation, exact read, growth check, cancellation/deadline checks, and before/after observation comparison. |
| AcquiredFile::into_parts | Transfers the original acquired allocation together with the verified NativeFileKey and exact length. |

Windows opens read-only with FILE_SHARE_READ only, denying write/delete sharing for the handle's lifetime. An existing incompatible write/delete handle makes open fail as SOURCE_CHANGED_DURING_READ. FILE_FLAG_OPEN_REPARSE_POINT prevents following the final reparse target, and native attributes from the opened handle must not contain FILE_ATTRIBUTE_REPARSE_POINT. winapi-util queries volume serial and file index from that same File before and after the byte read; timestamps are supplementary observations.

Unix opens read-only with the native O_NOFOLLOW flag, retaining device/inode and mtime/ctime observations on the same handle. Other platforms return unsupported identity. If a required native ID is unavailable, acquisition fails. A truly empty file is a valid zero-byte source; open, read, identity, and stability failures never become empty success.

## Actual caller

bins/eliot-searchd native_root_command::retain_file holds the current PlainRootGuard, captures the current-source CAS guard, calls acquire_file once, moves the same byte allocation to search-revision-store, and commits the row only after retained-object readback.

Retained-object readback verifies the stored bytes and does not establish that acquisition was stable; acquisition owns its handle-open and before/after conditions independently.

## W3 streamed acquisition

Keep the single opened `File` alive from its initial observation through EOF. Read bounded chunks from that same
handle into the segmented object writer; do not reopen the path or use a pathname read for later chunks. Compare
the native file ID, exact length and available change metadata from the handle before the first byte and after
EOF. Require EOF at the initially observed length: an early EOF, extra byte, metadata/read failure or changed
observation returns the typed changed-handle or read error. Windows uses the volume serial and file index; Unix
uses device and inode; each platform also compares its available length and change observations. Unsupported
required identity remains a refusal.

The daemon may publish the Source head to CONTROL only after the final same-handle comparison, the segmented
object writer's full root verification and the saved source binding checks succeed. A changed read can leave
unreferenced immutable segment objects, but never a current Source head. Before/after metadata is a stability
check, not an atomic snapshot: it does not claim snapshot isolation or exact historical contents when another
process writes concurrently.

No path parent is treated as an admitted root. No content is executed or decoded. The selected path is not
reopened for retention. W3 removes the current 8 MiB source ceiling through streamed acquisition and segmented
retained objects; chunk and segment buffers bound working memory, not source or corpus size. Tree
selection/reconciliation and publication belong to the daemon and W3/W8 owners, not this one-file reader.

Git history is a separate W11 producer. The selected implementation uses the Rust `gix` library and does not require an installed Git executable or spawn a Git child. This safe-reader package owns neither Git acquisition nor child-process Git policy. Earlier concrete-executable/child-boundary notes are historical constraints on a discarded executable-based proposal, not the current selected design. Do not add alternate Git backends here.

## Failures

`SourceReadError` reports a closed static code for missing/open failure, unsupported native identity, non-regular file, current oversize refusal, allocation failure, changed handle, cancellation, deadline, or I/O. It carries no source path or body. W3's streamed path must retain typed per-source failures and must not map failed/inaccessible bytes to an empty source.
