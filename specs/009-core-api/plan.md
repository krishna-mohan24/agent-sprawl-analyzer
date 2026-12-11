# Implementation Plan: Read API for the UI

**Branch**: `009-core-api` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

A thin FastAPI backend-for-frontend in `ui/api` that queries `sprawl_core` and returns UI-shaped JSON, with a committed OpenAPI contract the UI generates its client from.

## Technical Context

**Language/Version**: Python 3.12 (backend), TypeScript 5 (UI)

**Primary Dependencies**: FastAPI, uvicorn, sprawl_core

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
| I. Declared and observed stay separate | PASS | Detail response keeps declared and observed separate |
| II. Modules talk through the core data model | PASS | Reads and writes only through `sprawl_core` models and documented contracts |
| III. Thin slice first | PASS | Keeps `make up` and the thin-slice demo working |
| IV. Measured, not claimed | PASS | Not a detector; no scoring required |
| V. Deterministic by default | PASS | No live LLM dependency in tests |
| VI. Rules before LLMs | PASS | No LLM used |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Routers

`agents.py`, `findings.py`, `graph.py`, each using `sprawl_core` repositories.

### Contract

`make openapi` exports `openapi.json`; CI regenerates and diffs it.

## Project Structure

### Documentation (this feature)

```text
specs/009-core-api/
├── spec.md
├── plan.md
├── tasks.md
└── contracts/ (openapi.json is generated into ui/api/)
```

### Source Code (repository root)

```text
ui/api/
├── openapi.json
└── src/sprawl_api/
    ├── app.py
    └── routers/ (agents.py, findings.py, graph.py)
```

**Structure Decision**: The API belongs to the `ui` module as its backend.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
