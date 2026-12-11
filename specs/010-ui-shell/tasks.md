---
description: "Task list for UI shell: agents and findings"
---

# Tasks: UI shell: agents and findings

**Input**: Design documents from `/specs/010-ui-shell/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Foundational (Blocking Prerequisites)

**Purpose**: Must be complete before any user story in this spec

- [ ] T001 Add router, TanStack Query and openapi-typescript; add `pnpm gen:api`
- [ ] T002 Add Compose service `web`

**Checkpoint**: Foundation ready - user story work can begin

---

## Phase 2: User Story 1 - See every agent at a glance (Priority: P1) 🎯 MVP

**Goal**: An Agents page lists every agent with team, owner, status (registered, shadow, dormant) and declared versus observed tool counts. Shadow agents stand out.

**Independent Test**: Run the demo and the analyzer, open the UI and see three agents; add a shadow caller and see it appear marked as shadow.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T003 [P] [US1] Component tests for AgentsPage (data, empty, error)

### Implementation for User Story 1

- [ ] T004 [US1] Implement Layout and AgentsPage with status badges

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - See and inspect findings (Priority: P1)

**Goal**: A Findings page lists findings by severity with filters; selecting one shows its evidence and a link to the trace in Jaeger.

**Independent Test**: Open a shadow finding and follow its Jaeger link.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T005 [P] [US2] Component tests for FindingsPage filters and evidence panel

### Implementation for User Story 2

- [ ] T006 [US2] Implement FindingsPage and EvidencePanel with Jaeger links

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T007 Write the thin-slice walkthrough in README and record the checkpoint
- [ ] T008 Update module README and tick completed tasks in this file
- [ ] T009 Run `make lint test` and confirm CI is green before opening the PR

---

## Dependencies & Execution Order

- **Spec dependencies**: 009 must be merged to `main` first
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
