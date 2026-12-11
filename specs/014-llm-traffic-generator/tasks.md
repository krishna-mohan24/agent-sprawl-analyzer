---
description: "Task list for LLM-driven traffic generator"
---

# Tasks: LLM-driven traffic generator

**Input**: Design documents from `/specs/014-llm-traffic-generator/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Foundational (Blocking Prerequisites)

**Purpose**: Must be complete before any user story in this spec

- [ ] T001 Write request templates for all 18 agents

**Checkpoint**: Foundation ready - user story work can begin

---

## Phase 2: User Story 1 - Realistic random traffic in live mode (Priority: P1) 🎯 MVP

**Goal**: `make traffic N=200 LLM_MODE=live` sends varied, seeded requests from request templates to entry agents, with agents reasoning live on Claude. This adds realistic noise on top of scripted scenarios.

**Independent Test**: Run 20 live requests and confirm calls are spread across most agents with varied arguments.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T002 [P] [US1] Fake-mode generator spreads requests across agents

### Implementation for User Story 1

- [ ] T003 [US1] Implement `generator.py` and `make traffic`

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - Budget guardrails (Priority: P1)

**Goal**: Runs stop when a request count, token or dollar cap is reached, and report what was spent.

**Independent Test**: Set `TRAFFIC_MAX_USD=0.10` and confirm the run stops at the cap with a summary.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T004 [P] [US2] Caps stop the run

### Implementation for User Story 2

- [ ] T005 [US2] Implement caps and spend summary

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: User Story 3 - Record and replay (Priority: P2)

**Goal**: A live run can be exported as a snapshot (ObservedCall and edge rows plus scripted responses) and replayed into a fresh database for deterministic evals.

**Independent Test**: Export a live run, reset, import, and confirm identical row counts and an identical eval report.

### Tests for User Story 3

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T006 [P] [US3] Snapshot round-trip equality

### Implementation for User Story 3

- [ ] T007 [US3] Implement `snapshots.py`, make targets and `--snapshot` in eval CLI

**Checkpoint**: User Story 3 works and is independently testable

---

## Phase 5: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T008 Update module README and tick completed tasks in this file
- [ ] T009 Run `make lint test` and confirm CI is green before opening the PR

---

## Dependencies & Execution Order

- **Spec dependencies**: 012 must be merged to `main` first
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
