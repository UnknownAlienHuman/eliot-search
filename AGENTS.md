# Working on ELIOT Search

Start with the [vision](docs/architecture/README.md#vision), then the assigned work item—or the [next task](docs/audit/ANALYSIS_REGISTRY.md#resume) when none is assigned—using the [task reading order](docs/implementation/README.md#read-one-task). Follow that task's `Read` links to its owner rule and actual code. Use the [code map](docs/implementation/CODE_MAP.md) only when an entrypoint or caller is unclear; do not preload completed work or history.

The [implementation guide](docs/implementation/WORKING_GUIDE.md) owns the code, check and update loop. Architecture and owner recipes own product boundaries and behavior.

Rules that are not negotiable:

- [Local scope](docs/architecture/LOCAL_SCOPE.md): one OS account, plain local storage, owned-child stdio, no-execute source input. No encryption, keys, grants, pairing, remote users or tenants.
- No fixed ceilings on sources, file size, results or lifetime; numbers are page/batch/buffer defaults ([scale](docs/architecture/README.md#workload-and-cost)). No dependency or toolchain version pins ([rule](docs/implementation/WORKING_GUIDE.md#no-version-pins)).
- Use the shapes the owner recipe defines (names, JSON, layouts, codes). If a shape you need is missing, add it to that recipe in the same change; never invent it only in code ([contracts](docs/implementation/WORKING_GUIDE.md#contracts-first)).
- Code goes into an existing workspace member's consumer module. A `crates/` directory without `Cargo.toml` holds policy only; never create a crate there ([where code goes](docs/implementation/WORKING_GUIDE.md#where-code-goes)).
- A task is done when its `Done:` behavior runs through the real binaries. Prose, a passing helper or a compile result is not completion. Record the actual consumer path, the removed route and the command outcomes.
- After two failed attempts, compare the concrete errors and change approach. Do not add a fallback, suppress a lint or failure, or weaken a check to get past it.
