---
description: "Task list for Delegation graph and hidden reach"
---

# Tasks: Delegation graph and hidden reach

**Input**: Design documents from `/specs/016-delegation-graph/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: User Story 1 - Compute effective access (Priority: P1) 🎯 MVP

**Goal**: For every agent, the graph analyzer follows observed `delegates` edges (recursive SQL, cycle-safe) to list every tool reachable directly or through other agents, with the path.

**Independent Test**: Query Sales Q&A's effective access after problem scenarios: Billing `delete_account` via Orchestrator and Billing assistant.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T001 [P] [US1] Fixture graph tests: chain, cycle, depth limit, denied calls

### Implementation for User Story 1

- [ ] T002 [US1] Write `access.sql` and `access.py`

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 2: User Story 2 - Flag hidden reach (Priority: P1)

**Goal**: If an agent can reach a risky action through at least one hop and its own claim does not allow it (declared read-only, or the action is not in its declared tools), emit `hidden_reach` with the full path and the owners along it.

**Independent Test**: Run analyze on pack v1: hidden reach findings for Sales Q&A and Onboarding agent, none for clean agents.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T003 [P] [US2] Fixture tests for P03, P04 and the Orchestrator non-finding

### Implementation for User Story 2

- [ ] T004 [US2] Implement `hidden_reach.py` and register detector

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 3: User Story 3 - Expose access through the API (Priority: P2)

**Goal**: `GET /agents/{id}/access` and path data on `/graph` let the UI highlight risky paths.

**Independent Test**: Call the endpoint for Sales Q&A and receive the path.

### Tests for User Story 3

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T005 [P] [US3] API test for `/agents/{id}/access`

### Implementation for User Story 3

- [ ] T006 [US3] Add endpoint and path data on `/graph`; regenerate OpenAPI

**Checkpoint**: User Story 3 works and is independently testable

---

## Phase 4: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T007 Run `make eval` and update baseline thresholds
- [ ] T008 Update module README and tick completed tasks in this file
- [ ] T009 Run `make lint test` and confirm CI is green before opening the PR

---

## Dependencies & Execution Order

- **Spec dependencies**: 013 must be merged to `main` first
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
