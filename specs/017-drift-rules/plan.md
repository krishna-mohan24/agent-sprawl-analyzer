# Implementation Plan: Drift detection: rules

**Branch**: `017-drift-rules` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

A rules-only drift detector joining observed calls to the time-valid declared profile, plus an `external` flag in the tool catalog.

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
| I. Declared and observed stay separate | PASS | Time-valid comparison of the two sides |
| II. Modules talk through the core data model | PASS | Reads and writes only through `sprawl_core` models and documented contracts |
| III. Thin slice first | PASS | Keeps `make up` and the thin-slice demo working |
| IV. Measured, not claimed | PASS | Scored against P05, P06 and trap T02 |
| V. Deterministic by default | PASS | No live LLM dependency in tests |
| VI. Rules before LLMs | PASS | Rules only; the LLM judge is spec 018 |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Join

ObservedCall c JOIN DeclaredProfile p ON p.agent_id = c.caller_agent_id AND c.started_at >= p.valid_from AND (p.valid_to IS NULL OR c.started_at < p.valid_to).

### Catalog

Add `external: true` to `send_external_email` and `export_data` in `tools/catalog.yaml` and a column on Tool (migration).

## Project Structure

### Documentation (this feature)

```text
specs/017-drift-rules/
├── spec.md
├── plan.md
└── tasks.md
```

### Source Code (repository root)

```text
analyzers/src/sprawl_analyzers/drift/rules.py
synthetic-company/tools/catalog.yaml  (external flag)
core/migrations/versions/xxxx_tool_external.py
```

**Structure Decision**: Drift detectors live together under `analyzers/drift/`.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
