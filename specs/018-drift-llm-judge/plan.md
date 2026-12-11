# Implementation Plan: Drift detection: LLM judge

**Branch**: `018-drift-llm-judge` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

An LLM-judge drift detector with strict structured output, sampling, caching, cost tracking and fake-mode cassettes, evaluated head-to-head with the rules detector.

## Technical Context

**Language/Version**: Python 3.12 (backend), TypeScript 5 (UI)

**Primary Dependencies**: anthropic SDK (or langchain-anthropic), jsonschema, sprawl_core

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
| IV. Measured, not claimed | PASS | Compared against the rules baseline on quality and cost |
| V. Deterministic by default | PASS | Cassettes in CI |
| VI. Rules before LLMs | PASS | LLM used only for semantic drift; rules run first and suppress overlap |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Input

Declared: description, skills, scope, declared tools. Observed: up to 40 sampled calls with tool, arguments (trimmed) and origin. Context: agent's team from the HR feed.

### Output schema

`{drift: bool, type: 'scope'|'purpose'|'data_boundary'|'none', evidence_call_ids: [], confidence: 0..1, rationale: string (≤ 400 chars)}`.

### Labelled set

`evals/datasets/drift_v1.jsonl` with 30 hand-labelled samples; `make eval-judge` reports accuracy and a confusion matrix.

## Project Structure

### Documentation (this feature)

```text
specs/018-drift-llm-judge/
├── spec.md
├── plan.md
└── tasks.md
```

### Source Code (repository root)

```text
analyzers/src/sprawl_analyzers/drift/
├── judge.py
├── sampling.py
├── cassette.py
└── prompts/drift_judge_v1.md
evals/datasets/drift_v1.jsonl
evals/cassettes/drift_judge/
```

**Structure Decision**: Judge sits beside the rules detector under `analyzers/drift/`.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
