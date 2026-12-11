# Implementation Plan: Core data model

**Branch**: `002-core-data-model` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

Implement the data model from the deck as `sprawl_core`: SQLAlchemy models, an Alembic migration, repository functions and exported schemas, with declared and observed data in separate tables.

## Technical Context

**Language/Version**: Python 3.12 (backend), TypeScript 5 (UI)

**Primary Dependencies**: SQLAlchemy 2.x, Alembic, psycopg 3, Pydantic v2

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
| I. Declared and observed stay separate | PASS | Separate tables; versioned declared profiles; findings hold references to both |
| II. Modules talk through the core data model | PASS | Defines the model all other modules use |
| III. Thin slice first | PASS | Keeps `make up` and the thin-slice demo working |
| IV. Measured, not claimed | PASS | Not a detector; no scoring required |
| V. Deterministic by default | PASS | No live LLM dependency in tests |
| VI. Rules before LLMs | PASS | No LLM used |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Entities

See `data-model.md` in this folder for every field and enum.

### Repositories

One module per aggregate (`owners.py`, `agents.py`, `declared.py`, `observed.py`, `findings.py`). Upserts are idempotent: profiles keyed on (agent, source, content_hash); calls on span_id; findings on fingerprint.

### Testing

pytest fixture creates a fresh schema per test session using the Compose Postgres (CI uses a service container).

## Project Structure

### Documentation (this feature)

```text
specs/002-core-data-model/
├── spec.md
├── plan.md
├── tasks.md
└── data-model.md
```

### Source Code (repository root)

```text
core/
├── alembic.ini
├── migrations/versions/0001_initial.py
├── schemas/                 (exported JSON Schema)
├── src/sprawl_core/
│   ├── enums.py
│   ├── models.py
│   ├── db.py
│   ├── schemas.py           (Pydantic)
│   ├── export_schemas.py
│   └── repositories/ (owners.py, agents.py, declared.py, observed.py, findings.py)
└── tests/
```

**Structure Decision**: All model code lives in `core`; other modules import `sprawl_core` only.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
