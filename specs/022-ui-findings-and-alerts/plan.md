# Implementation Plan: UI: findings workflow, alerts and eval results

**Branch**: `022-ui-findings-and-alerts` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

Add write actions to the API for finding status and policy decisions, an alert pipeline in the analyzer runner, and two UI pages (findings workflow, evals).

## Technical Context

**Language/Version**: Python 3.12 (backend), TypeScript 5 (UI)

**Primary Dependencies**: FastAPI, httpx (webhook), React, TanStack Query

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
| V. Deterministic by default | PASS | No live LLM dependency in tests |
| VI. Rules before LLMs | PASS | No LLM used |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Alerts

`alerts` table keyed by finding fingerprint; runner inserts on first detection; a sender posts to the webhook.

### Pages

`FindingsPage` gains actions; new `EvalsPage` and `AlertBell` components.

## Project Structure

### Documentation (this feature)

```text
specs/022-ui-findings-and-alerts/
├── spec.md
├── plan.md
└── tasks.md
```

### Source Code (repository root)

```text
analyzers/src/sprawl_analyzers/alerts.py
ui/api/src/sprawl_api/routers/ (findings.py, evals.py)
ui/web/src/pages/EvalsPage.tsx
ui/web/src/components/AlertBell.tsx
```

**Structure Decision**: Alerting in `analyzers`; endpoints in `ui/api`; pages in `ui/web`.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
