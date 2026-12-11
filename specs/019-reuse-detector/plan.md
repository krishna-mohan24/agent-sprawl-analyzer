# Implementation Plan: Reuse: duplicate and rebuilt capability detection

**Branch**: `019-reuse-detector` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

Two-signal candidate generation (declared embeddings plus observed tool overlap), Claude confirmation, a rebuilt-capability rule, and a check-before-build CLI and GitHub Action.

## Technical Context

**Language/Version**: Python 3.12 (backend), TypeScript 5 (UI)

**Primary Dependencies**: sentence-transformers, numpy, anthropic SDK, sprawl_core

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
| IV. Measured, not claimed | PASS | Scored against P08, P09 and trap T01; embeddings-only vs +Claude compared |
| V. Deterministic by default | PASS | Cassettes and committed embeddings in CI |
| VI. Rules before LLMs | PASS | Rebuilt capability is a rule; Claude only confirms duplicate candidates |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Scoring

candidate_score = 0.6 × cosine(declared) + 0.4 × jaccard(observed tools). Pairs above threshold go to the Claude check.

### Action

`.github/workflows/reuse-check.yml` runs the CLI for changed `card.yaml` files and writes `::warning` annotations.

## Project Structure

### Documentation (this feature)

```text
specs/019-reuse-detector/
├── spec.md
├── plan.md
└── tasks.md
```

### Source Code (repository root)

```text
analyzers/src/sprawl_analyzers/reuse/
├── embeddings.py
├── candidates.py
├── confirm.py
├── rebuilt.py
└── check_cli.py
.github/workflows/reuse-check.yml
```

**Structure Decision**: Reuse detector in `analyzers`; the CI workflow is a thin wrapper around its CLI.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
