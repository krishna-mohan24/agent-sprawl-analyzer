---
description: "Task list for Demo, write-up and open benchmark"
---

# Tasks: Demo, write-up and open benchmark

**Input**: Design documents from `/specs/023-demo-and-benchmark-release/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: User Story 1 - One command runs the demo story (Priority: P1) 🎯 MVP

**Goal**: `make demo` starts the stack, seeds data, runs the clean baseline then pack v1, analyzes, and opens the UI on the hidden-reach finding: 'This agent claims read-only access, and here is the path where it can delete customer records.'

**Independent Test**: From a clean clone, `make demo` reaches the highlighted path in the UI with no manual steps.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T001 [P] [US1] Smoke test of `make demo` in CI (headless, without opening a browser)

### Implementation for User Story 1

- [ ] T002 [US1] Implement `make demo` with health-check waits
- [ ] T003 [US1] Write `docs/demo-script.md`

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 2: User Story 2 - Write-up with real numbers (Priority: P2)

**Goal**: `docs/writeup.md` follows the outline 'Registries record claims; here is how to verify them', with tables generated from the latest eval report.

**Independent Test**: Run `make writeup-tables` and confirm the tables match `evals/reports/latest`.

### Implementation for User Story 2

- [ ] T004 [US2] Write `docs/writeup.md` outline
- [ ] T005 [US2] Implement `make writeup-tables`

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 3: User Story 3 - Publish the benchmark (Priority: P3)

**Goal**: The synthetic company, answer key and scoring CLI are documented so others can plug in their own detector: export findings as JSON, run the scorer.

**Independent Test**: Score a hand-written findings JSON file with `sprawl-bench score findings.json` and get a report.

### Tests for User Story 3

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T006 [P] [US3] Score a sample external findings file

### Implementation for User Story 3

- [ ] T007 [US3] Implement `external.py` scoring CLI
- [ ] T008 [US3] Write `BENCHMARK.md`

**Checkpoint**: User Story 3 works and is independently testable

---

## Phase 4: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T009 Update root README links and record final eval numbers
- [ ] T010 Update module README and tick completed tasks in this file
- [ ] T011 Run `make lint test` and confirm CI is green before opening the PR

---

## Dependencies & Execution Order

- **Spec dependencies**: 022 must be merged to `main` first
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
