# Implementation Plan: Trace ingestion

**Branch**: `006-trace-ingestion` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

A FastAPI ingestion service in `collectors` receives OTLP JSON from the collector, normalises spans per the span contract and writes ObservedCall and Edge rows through `sprawl_core` repositories.

## Technical Context

**Language/Version**: Python 3.12 (backend), TypeScript 5 (UI)

**Primary Dependencies**: FastAPI, uvicorn, opentelemetry-proto (JSON parsing), sprawl_core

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
| I. Declared and observed stay separate | PASS | Writes observed records only |
| II. Modules talk through the core data model | PASS | Consumes the span contract; writes via `sprawl_core` repositories |
| III. Thin slice first | PASS | Keeps `make up` and the thin-slice demo working |
| IV. Measured, not claimed | PASS | Not a detector; no scoring required |
| V. Deterministic by default | PASS | No live LLM dependency in tests |
| VI. Rules before LLMs | PASS | No LLM used |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Flow

collector → `otlphttp` exporter (JSON) → `POST /v1/traces` → parse resource/scope spans → filter spans with `sprawl.protocol` → normalise → upsert call → upsert edge.

### Re-linking

A background task every 30 s fills missing parent_call_id and re-resolves `caller_agent_id` for calls whose identity has since been registered.

## Project Structure

### Documentation (this feature)

```text
specs/006-trace-ingestion/
├── spec.md
├── plan.md
└── tasks.md
```

### Source Code (repository root)

```text
collectors/src/sprawl_collectors/ingest/
├── app.py          (FastAPI, /v1/traces, /metrics, /health)
├── normalize.py    (span → ObservedCall)
├── edges.py
└── relink.py
collectors/otel/collector.yaml   (add otlphttp exporter)
```

**Structure Decision**: Ingestion is a collector concern; it only writes through `sprawl_core`.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
