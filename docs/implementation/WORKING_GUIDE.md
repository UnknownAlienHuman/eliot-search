# Implement, check, update

Use this page for the edit loop, not as a product specification. [Delivery order](README.md#delivery-sequence) selects the task; the [code map](CODE_MAP.md) indexes current routes; owner recipes define behavior.

## Start from the checkout

```sh
git status --short --branch
git rev-parse HEAD
```

Keep existing user changes. Work from the selected task and its linked owner rule, then write code. Read adjacent owners only when the changed boundary crosses them. Do not turn the task into a separate ticket, plan, checklist or report.

Use one manager-owned checkout/worktree and delegate disjoint edits. Preserve unpublished #598 work; it is not a prerequisite for this product. Current manifests and callers, rather than old branch recipes, determine what exists.

<a id="find-callers-before-changing-a-boundary"></a>
## Find callers when a boundary changes

Search real callers when changing an API, package or target wiring. For example:

```sh
rg -n -F 'put_object' crates bins -g '*.rs'
rg -n -F 'search-revision-store' crates bins -g '*.toml' -g '*.rs'
```

Inspect actual Cargo targets, feature gates and dispatch when needed to identify the consumer. Use metadata when package, target or feature membership is unclear:

```sh
cargo metadata --locked --no-deps --format-version 1
```

A re-export or test fixture alone is not a product caller. Move real consumers with the boundary, remove the displaced route and exclusive fixtures, and drop unused dependency edges. Preserve shared OS/file helpers and user data. Keep a legacy route only for a concrete, temporary need.

<a id="implementation-choices"></a>
## Implementation choices

Optimize state owners, representations and call hops, not line count. Start with the actual consumer and private functions or concrete state; add an abstraction only for identifiable work.

| Decision | Default | Add more only when |
|---|---|---|
| Function/module | Readable operations with private helpers | A helper names coherent behavior, limits a borrow/transaction lifetime or removes real repetition |
| Crate | Existing consuming owner | A real dependency, platform or substantial reusable algorithm needs isolation a module cannot provide |
| Trait/adapter | Concrete calls or an existing library trait | Actual implementation variation or a dependency cycle needs a narrow interface |
| Value/type | Reuse values with the same meaning; move or borrow | A distinct invariant, lifetime or wire/storage boundary requires another type |
| State/task | One mutable owner; ordinary calls for pure steps | Responsiveness or a real resource boundary requires concurrent work |
| Dependency | Existing maintained mechanism | It replaces owned complexity for the actual consumer |

Prefer private visibility. Each retained layer owns behavior, a lifetime or a real conversion; forwarding renames and one-trait-per-owner pairs add no boundary. Use `Arc` for shared ownership and mutexes for actual shared mutation. Keep root/view lifetime guards while evidence is in use; release mutable state borrows, shared-state mutexes and write transactions before external I/O. Read-snapshot lifetime follows the current stage's owner rule.

<a id="where-code-goes"></a>
## Where code goes

Code lives in the 14 workspace members of [Cargo.toml](../../Cargo.toml). A directory under `crates/` without a
`Cargo.toml` (for example `crates/search-query/*`, `crates/search-lexical`, `search-publication`,
`search-code-enricher`) is a policy page: its rule is implemented beside the consumer that the program's `Code:`
names, usually a new module in `bins/eliot-searchd/src/` or the existing owner crate (`search-control-redb`,
`search-runtime-owner`, `search-revision-store`, `search-unitizer`, `search-qdrant-bridge`,
`search-provider-protocol`, `search-provider-client`). Never add a `Cargo.toml` to a policy directory or create a
new crate for one program. A program that names a new module (W1: `retained_read.rs`) uses that name.

<a id="contracts-first"></a>
## Contracts first

Owner recipes define the shapes a program needs: CLI/MCP names, request/response JSON, frames, on-disk layouts,
CONTROL tables, Qdrant payload fields and status/error codes. Implement them as written. When a needed shape is
missing or contradicts code, add or fix it in the owning recipe in the same change, with a concrete example, then
implement it; never leave a shape defined only by code. Do not rename a defined shape in code.

<a id="parallel-programs"></a>
## Parallel programs

Programs are implemented at the same time by different agents. Each program lands as its own PR, in any order,
through the contracts its recipes define. Shared files (`dto.rs`, `framed_search.rs`, the CONTROL table list, the
point projection) change by adding variants, tables or fields, never by reshaping another program's. Rebase on
current `main` before publishing and keep the other programs' defined names. A program needs another only where its
`Needs:` names a concrete contract; it does not wait for unrelated work to finish.

<a id="no-version-pins"></a>
## Versions: never pin

Manifests use caret requirements: `tokio = "1.53.3"` means at least 1.53.3 and below 2. A requirement states only
the oldest release the code needs (an API or an advisory fix). Never write an exact `=x.y.z`, an upper bound or a
`cargo update --precise` downgrade, and never fix a toolchain, CI tool or action to a version: `rust-toolchain.toml`
follows `stable` and the workspace declares no `rust-version` that would hold resolution back. When dependencies
change, or a check reports a yanked or vulnerable crate, run `cargo update` and fix the code for the newest
compatible releases. `Cargo.lock` records the resolved build and is refreshed, not frozen; `--locked` only keeps a
check from rewriting it. Vendored patched forks are code, not pins, and keep their provenance files.

## Data, failures and work

Validate untrusted external input and persisted state at their boundaries. Carry checked values unchanged through private calls; do not serialize, hash or reparse them just to repeat an in-process check. Keep actual object-integrity, restart and recovery validation with the owner that reads or restores that state. Move acquired bytes through preparation and retention; use references or bounded pages where they suffice.

Keep separate wire/storage models only for a real representation or validation reason. Do not build Raw/Parsed/Plan/Permit/Receipt families that copy the same fields. Share cross-owner data in its existing owner; keep state and errors with their effect owner.

Preserve failures the caller distinguishes and map/redact them once at the public edge. Missing, corrupt, cancelled and not-ready remain distinct. Do not hide failure with defaults, broad catches or silent fallbacks. Retry only where the owner knows it is safe; a timeout is not rollback.

Bound bytes, allocations, queued entries and work before expensive operations. Stream, segment, page and continue instead of refusing larger user data. Do not add whole-corpus scans, repeated whole-object verification, global sorts or duplicate body copies just for status. Share required integrity reads where safe; add caches, incremental publication or parallel workers only when selected by the [product plan](README.md#next-product-work).

<a id="minimal-production-checks"></a>
## Minimal production check

After code, run Clippy once for the changed owner and its immediate consumers. It type-checks those selected targets; it does not run tests or qualify runtime behavior.

```sh
cargo clippy --locked -p search-runtime-owner --lib -- -D warnings

# Include the real binary target when CLI/daemon wiring changes.
cargo clippy --locked -p eliot-search --bin eliot-search -- -D warnings
cargo clippy --locked -p eliot-searchd --bin eliot-searchd -- -D warnings
```

`just clippy <package> lib|bin` runs one of these lines. Replace examples with the changed packages and actual consumers. Name the feature set that compiles feature-gated code; default-only success does not check an uncompiled path. Windows-only changes need a Windows target. Fix diagnostics in the changed closure; do not suppress lints globally or repair unrelated debt. Record the actual command and outcome once in the landing change; the registry records the resulting task status. Missing tools/platform mean not run, not pass.

<a id="merge-gate"></a>
## Merge gate

During implementation, use only the narrow Clippy closure above. Review the actual input-to-consumer path, confirm the displaced route is gone, and preserve resource lifetimes, cancellation and error meaning. A compile/lint result is not behavior evidence.

When the connected product is ready, run the relevant [product behavior checks](TEST_CUTOVER.md) and the existing whole-product qualification:

```sh
cargo clippy --workspace --all-targets --locked -- -D warnings
cargo test --workspace --locked
cargo deny --locked check
```

`just verify` in this directory runs `cargo fmt --check` plus exactly these three commands (`just quick` stops after Clippy). The project [justfile](../../justfile) holds them; without it `just` would climb to the parent workspace and check the wrong code. The manual workflow's preset named `merge-gate` runs this later whole-product qualification; it is not the narrow edit loop.

`--all-targets` includes `#[cfg(test)]` and `tests/**`; the owner-narrow production command does not compile those targets. A failing test target blocks this later qualification. Do not remove or ignore a failing test to pass it. Native, relevance and scale qualification stays with its selected owner and stage. Prose-only edits require no Rust run.

<a id="documentation-only-checks"></a>
## Documentation edits

Run `git diff --check`. Verify changed links/anchors and source-backed claims against the current owner. When moving a page or heading, update its incoming links; when behavior changes, update the owner recipe and relevant task entry. Do not run Rust for prose-only edits or claim a full link crawl from checking selected pages.

<a id="what-to-update"></a>
## What to update

| Changed fact | Update |
|---|---|
| Product/security boundary | Architecture or local-scope owner |
| Behavior, errors or data lifetime | Owner recipe and direct consumers; link to rules instead of copying algorithms |
| Package, target or dependency | Actual manifests/callers and the code map |
| Stage, result or check scope | Existing work register once; keep prior evidence in history |

Keep navigation pages short: the README routes to owner recipes, this guide describes the edit loop, and AGENTS.md points to the right task and owner. Document invariants and selected mechanisms, not a design to instantiate verbatim.

## Publish

Re-read remote base/head before publishing to preserve concurrent work. Land a coherent change through a PR after its own relevant check, merge, and confirm the resulting main revision. Keep source/manifest/workflow changes explicit; a documentation-only landing contains only documentation. Link the actual command outcomes from that landing instead of maintaining a second report.
