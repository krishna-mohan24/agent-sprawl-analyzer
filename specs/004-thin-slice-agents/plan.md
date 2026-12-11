# Implementation Plan: Thin-slice agents and scenario runner

**Branch**: `004-thin-slice-agents` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

Create a common agent kit (A2A server, card, identity, config, fake/live model switch), then build the three demo-chain agents on it plus a YAML scenario runner.

## Technical Context

**Language/Version**: Python 3.12 (backend), TypeScript 5 (UI)

**Primary Dependencies**: langchain, langgraph, langchain-anthropic, langchain-mcp-adapters, a2a-sdk, PyYAML, Typer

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
| V. Deterministic by default | PASS | Fake mode with scripted responses; CI never calls Claude |
| VI. Rules before LLMs | PASS | Agents themselves use Claude; this is the synthetic workload, not a detector |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Phase 0: Research

Resolve these before implementation and record answers in `research.md` in this folder:

- **R1**: Confirm the A2A Python SDK version and how it serves the Agent Card at `/.well-known/agent-card.json`.
- **R2**: Choose the A2A extension URI and shape for the scope block (e.g. `https://agent-sprawl.dev/ext/scope/v1` with `access` and `data_boundary`).
- **R3**: Confirm `langchain-mcp-adapters` works with streamable HTTP and custom headers.

## Design

### Common kit

`lakeshore/agentkit/`: `config.py` (env), `model.py` (returns ChatAnthropic or a scripted fake chat model), `a2a_server.py`, `card.py` (builds cards from a per-agent `card.yaml`), `identity.py` (adds bearer key to httpx clients), `a2a_client.py`.

### Agents

`agents/sales_qa/` (LangChain tool-calling agent; only tool is an A2A call to Orchestrator). `agents/orchestrator/` (LangGraph router that picks a specialist). `agents/billing_assistant/` (LangGraph ReAct agent with Billing MCP tools).

### Scenarios

`synthetic-company/scenarios/*.yaml`. The runner sends the message to the entry agent over A2A, records the reply and compares the hop log with `expected_hops`.

## Project Structure

### Documentation (this feature)

```text
specs/004-thin-slice-agents/
├── spec.md
├── plan.md
├── research.md          # created during Phase 0
└── tasks.md
```

### Source Code (repository root)

```text
synthetic-company/
├── scenarios/sales-invoice-question.yaml
└── src/lakeshore/
    ├── agentkit/ (config.py, model.py, a2a_server.py, a2a_client.py, card.py, identity.py)
    ├── agents/
    │   ├── sales_qa/ (agent.py, card.yaml)
    │   ├── orchestrator/ (graph.py, card.yaml)
    │   └── billing_assistant/ (graph.py, card.yaml)
    └── runner.py
```

**Structure Decision**: Agents and their cards live in the synthetic company module; the shared agent kit prevents duplication across the 18 agents built in spec 011.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
