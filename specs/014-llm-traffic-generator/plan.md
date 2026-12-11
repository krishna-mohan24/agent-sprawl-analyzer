# Implementation Plan: LLM-driven traffic generator

**Branch**: `014-llm-traffic-generator` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

A traffic generator in `synthetic-company` with templates, caps and usage tracking, plus snapshot export/import consumed by the eval harness.

## Technical Context

**Language/Version**: Python 3.12 (backend), TypeScript 5 (UI)

**Primary Dependencies**: Agent kit, sprawl_core, Typer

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
| IV. Measured, not claimed | PASS | Not a detector; no scoring required |
| V. Deterministic by default | PASS | Live mode is opt-in and capped; snapshots make results replayable |
| VI. Rules before LLMs | PASS | LLM is the synthetic workload, not a detector |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Templates

`traffic/templates/<agent>.yaml` with message patterns and slots.

### Snapshots

`evals/snapshots/<name>/` as JSONL per table, loaded through `sprawl_core` repositories.

## Project Structure

### Documentation (this feature)

```text
specs/014-llm-traffic-generator/
├── spec.md
├── plan.md
└── tasks.md
```

### Source Code (repository root)

```text
synthetic-company/src/lakeshore/traffic/ (generator.py, templates/)
evals/src/sprawl_evals/snapshots.py
evals/snapshots/
```

**Structure Decision**: Generation belongs to the company module; snapshots belong to evals.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
