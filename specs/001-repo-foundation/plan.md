# Implementation Plan: Repository foundation

**Branch**: `001-repo-foundation` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

Create the monorepo skeleton exactly as described in the deck (six modules talking through `core`), wire up uv, pnpm, Docker Compose, Make and CI so every later spec lands on a green base.

## Technical Context

**Language/Version**: Python 3.12 (backend), TypeScript 5 (UI)

**Primary Dependencies**: uv, ruff, mypy, pytest, pnpm, Vite, React, eslint, vitest, Docker Compose, GitHub Actions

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
| II. Modules talk through the core data model | PASS | Creates the six module folders and the `core` package other modules depend on |
| III. Thin slice first | PASS | Establishes `make up` that later specs extend |
| IV. Measured, not claimed | PASS | Not a detector; no scoring required |
| V. Deterministic by default | PASS | No live LLM dependency in tests |
| VI. Rules before LLMs | PASS | No LLM used |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Design

### Workspace layout

One `uv` workspace at the root with members `core`, `collectors`, `analyzers`, `evals`, `synthetic-company`, `ui/api`. Package import names: `sprawl_core`, `sprawl_collectors`, `sprawl_analyzers`, `sprawl_evals`, `lakeshore`, `sprawl_api`. Each package starts with a trivial module and one passing test.

### Make targets

`up`: docker compose up -d --wait. `down`: docker compose down. `clean`: down with volumes. `test`: `uv run pytest` and `pnpm -C ui/web test`. `lint`: ruff check, ruff format --check, mypy, eslint. `fmt`: ruff format and eslint --fix.

### CI

One workflow with two jobs (python, web). Python job: setup uv, `uv sync`, lint, mypy, pytest with a Postgres service container. Web job: pnpm install, eslint, vitest. Add `gitleaks` secret scan.

## Project Structure

### Documentation (this feature)

```text
specs/001-repo-foundation/
├── spec.md
├── plan.md
└── tasks.md
```

### Source Code (repository root)

```text
agent-sprawl-analyzer/
├── .github/workflows/ci.yml
├── .specify/memory/constitution.md
├── core/            (pyproject.toml, src/sprawl_core/, tests/)
├── collectors/      (pyproject.toml, src/sprawl_collectors/, tests/)
├── analyzers/       (pyproject.toml, src/sprawl_analyzers/, tests/)
├── evals/           (pyproject.toml, src/sprawl_evals/, tests/)
├── synthetic-company/ (pyproject.toml, src/lakeshore/, tests/)
├── ui/
│   ├── api/         (pyproject.toml, src/sprawl_api/, tests/)
│   └── web/         (package.json, src/, vite.config.ts)
├── docs/            (agent-sprawl-deck.html, roadmap.md)
├── specs/
├── docker-compose.yml
├── Makefile
├── pyproject.toml   (uv workspace root)
├── .env.example
└── README.md
```

**Structure Decision**: Monorepo with six modules as defined in the deck; Python packages under `src/` layout in one uv workspace, the web UI as a pnpm project under `ui/web`.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
