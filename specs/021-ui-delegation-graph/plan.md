# Implementation Plan: UI: delegation graph view

**Branch**: `021-ui-delegation-graph` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

A Cytoscape.js graph page fed by the existing API, with path highlighting and a declared-versus-observed panel.

## Technical Context

**Language/Version**: TypeScript 5, React 18

**Primary Dependencies**: cytoscape, cytoscape-fcose (layout), TanStack Query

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
| I. Declared and observed stay separate | PASS | Panel keeps declared and observed in separate columns |
| II. Modules talk through the core data model | PASS | Reads and writes only through `sprawl_core` models and documented contracts |
| III. Thin slice first | PASS | Keeps `make up` and the thin-slice demo working |
| IV. Measured, not claimed | PASS | Not a detector; no scoring required |
| V. Deterministic by default | PASS | No live LLM dependency in tests |
| VI. Rules before LLMs | PASS | No LLM used |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Components

`GraphPage.tsx`, `CompanyGraph.tsx` (Cytoscape wrapper), `AgentPanel.tsx`, `PathLegend.tsx`.

### Styling

Team colours from a fixed palette; risky tools as red diamonds with a label; shadow agents dashed.

## Project Structure

### Documentation (this feature)

```text
specs/021-ui-delegation-graph/
├── spec.md
├── plan.md
└── tasks.md
```

### Source Code (repository root)

```text
ui/web/src/
├── pages/GraphPage.tsx
└── components/graph/ (CompanyGraph.tsx, AgentPanel.tsx, PathLegend.tsx, styles.ts)
```

**Structure Decision**: New page and components in `ui/web`.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
