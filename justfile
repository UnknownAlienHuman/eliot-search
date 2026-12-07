# Project command API. Without this file `just` climbs to C:\Development\Rust and checks the wrong workspace.
# The commands are the working guide's (docs/implementation/WORKING_GUIDE.md#merge-gate); change them there first.
set shell := ["pwsh.exe", "-NoProfile", "-ExecutionPolicy", "Bypass", "-Command"]

alias q := quick
alias v := verify

metadata:
    cargo metadata --format-version 1 --no-deps | Out-Null; if ($LASTEXITCODE) { exit $LASTEXITCODE }; "cargo metadata ok"

fmt-check:
    cargo fmt --check

# Narrow loop for one changed owner: `just clippy search-runtime-owner lib` or `just clippy eliot-searchd bin`.
clippy package target="lib":
    if ("{{target}}" -eq "bin") { cargo clippy --locked -p {{package}} --bin {{package}} -- -D warnings } else { cargo clippy --locked -p {{package}} --lib -- -D warnings }

check:
    cargo check --workspace --all-targets --locked

test:
    cargo test --workspace --locked

deny:
    cargo deny --locked check

quick: fmt-check
    cargo clippy --workspace --all-targets --locked -- -D warnings

verify: quick test deny
