# ELIOT Search

Local search and navigation for large code, text and research collections: a local search engine for agents.
It helps them understand what a project is, where things are, how they work and why, and find evidence by name,
words or meaning with few calls, source reads and context bytes. One OS account and plain local storage.
No application encryption, key management, pairing or multi-user access platform.

**Connected:** explicit file/tree indexing, retained Search and Raw/DecodedUtf8 Exact, live windows,
CLI/MCP delivery and stopped-root GC/export/import. Search returns verified retained excerpts and citations.
**Next:** the [planned order](docs/implementation/README.md#next-product-work): ship main to the agents, direct
reads, then an embedded index with no separate server, concurrent readers and no size ceilings, followed by name
and semantic discovery, structure, research documents, code relations, history and notes. None of these is
implemented. Today's implementation still needs an operator-started same-host Qdrant and has corpus caps,
whole-generation updates and exclusive root ownership; [recorded qualification](docs/audit/ANALYSIS_REGISTRY.md#evidence-status)
does not establish general large-corpus or current-head performance.

| Need | Start here |
|---|---|
| Product and boundaries | [Architecture](docs/architecture/README.md), [local scope](docs/architecture/LOCAL_SCOPE.md) |
| Implement | [Next task](docs/audit/ANALYSIS_REGISTRY.md#resume) → [selected slice](docs/implementation/README.md#next-product-work) → its owner |
| Cleanup decisions for every package | [Workspace map](docs/audit/WORKSPACE_MEMBER_DISPOSITION_2026-10-21.md#package-register) |
| Find code and check a change | [Code map](docs/implementation/CODE_MAP.md), [working guide](docs/implementation/WORKING_GUIDE.md) |
| Find a specific rule | [Documentation index](docs/README.md) |
| Run | [Quickstart](QUICKSTART.md), with exact scope records linked from the work register |
| Agent/MCP delivery | [Package/skill source](integrations/eliot-search/README.md), [MCP owner](bins/eliot-search-mcp/FUNCTIONS.md) |

Use `index PATH` on an initialized root to admit/refresh that scope; bare `index` refreshes stored selections.
Foreground `watch` repeats that operation without overlapping children. Search stays read-only. See
[Quickstart](QUICKSTART.md) for runnable commands and limits. Native client/package evidence is in
[AD1](docs/audit/ANALYSIS_REGISTRY.md#agent-delivery); current source and historically installed binaries have
separate provenance. Do not restore retired source or qualification frameworks.

## License

See [LICENSE](LICENSE).
