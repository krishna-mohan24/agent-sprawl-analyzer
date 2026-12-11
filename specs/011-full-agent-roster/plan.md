# Implementation Plan: Full agent roster and HR feed

**Branch**: `011-full-agent-roster` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

Build the rest of the company on the agent kit from spec 004, add the HR feed loader and baseline scenarios, and prove the clean baseline produces no findings.

## Technical Context

**Language/Version**: Python 3.12 (backend), TypeScript 5 (UI)

**Primary Dependencies**: Agent kit from spec 004, sprawl_core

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
| I. Declared and observed stay separate | PASS | Does not mix declared and observed records |
| II. Modules talk through the core data model | PASS | Reads and writes only through `sprawl_core` models and documented contracts |
| III. Thin slice first | PASS | Keeps `make up` and the thin-slice demo working |
| IV. Measured, not claimed | PASS | Establishes the clean baseline used as the false-positive floor in evals |
| V. Deterministic by default | PASS | No live LLM dependency in tests |
| VI. Rules before LLMs | PASS | No LLM used |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Roster

See `roster.md` in this folder.

### Compose

One image for all agents; services select the agent by `AGENT_SLUG`. Ports 8201-8218.

### HR feed

`lakeshore/org/hr_loader.py` validates and upserts teams and owners via `sprawl_core`.

## Project Structure

### Documentation (this feature)

```text
specs/011-full-agent-roster/
├── spec.md
├── plan.md
├── tasks.md
└── roster.md
```

### Source Code (repository root)

```text
synthetic-company/
├── org/hr_feed.json
├── scenarios/baseline/*.yaml
└── src/lakeshore/
    ├── agents/<15 new agent folders, each with agent code, card.yaml, OWNERS.yaml>
    └── org/hr_loader.py
```

**Structure Decision**: All company content stays in `synthetic-company`.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
