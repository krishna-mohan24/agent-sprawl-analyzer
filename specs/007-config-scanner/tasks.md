---
description: "Task list for Config scanner"
---

# Tasks: Config scanner

**Input**: Design documents from `/specs/007-config-scanner/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Foundational (Blocking Prerequisites)

**Purpose**: Must be complete before any user story in this spec

- [ ] T001 Create scanner package and Typer CLI skeleton

**Checkpoint**: Foundation ready - user story work can begin

---

## Phase 2: User Story 1 - Agent Cards become declared profiles (Priority: P1) 🎯 MVP

**Goal**: `sprawl scan --path synthetic-company/` finds Agent Card files, creates or updates Agent records and stores a DeclaredProfile (source `agent_card`) with tools, delegates and scope.

**Independent Test**: Scan the synthetic company and confirm three agents with declared profiles; Sales Q&A shows scope `read-only`.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T002 [P] [US1] Fixture cards (valid, invalid, v0.3) and parser unit tests
- [ ] T003 [P] [US1] Integration test scanning the synthetic company

### Implementation for User Story 1

- [ ] T004 [US1] Implement `cards.py` including the scope extension
- [ ] T005 [US1] Implement `normalize.py` writing Agent and DeclaredProfile
- [ ] T006 [US1] Implement OWNERS.yaml reading and gateway_identity mapping

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - Code and MCP configs are recognised too (Priority: P2)

**Goal**: The scanner also reads MCP client configs and fingerprints Python code that builds LangChain or LangGraph agents, recording declared tools from code (source `code`) even when there is no card.

**Independent Test**: Add a folder with a LangGraph agent and no card; scan and confirm an Agent with a `code` profile and framework `langgraph`.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T007 [P] [US2] Fixture LangGraph and LangChain files without cards

### Implementation for User Story 2

- [ ] T008 [P] [US2] Implement `mcp_config.py`
- [ ] T009 [P] [US2] Implement `code.py` AST fingerprinting

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: User Story 3 - Changes create new versions (Priority: P3)

**Goal**: When a card changes (for example a new tool is declared), the scanner stores a new profile version so later detectors compare calls against the claim that was valid at the time.

**Independent Test**: Edit a card, rescan, and confirm version 2 is current with the old version closed.

### Tests for User Story 3

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T010 [P] [US3] Edit-card rescan creates version 2

### Implementation for User Story 3

- [ ] T011 [US3] Wire content-hash comparison into normalisation

**Checkpoint**: User Story 3 works and is independently testable

---

## Phase 5: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T012 [P] Add `make scan` target
- [ ] T013 Update module README and tick completed tasks in this file
- [ ] T014 Run `make lint test` and confirm CI is green before opening the PR

---

## Dependencies & Execution Order

- **Spec dependencies**: 002, 004 must be merged to `main` first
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
