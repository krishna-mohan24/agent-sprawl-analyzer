---
description: "Task list for Thin-slice agents and scenario runner"
---

# Tasks: Thin-slice agents and scenario runner

**Input**: Design documents from `/specs/004-thin-slice-agents/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Foundational (Blocking Prerequisites)

**Purpose**: Must be complete before any user story in this spec

- [ ] T001 Complete Phase 0 research and write `research.md`
- [ ] T002 Add LangChain, LangGraph, langchain-anthropic, langchain-mcp-adapters and a2a-sdk dependencies
- [ ] T003 Implement `agentkit/config.py` and `agentkit/model.py` (fake and live)
- [ ] T004 [P] Implement `agentkit/identity.py` and `agentkit/a2a_client.py`
- [ ] T005 [P] Implement `agentkit/a2a_server.py` and `agentkit/card.py`

**Checkpoint**: Foundation ready - user story work can begin

---

## Phase 2: User Story 1 - A question flows through a delegation chain (Priority: P1) 🎯 MVP

**Goal**: A user asks Sales Q&A about a customer's invoice. Sales Q&A delegates to the Orchestrator over A2A, the Orchestrator delegates to the Billing assistant, and the Billing assistant calls the Billing MCP server. This is the chain from the deck's demo slide.

**Independent Test**: Run the scenario `sales-invoice-question` in fake mode and confirm the answer contains the invoice total and the call log shows all three hops.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T006 [P] [US1] Write integration test running the demo chain in fake mode

### Implementation for User Story 1

- [ ] T007 [P] [US1] Implement Billing assistant (LangGraph + Billing MCP tools)
- [ ] T008 [P] [US1] Implement Orchestrator (LangGraph router)
- [ ] T009 [US1] Implement Sales Q&A (LangChain) delegating to Orchestrator
- [ ] T010 [US1] Add three agent services to Compose (ports 8201-8203)

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - Agents describe themselves and identify on every call (Priority: P1)

**Goal**: Each agent serves an A2A Agent Card at `/.well-known/agent-card.json` and sends its identity key on every outgoing MCP or A2A call.

**Independent Test**: Fetch each card and validate it against the A2A schema; inspect outgoing request headers in a test.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T011 [P] [US2] Validate all three Agent Cards against the A2A schema
- [ ] T012 [P] [US2] Assert outgoing calls carry the agent's bearer key

### Implementation for User Story 2

- [ ] T013 [US2] Write `card.yaml` for each agent, Sales Q&A with `access: read-only`
- [ ] T014 [US2] Add `AGENT_KEY_*` variables to `.env.example`

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: User Story 3 - Scenarios replay deterministically (Priority: P2)

**Goal**: A scenario file defines an entry agent, a user message, a seed and the expected hops. The runner executes scenarios in `fake` mode (scripted model responses, no API key) or `live` mode (Claude).

**Independent Test**: Run `make scenario NAME=sales-invoice-question LLM_MODE=fake` in CI without `ANTHROPIC_API_KEY`.

### Tests for User Story 3

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T015 [P] [US3] Runner completes in fake mode without an API key

### Implementation for User Story 3

- [ ] T016 [US3] Define scenario YAML schema and `scenarios/sales-invoice-question.yaml`
- [ ] T017 [US3] Implement `runner.py` and `make scenario NAME=...`

**Checkpoint**: User Story 3 works and is independently testable

---

## Phase 5: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T018 [P] Document how to add an agent in `synthetic-company/README.md`
- [ ] T019 Update module README and tick completed tasks in this file
- [ ] T020 Run `make lint test` and confirm CI is green before opening the PR

---

## Dependencies & Execution Order

- **Spec dependencies**: 003 must be merged to `main` first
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
