# Implementation Plan: Policy feedback to the gateway

**Branch**: `020-policy-feedback` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

Template-based Rego generation with tests, a suggestion store, human approval through CLI and API, and OPA hot reload, closing the loop from findings back to the gateway.

## Technical Context

**Language/Version**: Python 3.12 (backend), TypeScript 5 (UI)

**Primary Dependencies**: Jinja2 (Rego templates), OPA CLI in the analyzer image, sprawl_core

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
| I. Declared and observed stay separate | PASS | Enforcement produces new observed calls with status denied |
| II. Modules talk through the core data model | PASS | Reads and writes only through `sprawl_core` models and documented contracts |
| III. Thin slice first | PASS | Keeps `make up` and the thin-slice demo working |
| IV. Measured, not claimed | PASS | Not a detector; no scoring required |
| V. Deterministic by default | PASS | No live LLM dependency in tests |
| VI. Rules before LLMs | PASS | Deterministic templates; no LLM in policy generation |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Templates

`policy/templates/*.rego.j2` with matching `*_test.rego.j2`.

### Reload

OPA runs with `--watch` on the policies folder; approval writes the file atomically.

## Project Structure

### Documentation (this feature)

```text
specs/020-policy-feedback/
├── spec.md
├── plan.md
└── tasks.md
```

### Source Code (repository root)

```text
analyzers/src/sprawl_analyzers/policy/ (generate.py, templates/, cli.py)
collectors/gateway/policies/generated/
ui/api/src/sprawl_api/routers/policies.py
```

**Structure Decision**: Policy generation in `analyzers`, policy files in `collectors/gateway/policies`, endpoints in `ui/api`.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
