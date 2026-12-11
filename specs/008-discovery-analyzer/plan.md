# Implementation Plan: Discovery analyzer and detector framework

**Branch**: `008-discovery-analyzer` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

Create `sprawl_analyzers` with the detector framework (protocol, runner, fingerprinting, auto-resolve) and the first detector, discovery, using plain SQL rules.

## Technical Context

**Language/Version**: Python 3.12 (backend), TypeScript 5 (UI)

**Primary Dependencies**: sprawl_core, Typer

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
| I. Declared and observed stay separate | PASS | Findings reference both sides; detector reads both, writes only findings |
| II. Modules talk through the core data model | PASS | Reads and writes only through `sprawl_core` models and documented contracts |
| III. Thin slice first | PASS | Keeps `make up` and the thin-slice demo working |
| IV. Measured, not claimed | PASS | Scored by the eval harness in spec 013 |
| V. Deterministic by default | PASS | No live LLM dependency in tests |
| VI. Rules before LLMs | PASS | Pure SQL rules, no LLM |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Framework

`base.py` (Detector protocol, FindingDraft), `runner.py` (dedupe, auto-resolve, timing), `registry.py` (detector list).

### Rules

Shadow: distinct caller_identity/workload in window with no current profile for the resolved agent. Shared credential: identity with count(distinct workload) > 1. Dormant: profile current and zero calls in window.

## Project Structure

### Documentation (this feature)

```text
specs/008-discovery-analyzer/
├── spec.md
├── plan.md
└── tasks.md
```

### Source Code (repository root)

```text
analyzers/src/sprawl_analyzers/
├── __main__.py
├── base.py
├── runner.py
├── registry.py
└── discovery.py
```

**Structure Decision**: All detectors live in `analyzers` and plug into one runner.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
