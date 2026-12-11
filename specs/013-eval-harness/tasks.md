---
description: "Task list for Eval harness"
---

# Tasks: Eval harness

**Input**: Design documents from `/specs/013-eval-harness/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Foundational (Blocking Prerequisites)

**Purpose**: Must be complete before any user story in this spec

- [ ] T001 Add `llm_usage` table, migration and `record_llm_usage` in `sprawl_core`
- [ ] T002 Implement `ground_truth.py` loader with schema validation

**Checkpoint**: Foundation ready - user story work can begin

---

## Phase 2: User Story 1 - Score findings against the answer key (Priority: P1) 🎯 MVP

**Goal**: `make eval` runs the full pipeline (pack v1, scenarios, scan, analyze), matches findings to problems and reports precision and recall per detector and by difficulty.

**Independent Test**: With only discovery implemented, `make eval` reports P01 and P02 found and other detectors as not implemented.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T003 [P] [US1] Unit tests for matching and metrics with synthetic findings

### Implementation for User Story 1

- [ ] T004 [US1] Implement `scoring.py`
- [ ] T005 [US1] Implement `pipeline.py` and CLI; add `make eval`

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - Traps and the clean baseline catch false positives (Priority: P1)

**Goal**: Trap matches and any low-or-higher finding on clean agents count as false positives; a separate clean-baseline run reports its finding count.

**Independent Test**: Force a duplicate finding for Ticket triage and Escalation router; eval reports trap T01 violated.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T006 [P] [US2] Trap violation and clean-baseline counting

### Implementation for User Story 2

- [ ] T007 [US2] Implement trap matching and the `--pack none` run

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: User Story 3 - Reports are saved and guarded in CI (Priority: P2)

**Goal**: Each run writes JSON and Markdown reports with git sha, model names, token usage, cost and latency per detector. CI runs eval in fake mode and fails if any detector's recall or precision drops below its recorded baseline.

**Independent Test**: Lower a detector's output in a branch and confirm the CI eval job fails.

### Tests for User Story 3

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T008 [P] [US3] Report rendering snapshot test

### Implementation for User Story 3

- [ ] T009 [US3] Implement `report.py` (JSON + Markdown)
- [ ] T010 [US3] Add CI eval job and `evals/baseline.json`

**Checkpoint**: User Story 3 works and is independently testable

---

## Phase 5: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T011 Update module README and tick completed tasks in this file
- [ ] T012 Run `make lint test` and confirm CI is green before opening the PR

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
