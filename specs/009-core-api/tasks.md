---
description: "Task list for Read API for the UI"
---

# Tasks: Read API for the UI

**Input**: Design documents from `/specs/009-core-api/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Foundational (Blocking Prerequisites)

**Purpose**: Must be complete before any user story in this spec

- [ ] T001 Create FastAPI app, CORS config and Compose service `api`

**Checkpoint**: Foundation ready - user story work can begin

---

## Phase 2: User Story 1 - List agents with claims and behaviour side by side (Priority: P1) 🎯 MVP

**Goal**: `GET /agents` returns each agent with team, owners, status, declared tool count and observed tool count; `GET /agents/{id}` returns declared profile and observed tools in two separate blocks.

**Independent Test**: Call `/agents` after the demo scenario and confirm three agents with counts.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T002 [P] [US1] API tests for `/agents` and `/agents/{id}`

### Implementation for User Story 1

- [ ] T003 [US1] Implement agents router

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - List and inspect findings (Priority: P1)

**Goal**: `GET /findings` supports filters (type, severity, status, agent) and pagination; `GET /findings/{id}` returns full evidence including linked calls and a Jaeger trace link.

**Independent Test**: Create a shadow finding and fetch it with a severity filter.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T004 [P] [US2] API tests for findings filters, pagination and 404

### Implementation for User Story 2

- [ ] T005 [US2] Implement findings router with Jaeger links

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: User Story 3 - Fetch the graph (Priority: P2)

**Goal**: `GET /graph` returns nodes (agents, tools) and edges with counts and risk levels, ready for Cytoscape.js.

**Independent Test**: Fetch `/graph` after the demo scenario: 4 nodes plus tool nodes and 3 edges.

### Tests for User Story 3

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T006 [P] [US3] API test for `/graph`

### Implementation for User Story 3

- [ ] T007 [US3] Implement graph router

**Checkpoint**: User Story 3 works and is independently testable

---

## Phase 5: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T008 Add `make openapi` and the CI drift check
- [ ] T009 Update module README and tick completed tasks in this file
- [ ] T010 Run `make lint test` and confirm CI is green before opening the PR

---

## Dependencies & Execution Order

- **Spec dependencies**: 008 must be merged to `main` first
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
