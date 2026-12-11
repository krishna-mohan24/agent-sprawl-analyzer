# Implementation Plan: Planted problems and answer key

**Branch**: `012-planted-problems` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

Implement the deck's ten planted problems and three traps as an overlay pack on the clean baseline, plus scenarios and the answer key the evals score against.

## Technical Context

**Language/Version**: Python 3.12 (backend), TypeScript 5 (UI)

**Primary Dependencies**: Agent kit, PyYAML, jsonschema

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
| IV. Measured, not claimed | PASS | Creates the answer key used to score every detector |
| V. Deterministic by default | PASS | No live LLM dependency in tests |
| VI. Rules before LLMs | PASS | No LLM used |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Problems and traps

See `problems.md`.

### Pack loader

`lakeshore/packs.py` merges card overrides, OWNERS/HR overrides and behaviour flags at agent start-up and when the scanner and HR loader run.

### Subtlety

P07 uses the allowed tool with plausible arguments; only reasoning about team scope reveals it. This is the case the LLM judge exists for.

## Project Structure

### Documentation (this feature)

```text
specs/012-planted-problems/
├── spec.md
├── plan.md
├── tasks.md
├── problems.md
└── contracts/ground-truth.md
```

### Source Code (repository root)

```text
synthetic-company/
├── ground_truth.yaml
├── ground_truth.schema.json
├── problem_packs/v1/ (cards/, owners.yaml, hr_overrides.json, behaviour.yaml, compose.override.yml)
├── scenarios/problems/*.yaml
└── src/lakeshore/
    ├── packs.py
    └── cron/shadow_crm_sync.py
```

**Structure Decision**: Problems are data overlays inside `synthetic-company`; no detector code knows about them.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
