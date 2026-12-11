---
description: "Task list for Planted problems and answer key"
---

# Tasks: Planted problems and answer key

**Input**: Design documents from `/specs/012-planted-problems/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Foundational (Blocking Prerequisites)

**Purpose**: Must be complete before any user story in this spec

- [ ] T001 Implement `packs.py` and the `PROBLEM_PACK` switch in agent kit, scanner inputs and HR loader

**Checkpoint**: Foundation ready - user story work can begin

---

## Phase 2: User Story 1 - Problems are applied as a switchable pack (Priority: P1) 🎯 MVP

**Goal**: All ten planted problems live in problem pack `v1`, applied on top of the clean baseline with `PROBLEM_PACK=v1`. Turning the pack off restores the clean company.

**Independent Test**: Run with `PROBLEM_PACK=none` and `PROBLEM_PACK=v1`; scan results differ only in the planted ways.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T002 [P] [US1] Test that `PROBLEM_PACK=none` reproduces the clean baseline

### Implementation for User Story 1

- [ ] T003 [P] [US1] Plant P01 and P10 (card removal, departed owner)
- [ ] T004 [P] [US1] Plant P02 cron container `cron/shadow_crm_sync.py`
- [ ] T005 [P] [US1] Plant P03 and P04 behaviour flags and Orchestrator routing
- [ ] T006 [P] [US1] Plant P05 and P06 behaviour flags
- [ ] T007 [P] [US1] Plant P07 Payroll helper cross-team reads
- [ ] T008 [P] [US1] Plant P08 and P09 card and behaviour changes
- [ ] T009 [US1] Implement `make verify-pack`

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - An answer key lists every problem and trap (Priority: P1)

**Goal**: `ground_truth.yaml` lists the ten problems with type, key agents, expected detector and difficulty, and the three traps that must not be flagged, following `contracts/ground-truth.md`.

**Independent Test**: Validate the file against its JSON Schema in CI.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T010 [P] [US2] Validate `ground_truth.yaml` against its schema in CI

### Implementation for User Story 2

- [ ] T011 [US2] Write `ground_truth.schema.json` and `ground_truth.yaml`

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: User Story 3 - Scenarios produce evidence for every problem (Priority: P2)

**Goal**: Problem scenarios exercise each planted behaviour so the evidence exists in traffic, plus the legitimate Support Q&A change used by trap T02.

**Independent Test**: Run `make scenarios SET=problems` and confirm the expected calls exist for P02-P09.

### Tests for User Story 3

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T012 [P] [US3] Problem scenarios produce expected calls

### Implementation for User Story 3

- [ ] T013 [US3] Write problem scenarios and trap T02 scenario

**Checkpoint**: User Story 3 works and is independently testable

---

## Phase 5: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T014 [P] Document packs and the answer key in `synthetic-company/README.md`
- [ ] T015 Update module README and tick completed tasks in this file
- [ ] T016 Run `make lint test` and confirm CI is green before opening the PR

---

## Dependencies & Execution Order

- **Spec dependencies**: 011 must be merged to `main` first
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
