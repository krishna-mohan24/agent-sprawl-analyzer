---
description: "Task list for Drift detection: rules"
---

# Tasks: Drift detection: rules

**Input**: Design documents from `/specs/017-drift-rules/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Foundational (Blocking Prerequisites)

**Purpose**: Must be complete before any user story in this spec

- [ ] T001 Add `external` flag to the catalog, Tool model and migration

**Checkpoint**: Foundation ready - user story work can begin

---

## Phase 2: User Story 1 - Undeclared tools and scope violations (Priority: P1) 🎯 MVP

**Goal**: Compare each observed call with the declared profile version valid at the time of the call. Emit `undeclared_tool` when the tool is not declared, and `scope_violation` when a risky action is made by an agent declared read-only, or an external action (send_external_email, export_data) by an agent declared internal-only.

**Independent Test**: Run analyze on pack v1: scope violations for Expense auditor and Incident summarizer.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T002 [P] [US1] Fixture tests for P05, P06 and undeclared tool

### Implementation for User Story 1

- [ ] T003 [US1] Implement `drift/rules.py` and register detector

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - Legitimate changes are not drift (Priority: P1)

**Goal**: Calls are judged against the profile version valid when the call happened, so an agent that updates its card before using a new tool is not flagged (trap T02).

**Independent Test**: Run the T02 scenario: Support Q&A uses its newly declared tool and no finding appears.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T004 [P] [US2] Fixture test for trap T02 using two profile versions

### Implementation for User Story 2

- [ ] T005 [US2] Implement time-valid profile join

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T006 Run `make eval` and update baseline thresholds
- [ ] T007 Update module README and tick completed tasks in this file
- [ ] T008 Run `make lint test` and confirm CI is green before opening the PR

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
