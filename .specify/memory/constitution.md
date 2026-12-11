# Agent Sprawl Analyzer Constitution

The project discovers, maps and verifies enterprise AI agents by comparing what agents **claim** (declared) with what they **actually do** (observed). This constitution governs every spec, plan, task and pull request in this repository.

## Core Principles

### I. Declared and Observed Stay Separate (NON-NEGOTIABLE)

Data about what an agent claims (Agent Cards, MCP configs, code, owner records) and data about what an agent does (gateway traces, observed calls, edges derived from traffic) MUST be stored in separate records and MUST never be merged or overwritten by one another. Findings are the only place where the two meet, and every finding MUST reference the declared and/or observed evidence it was built from.

### II. Modules Talk Only Through the Core Data Model

The repository is one monorepo with six modules: `synthetic-company`, `collectors`, `core`, `analyzers`, `evals`, `ui`. Modules MUST exchange data only through the shared data model in `core` (database tables and Pydantic schemas) or through documented contracts (OpenAPI, OTLP span attributes, ground-truth schema). No module imports another module's internals, except that every Python module may import `sprawl_core`.

### III. Thin Slice First, Then Deepen

The system MUST work end to end (3 agents → gateway → store → one detector → basic view) before any single part becomes sophisticated. A spec that deepens one layer MUST NOT break the end-to-end path. Every merge to `main` leaves `make up` and the thin-slice demo working.

### IV. Measured, Not Claimed

Every detector MUST be scored against the synthetic company's answer key (`ground_truth.yaml`) with precision and recall, split by difficulty, including traps for false positives. Every LLM-based feature MUST record token usage, cost and latency, and MUST be compared against a non-LLM baseline where one exists.

### V. Deterministic by Default

Scenarios use fixed seeds. Every component that calls an LLM MUST support a `fake` mode (scripted or recorded responses) so that tests and CI run without an API key and produce the same results every time. Live LLM runs are opt-in and budget-capped.

### VI. Rules Before LLMs

Use plain rules, queries and graph traversal wherever the answer is deterministic (ownership, shadow agents, delegation paths, undeclared tools). Use the LLM (Claude) only where judgment is required (semantic drift, duplicate confirmation), and always behind a structured-output contract.

### VII. Small, Reviewable Pull Requests

One spec equals one pull request into `main`. Each PR MUST include tests, keep CI green, update documentation it affects, and be reviewable in under an hour. Work that grows beyond that is split into a new spec.

## Technology and Security Constraints

- **Backend**: Python 3.12, managed with `uv` workspaces; FastAPI; SQLAlchemy 2.x with Alembic migrations; Pydantic v2; Typer for CLIs.
- **Agents**: LangChain and LangGraph, using Claude through `langchain-anthropic`. Model names come from configuration (`ANTHROPIC_MODEL_AGENT`, `ANTHROPIC_MODEL_JUDGE`), never hard-coded.
- **Protocols**: MCP for tools (official `mcp` Python SDK); A2A for agent-to-agent calls (A2A Python SDK) with Agent Cards.
- **Traffic and policy**: agentgateway in front of all MCP and A2A traffic; OPA (Rego) for policy.
- **Telemetry**: OpenTelemetry SDK and Collector; Jaeger for viewing raw traces; normalized calls stored in Postgres.
- **Storage**: PostgreSQL 16 only. The delegation graph uses recursive SQL queries; no separate graph database.
- **UI**: React with TypeScript and Vite, Cytoscape.js for graphs, TanStack Query for data fetching, pnpm.
- **Runtime**: everything runs with Docker Compose on one machine. No Kubernetes.
- **Data**: all companies, people, customers and records are synthetic. No real personal data is ever used.
- **Secrets**: API keys live in `.env` (git-ignored); `.env.example` documents every variable. Secrets are never logged or committed.

## Development Workflow and Quality Gates

- Branch per spec, named `NNN-short-name` to match `specs/NNN-short-name/`.
- Before merge: `make lint` (ruff, mypy, eslint), `make test` (pytest, vitest) and `make eval` (fake mode) pass in CI.
- Test-first for detectors: write the fixture and the failing test from the answer key, then implement.
- Each spec's `tasks.md` checkboxes are ticked in the same PR that completes them.
- A spec's acceptance scenarios are the review checklist.

## Governance

This constitution supersedes other practices in this repository. Every plan includes a Constitution Check; any violation is justified in the plan's Complexity Tracking table or the plan is changed. Amendments are made by pull request that updates this file, bumps the version and records the date.

**Version**: 1.0.0 | **Ratified**: 2026-12-10 | **Last Amended**: 2026-12-10
