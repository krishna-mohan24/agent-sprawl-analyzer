# Implementation Plan: Demo, write-up and open benchmark

**Branch**: `023-demo-and-benchmark-release` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

Package the finished system: a one-command demo of the deck's story, a write-up with generated numbers, and a documented benchmark with an external scoring entry point.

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
| IV. Measured, not claimed | PASS | Write-up numbers come from eval reports, never typed by hand |
| V. Deterministic by default | PASS | No live LLM dependency in tests |
| VI. Rules before LLMs | PASS | No LLM used |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Demo flow

up → seed tools and HR → baseline scenarios → pack v1 → problem scenarios → scan → analyze → open `http://localhost:5173/graph?finding=<P03>`.

### Findings JSON

Array of `{type, agents[], evidence?}`; validated against a schema in `sprawl_evals`.

## Project Structure

### Documentation (this feature)

```text
specs/023-demo-and-benchmark-release/
├── spec.md
├── plan.md
└── tasks.md
```

### Source Code (repository root)

```text
docs/ (demo-script.md, writeup.md)
synthetic-company/BENCHMARK.md
evals/src/sprawl_evals/external.py
Makefile (demo, writeup-tables)
```

**Structure Decision**: Release material in `docs` and module READMEs; external scoring in `evals`.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
