# Implementation Plan: Mock MCP tool servers

**Branch**: `003-mock-tool-servers` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

One small shared helper builds FastMCP servers from seeded fake data; seven thin server modules define their actions; a catalog file and seed command populate the Tool table.

## Technical Context

**Language/Version**: Python 3.12 (backend), TypeScript 5 (UI)

**Primary Dependencies**: mcp (FastMCP), Faker (seeded), PyYAML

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

### Shared helper

`lakeshore/tools/base.py` creates a FastMCP app, a seeded Faker and a `risky_action` decorator that logs `{server, action, args}` and returns `{status: 'ok', simulated: true}`.

### Data sizes

CRM 200 customers; Billing 500 invoices; HR 60 employees across 5 teams; Ticketing 300 tickets; Warehouse 3 tables; IAM 80 grants.

### Compose

One image, seven services selected by `TOOL_SERVER` env var, ports 8101-8107.

## Project Structure

### Documentation (this feature)

```text
specs/003-mock-tool-servers/
├── spec.md
├── plan.md
└── tasks.md
```

### Source Code (repository root)

```text
synthetic-company/
├── tools/catalog.yaml
└── src/lakeshore/tools/
    ├── base.py
    ├── crm.py  billing.py  hr.py  ticketing.py
    ├── warehouse.py  messaging.py  iam.py
    ├── __main__.py          (selects server by TOOL_SERVER)
    └── seed_catalog.py
```

**Structure Decision**: Tool servers belong to the synthetic company module; the catalog is loaded into `core` through repositories.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
