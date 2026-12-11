---
description: "Task list for Drift detection: LLM judge"
---

# Tasks: Drift detection: LLM judge

**Input**: Design documents from `/specs/018-drift-llm-judge/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Foundational (Blocking Prerequisites)

**Purpose**: Must be complete before any user story in this spec

- [ ] T001 Write prompt v1 and the verdict JSON Schema
- [ ] T002 Implement `cassette.py` record/replay keyed by input hash

**Checkpoint**: Foundation ready - user story work can begin

---

## Phase 2: User Story 1 - Judge catches subtle drift (Priority: P1) 🎯 MVP

**Goal**: For each agent, the judge receives its declared profile (description, skills, scope) and a sample of observed calls with arguments, and returns a structured verdict: drift or not, type, evidence call ids, confidence and a short rationale. It catches P07: Payroll helper reading employees outside its own team with an allowed tool.

**Independent Test**: Run the judge in fake mode with recorded responses on pack v1: P07 found; no finding for clean agents.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T003 [P] [US1] Fake-mode tests: P07 found, clean agents not flagged

### Implementation for User Story 1

- [ ] T004 [US1] Implement `sampling.py`
- [ ] T005 [US1] Implement `judge.py` with structured output, retry and confidence threshold
- [ ] T006 [US1] Record cassettes with one live run

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - Cost and latency are controlled (Priority: P1)

**Goal**: The judge only reviews agents with new calls since the last review, samples calls (stratified by tool), caches by input hash, and records tokens, cost and latency.

**Independent Test**: Run twice with no new traffic: the second run makes zero model calls.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T007 [P] [US2] Second run with no new calls makes zero model calls

### Implementation for User Story 2

- [ ] T008 [US2] Implement new-calls check, cache and usage recording

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: User Story 3 - Judge is measured against rules (Priority: P2)

**Goal**: Evals compare rules-only versus rules plus judge on recall, precision, cost and latency, on pack v1 and a recorded live snapshot.

**Independent Test**: `make eval` shows both columns.

### Tests for User Story 3

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T009 [P] [US3] Report contains both columns

### Implementation for User Story 3

- [ ] T010 [US3] Build `drift_v1.jsonl` and `make eval-judge`
- [ ] T011 [US3] Add rules-only vs rules+judge comparison to the eval report

**Checkpoint**: User Story 3 works and is independently testable

---

## Phase 5: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T012 Update baseline thresholds
- [ ] T013 Update module README and tick completed tasks in this file
- [ ] T014 Run `make lint test` and confirm CI is green before opening the PR

---

## Dependencies & Execution Order

- **Spec dependencies**: 017 must be merged to `main` first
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
