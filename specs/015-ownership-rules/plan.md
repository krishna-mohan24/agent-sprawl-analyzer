# Implementation Plan: Ownership rules

**Branch**: `015-ownership-rules` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

A rules-only detector over Agent and Owner records, plugged into the runner from spec 008 and scored by the eval harness.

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
| I. Declared and observed stay separate | PASS | Does not mix declared and observed records |
| II. Modules talk through the core data model | PASS | Reads and writes only through `sprawl_core` models and documented contracts |
| III. Thin slice first | PASS | Keeps `make up` and the thin-slice demo working |
| IV. Measured, not claimed | PASS | Scored against P10 by `make eval` |
| V. Deterministic by default | PASS | No live LLM dependency in tests |
| VI. Rules before LLMs | PASS | Pure rules |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Rules

Orphaned: primary owner status = departed. Ownerless: primary owner null. No backup: backup null. Overload: count(agents) by primary owner > N.

## Project Structure

### Documentation (this feature)

```text
specs/015-ownership-rules/
├── spec.md
├── plan.md
└── tasks.md
```

### Source Code (repository root)

```text
analyzers/src/sprawl_analyzers/ownership.py
```

**Structure Decision**: New detector in `analyzers`, registered in `registry.py`.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
