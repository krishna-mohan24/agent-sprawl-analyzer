---
description: "Task list for UI: delegation graph view"
---

# Tasks: UI: delegation graph view

**Input**: Design documents from `/specs/021-ui-delegation-graph/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Foundational (Blocking Prerequisites)

**Purpose**: Must be complete before any user story in this spec

- [ ] T001 Add cytoscape and fcose; regenerate API client

**Checkpoint**: Foundation ready - user story work can begin

---

## Phase 2: User Story 1 - See the whole company as a graph (Priority: P1) 🎯 MVP

**Goal**: A Graph page draws agents and tools as nodes and observed calls as edges (Cytoscape.js). Risky tools are marked, shadow agents have a dashed outline, and teams can be filtered.

**Independent Test**: Open the Graph page on pack v1: 18 agents plus tools, with the cron workload visible.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T002 [P] [US1] Component test: nodes render with correct classes

### Implementation for User Story 1

- [ ] T003 [US1] Implement CompanyGraph and GraphPage with team filter

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - Follow the risky chain (Priority: P1)

**Goal**: Selecting a hidden-reach finding or an agent highlights its paths to risky tools, dimming everything else.

**Independent Test**: Select Sales Q&A: the path to delete_account is highlighted.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T004 [P] [US2] Component test: selecting Sales Q&A highlights the path

### Implementation for User Story 2

- [ ] T005 [US2] Implement path highlighting and link from findings

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: User Story 3 - Claims versus behaviour side by side (Priority: P2)

**Goal**: An agent panel shows declared tools and scope on the left and observed tools and calls on the right, with mismatches marked.

**Independent Test**: Open Expense auditor: send_external_email shows as observed but not declared.

### Tests for User Story 3

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T006 [P] [US3] Component test: mismatch markers in AgentPanel

### Implementation for User Story 3

- [ ] T007 [US3] Implement AgentPanel

**Checkpoint**: User Story 3 works and is independently testable

---

## Phase 5: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T008 Update module README and tick completed tasks in this file
- [ ] T009 Run `make lint test` and confirm CI is green before opening the PR

---

## Dependencies & Execution Order

- **Spec dependencies**: 016 must be merged to `main` first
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
