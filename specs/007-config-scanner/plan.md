# Implementation Plan: Config scanner

**Branch**: `007-config-scanner` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

A scanner package with three parsers (Agent Card, MCP config, Python AST) feeding one normaliser that writes versioned DeclaredProfiles.

## Technical Context

**Language/Version**: Python 3.12 (backend), TypeScript 5 (UI)

**Primary Dependencies**: Python `ast`, jsonschema, Typer, sprawl_core

**Storage**: PostgreSQL 16

**Testing**: pytest (Python), vitest (TypeScript)

**Target Platform**: Linux containers via Docker Compose on a single machine

**Project Type**: Monorepo: web service + CLIs + web UI

**Performance Goals**: Sized for the synthetic company (18 agents); must stay usable at 100 agents

**Constraints**: Runs offline in fake-LLM mode; no real personal data

**Scale/Scope**: 18 agents, 7 tool servers, 5 teams

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Status | How this plan complies |
|---|---|---|
| I. Declared and observed stay separate | PASS | Writes declared records only; versioning enforced by `sprawl_core` |
| II. Modules talk through the core data model | PASS | Reads and writes only through `sprawl_core` models and documented contracts |
| III. Thin slice first | PASS | Keeps `make up` and the thin-slice demo working |
| IV. Measured, not claimed | PASS | Not a detector; no scoring required |
| V. Deterministic by default | PASS | No live LLM dependency in tests |
| VI. Rules before LLMs | PASS | No LLM used |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Parsers

`cards.py`, `mcp_config.py`, `code.py`. Each returns a `DeclaredClaim` dataclass; `normalize.py` merges claims per agent slug.

### Code fingerprints

Detect imports of `langchain`, `langgraph`; calls to `create_react_agent`, `StateGraph`, `.bind_tools`; MCP client URLs and server names in string literals.

## Project Structure

### Documentation (this feature)

```text
specs/007-config-scanner/
├── spec.md
├── plan.md
└── tasks.md
```

### Source Code (repository root)

```text
collectors/src/sprawl_collectors/scanner/
├── __main__.py   (Typer CLI)
├── cards.py
├── mcp_config.py
├── code.py
└── normalize.py
```

**Structure Decision**: Scanner is the declared-side collector in `collectors`.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
