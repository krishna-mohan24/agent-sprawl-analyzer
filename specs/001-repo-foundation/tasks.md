---
description: "Task list for Repository foundation"
---

# Tasks: Repository foundation

**Input**: Design documents from `/specs/001-repo-foundation/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Setup

**Purpose**: Project initialization for this feature

- [x] T001 Create root folders and `.gitignore` (include `.env`, `.venv`, `node_modules`, `dist`)
- [x] T002 Create root `pyproject.toml` declaring the uv workspace and shared ruff/mypy/pytest config
- [x] T003 [P] Create `core/pyproject.toml` and `core/src/sprawl_core/__init__.py` with version
- [ ] T004 [P] Create packages `collectors`, `analyzers`, `evals`, `synthetic-company` (package `lakeshore`), `ui/api` (package `sprawl_api`) the same way
- [ ] T005 [P] Scaffold `ui/web` with pnpm create vite (react-ts), add eslint and vitest

---

## Phase 2: User Story 1 - Run the project locally with one command (Priority: P1) 🎯 MVP

**Goal**: A developer clones the repository, copies `.env.example` to `.env`, runs `make up` and `make test`, and sees Postgres healthy and an empty test suite pass.

**Independent Test**: On a clean machine with Docker and uv installed, run `make up && make test` and confirm both succeed.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T006 [P] [US1] Add `core/tests/test_smoke.py` asserting the package imports and reports a version
- [ ] T007 [P] [US1] Add `ui/web/src/App.test.tsx` rendering the placeholder app

### Implementation for User Story 1

- [ ] T008 [US1] Write `docker-compose.yml` with `postgres:16` service, health check and named volume
- [ ] T009 [US1] Write `.env.example` with `POSTGRES_*` variables and comments
- [ ] T010 [US1] Write `Makefile` targets up, down, clean, test, lint, fmt with clear error when `.env` is missing
- [ ] T011 [US1] Write root `README.md` with thesis and quickstart; copy the deck to `docs/agent-sprawl-deck.html`

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - Every pull request is checked automatically (Priority: P2)

**Goal**: Opening a pull request runs lint, type checks and tests in CI and reports a pass or fail status.

**Independent Test**: Open a PR with a deliberate lint error and confirm CI fails; fix it and confirm CI passes.

### Implementation for User Story 2

- [ ] T012 [US2] Write `.github/workflows/ci.yml` with python and web jobs and a Postgres service container
- [ ] T013 [P] [US2] Add gitleaks secret-scan step
- [ ] T014 [P] [US2] Add `.pre-commit-config.yaml` with ruff and end-of-file fixers
- [ ] T015 [US2] Verify CI fails on an intentional lint error, then remove it

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T016 [P] Add `docs/roadmap.md` linking to every spec folder
- [ ] T017 Update module README and tick completed tasks in this file
- [ ] T018 Run `make lint test` and confirm CI is green before opening the PR

---

## Dependencies & Execution Order

- **Spec dependencies**: None must be merged to `main` first
- **Setup and Foundational** phases block all user stories in this spec
- **User stories** proceed in priority order (P1 → P2 → P3); each is independently testable
- **Within each story**: tests first, then models, then services, then CLI/API wiring

## Implementation Strategy

1. Complete Setup and Foundational phases
2. Complete User Story 1, then STOP and validate it against its acceptance scenarios
3. Add remaining stories one at a time, validating each
4. Finish Polish, then open one PR for this spec

## Notes

- [P] tasks touch different files and have no dependencies
- Commit after each task or logical group
- Avoid same-file conflicts between [P] tasks
