# Feature Specification: Repository foundation

**Feature Branch**: `001-repo-foundation`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Set up the monorepo with six modules, tooling, Docker Compose and CI so every later spec has a working base."

**Milestone**: M1 Foundation and thin slice | **Depends on**: None | **Estimate**: 4-6 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Run the project locally with one command (Priority: P1)

A developer clones the repository, copies `.env.example` to `.env`, runs `make up` and `make test`, and sees Postgres healthy and an empty test suite pass.

**Why this priority**: Every later spec depends on a working, repeatable local environment.

**Independent Test**: On a clean machine with Docker and uv installed, run `make up && make test` and confirm both succeed.

**Acceptance Scenarios**:

1. **Given** a fresh clone, **When** the developer runs `make up`, **Then** Postgres starts and reports healthy within 60 seconds
2. **Given** the stack is running, **When** the developer runs `make test`, **Then** pytest and vitest run across all modules and pass
3. **Given** the stack is running, **When** the developer runs `make down`, **Then** all containers stop and no data volumes are deleted unless `make clean` is used

---

### User Story 2 - Every pull request is checked automatically (Priority: P2)

Opening a pull request runs lint, type checks and tests in CI and reports a pass or fail status.

**Why this priority**: Small PRs only stay safe if checks run on every one of them (constitution VII).

**Independent Test**: Open a PR with a deliberate lint error and confirm CI fails; fix it and confirm CI passes.

**Acceptance Scenarios**:

1. **Given** a PR with a ruff violation, **When** CI runs, **Then** the lint job fails and names the file
2. **Given** a clean PR, **When** CI runs, **Then** lint, type check and test jobs pass in under 5 minutes

---

### Edge Cases

- What happens when port 5432 is already in use? `make up` fails with a clear message naming the port and the `.env` variable to change.
- What happens when `.env` is missing? `make up` stops and tells the developer to copy `.env.example`.
- What happens when Docker is not running? Make targets fail fast with a readable error.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Repository MUST contain the six module folders `synthetic-company/`, `collectors/`, `core/`, `analyzers/`, `evals/`, `ui/`, plus `docs/` and `specs/`.
- **FR-002**: Python modules MUST be members of one `uv` workspace targeting Python 3.12, each with its own `pyproject.toml` and `src/` layout.
- **FR-003**: Repository MUST configure ruff (lint and format), mypy (strict for `core`) and pytest at the workspace root.
- **FR-004**: `ui/web/` MUST be initialised as a pnpm + Vite + React + TypeScript project with eslint and vitest.
- **FR-005**: `docker-compose.yml` MUST define a `postgres` service (PostgreSQL 16) with a health check and a named volume.
- **FR-006**: Repository MUST provide a `Makefile` with targets `up`, `down`, `clean`, `test`, `lint`, `fmt`.
- **FR-007**: `.env.example` MUST list every environment variable with a comment; `.env` MUST be git-ignored.
- **FR-008**: CI (GitHub Actions) MUST run lint, type check and tests for Python and TypeScript on every pull request.
- **FR-009**: Repository MUST include pre-commit hooks for ruff and end-of-file fixes.
- **FR-010**: Root `README.md` MUST explain the project thesis in two sentences and give a quickstart.
- **FR-011**: `docs/` MUST contain the project deck (`docs/agent-sprawl-deck.html`) and the roadmap.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A new developer reaches green `make test` in under 10 minutes from clone.
- **SC-002**: CI completes in under 5 minutes for a PR that changes one module.
- **SC-003**: Zero secrets are present in the repository (checked by a secret-scan step in CI).

## Assumptions

- Developer has Docker, uv, Node 20+ and pnpm installed.
- Repository is hosted on GitHub.
- MIT licence is used for the project.
