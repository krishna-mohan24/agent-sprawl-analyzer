# Implementation Plan: Delegation graph and hidden reach

**Branch**: `016-delegation-graph` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

SQL-first graph analysis in Postgres: an effective-access query, a hidden-reach detector comparing reach with claims, and API endpoints for the UI.

## Technical Context

**Language/Version**: Python 3.12 (backend), TypeScript 5 (UI)

**Primary Dependencies**: See constitution technology constraints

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
| I. Declared and observed stay separate | PASS | Compares observed reach with the declared claim; evidence keeps both |
| II. Modules talk through the core data model | PASS | Reads and writes only through `sprawl_core` models and documented contracts |
| III. Thin slice first | PASS | Keeps `make up` and the thin-slice demo working |
| IV. Measured, not claimed | PASS | Scored against P03 and P04 |
| V. Deterministic by default | PASS | No live LLM dependency in tests |
| VI. Rules before LLMs | PASS | Graph traversal, no LLM |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Query

`graph/access.sql`: recursive CTE seeded by each agent's direct `uses` edges and walking `delegates`, carrying `path` arrays and stopping on cycle or depth.

### Claim check

Allowed if: declared access is not read-only AND (tool in declared tools OR reached via a declared delegate). Otherwise hidden reach.

## Project Structure

### Documentation (this feature)

```text
specs/016-delegation-graph/
├── spec.md
├── plan.md
└── tasks.md
```

### Source Code (repository root)

```text
analyzers/src/sprawl_analyzers/graph/
├── access.sql
├── access.py
└── hidden_reach.py
ui/api/src/sprawl_api/routers/agents.py  (add /access)
```

**Structure Decision**: Graph logic in `analyzers`; read endpoint added to `ui/api`.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
