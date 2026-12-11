---
description: "Task list for Discovery analyzer and detector framework"
---

# Tasks: Discovery analyzer and detector framework

**Input**: Design documents from `/specs/008-discovery-analyzer/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Foundational (Blocking Prerequisites)

**Purpose**: Must be complete before any user story in this spec

- [ ] T001 Implement `base.py` and `registry.py`
- [ ] T002 Implement `runner.py` with fingerprint dedupe and auto-resolve
- [ ] T003 Add Compose service `analyzer` running the loop every 60 s

**Checkpoint**: Foundation ready - user story work can begin

---

## Phase 2: User Story 1 - Shadow agents are found (Priority: P1) 🎯 MVP

**Goal**: Any caller seen in traffic that has no declared profile becomes a `shadow_agent` finding with the calls as evidence.

**Independent Test**: Send traffic from an unregistered identity and run `make analyze`; one high-severity shadow finding appears.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T004 [P] [US1] Fixture-based test: unregistered identity yields one shadow finding; rerun does not duplicate

### Implementation for User Story 1

- [ ] T005 [US1] Implement shadow rule in `discovery.py`

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - Shared credentials are found (Priority: P2)

**Goal**: An identity used from more than one workload fingerprint becomes a `shared_credential` finding (this is how the planted cron script with a borrowed key is caught).

**Independent Test**: Send calls with one agent's key from two workloads; a `shared_credential` finding names both workloads.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T006 [P] [US2] Fixture-based test: one identity from two workloads

### Implementation for User Story 2

- [ ] T007 [US2] Implement shared-credential rule

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: User Story 3 - Dormant agents are reported (Priority: P3)

**Goal**: Declared agents with no traffic in the analysis window are reported as `dormant_agent` with info severity.

**Independent Test**: Declare an agent that never runs; discovery reports it as dormant.

### Tests for User Story 3

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T008 [P] [US3] Fixture-based test: dormant agent

### Implementation for User Story 3

- [ ] T009 [US3] Implement dormant rule with configurable window

**Checkpoint**: User Story 3 works and is independently testable

---

## Phase 5: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T010 [P] Add `make analyze` target
- [ ] T011 Update module README and tick completed tasks in this file
- [ ] T012 Run `make lint test` and confirm CI is green before opening the PR

---

## Dependencies & Execution Order

- **Spec dependencies**: 006, 007 must be merged to `main` first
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
