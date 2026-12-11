# Implementation Plan: Eval harness

**Branch**: `013-eval-harness` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

An `evals` package that orchestrates a full run, loads the answer key, matches findings, computes metrics and writes reports, with a CI regression gate.

## Technical Context

**Language/Version**: Python 3.12 (backend), TypeScript 5 (UI)

**Primary Dependencies**: sprawl_core, PyYAML, Jinja2 (Markdown report), Typer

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
| IV. Measured, not claimed | PASS | This is the measurement system |
| V. Deterministic by default | PASS | CI uses fake mode; reproducibility is a success criterion |
| VI. Rules before LLMs | PASS | No LLM used |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Pipeline

reset DB → `make up PROBLEM_PACK=…` → seed tools and HR → scenarios → wait for ingestion → scan → analyze → score.

### Usage tracking

Add `llm_usage` table and `record_llm_usage(detector, model, input_tokens, output_tokens, cost_usd, latency_ms)` to `sprawl_core`.

## Project Structure

### Documentation (this feature)

```text
specs/013-eval-harness/
├── spec.md
├── plan.md
└── tasks.md
```

### Source Code (repository root)

```text
evals/
├── baseline.json
├── reports/
└── src/sprawl_evals/
    ├── __main__.py
    ├── pipeline.py
    ├── ground_truth.py
    ├── scoring.py
    └── report.py  (+ templates/report.md.j2)
core/src/sprawl_core/usage.py
```

**Structure Decision**: Scoring lives in `evals`; it reads findings and the answer key only.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
