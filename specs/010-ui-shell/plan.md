# Implementation Plan: UI shell: agents and findings

**Branch**: `010-ui-shell` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

Minimal React app with two pages, a generated API client and component tests, completing the end-to-end thin slice from the deck.

## Technical Context

**Language/Version**: TypeScript 5, React 18

**Primary Dependencies**: Vite, React Router, TanStack Query, openapi-typescript, vitest, Testing Library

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
| III. Thin slice first | PASS | This spec completes the thin slice; README walkthrough proves it |
| IV. Measured, not claimed | PASS | Not a detector; no scoring required |
| V. Deterministic by default | PASS | No live LLM dependency in tests |
| VI. Rules before LLMs | PASS | No LLM used |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Pages

`AgentsPage.tsx`, `FindingsPage.tsx`, shared `Layout.tsx` with navigation.

### Client

`pnpm gen:api` generates types from `ui/api/openapi.json`.

## Project Structure

### Documentation (this feature)

```text
specs/010-ui-shell/
├── spec.md
├── plan.md
└── tasks.md
```

### Source Code (repository root)

```text
ui/web/src/
├── api/ (schema.d.ts generated, client.ts)
├── pages/ (AgentsPage.tsx, FindingsPage.tsx)
├── components/ (Layout.tsx, SeverityBadge.tsx, StatusBadge.tsx, EvidencePanel.tsx)
└── main.tsx
```

**Structure Decision**: Web UI in `ui/web`, consuming only the `ui/api` contract.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
