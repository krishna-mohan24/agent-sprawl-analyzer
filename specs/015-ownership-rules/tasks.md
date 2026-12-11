---
description: "Task list for Ownership rules"
---

# Tasks: Ownership rules

**Input**: Design documents from `/specs/015-ownership-rules/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: User Story 1 - Orphaned and ownerless agents are flagged (Priority: P1) 🎯 MVP

**Goal**: An agent whose primary owner has departed becomes `orphaned_agent` (high). An agent with no primary owner becomes `ownerless_agent` (high). Each names the team as the accountable fallback.

**Independent Test**: With pack v1, run analyze: Escalation router is orphaned (P10); shadow agents are ownerless.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T001 [P] [US1] Fixture tests for orphaned and ownerless

### Implementation for User Story 1

- [ ] T002 [US1] Implement rules and accountable fallback in `ownership.py`
- [ ] T003 [US1] Register detector

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 2: User Story 2 - Weak ownership is surfaced (Priority: P2)

**Goal**: Agents with no backup owner get `no_backup_owner` (low). Owner overload (one person owning more than N agents) is available but off by default.

**Independent Test**: Remove a backup owner and confirm a low finding; enable overload with N=2 and confirm it fires.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T004 [P] [US2] Fixture tests for no-backup, on-leave and overload

### Implementation for User Story 2

- [ ] T005 [US2] Implement remaining rules and config

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 3: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T006 Run `make eval` and update `evals/baseline.json` for ownership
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
