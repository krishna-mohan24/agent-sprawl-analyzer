---
description: "Task list for Reuse: duplicate and rebuilt capability detection"
---

# Tasks: Reuse: duplicate and rebuilt capability detection

**Input**: Design documents from `/specs/019-reuse-detector/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Foundational (Blocking Prerequisites)

**Purpose**: Must be complete before any user story in this spec

- [ ] T001 Add sentence-transformers; implement `embeddings.py` with a committed cache for the synthetic company

**Checkpoint**: Foundation ready - user story work can begin

---

## Phase 2: User Story 1 - Duplicates among existing agents (Priority: P1) 🎯 MVP

**Goal**: Candidate pairs are found from two signals, similarity of declared descriptions and skills (local embeddings) and overlap of observed tool usage, and a Claude check confirms each candidate. It flags Billing assistant and Refund agent (P08) but not Ticket triage and Escalation router (trap T01).

**Independent Test**: Run analyze on pack v1 in fake mode: one duplicate finding for P08, none for T01.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T002 [P] [US1] Fake-mode tests: P08 found, T01 not flagged

### Implementation for User Story 1

- [ ] T003 [US1] Implement `candidates.py`
- [ ] T004 [US1] Implement `confirm.py` with structured output and cassettes
- [ ] T005 [US1] Register detector

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - Rebuilt capabilities (Priority: P1)

**Goal**: When an agent's observed tool usage covers another agent's whole capability while never delegating to it, emit `rebuilt_capability` (P09: Quote builder re-implements Customer lookup).

**Independent Test**: Run analyze on pack v1: a rebuilt-capability finding for Quote builder and Customer lookup.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T006 [P] [US2] Fixture test for P09

### Implementation for User Story 2

- [ ] T007 [US2] Implement `rebuilt.py`

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: User Story 3 - Check before you build (Priority: P2)

**Goal**: `sprawl reuse check --card path/to/new-card.json` (and a GitHub Action) compares a proposed agent with existing ones and lists the top overlaps with owners.

**Independent Test**: Run the check with a card that describes refunds; Refund agent and Billing assistant are listed.

### Tests for User Story 3

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T008 [P] [US3] CLI returns overlaps for a refund card

### Implementation for User Story 3

- [ ] T009 [US3] Implement `check_cli.py`
- [ ] T010 [US3] Add `reuse-check.yml` GitHub Action

**Checkpoint**: User Story 3 works and is independently testable

---

## Phase 5: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T011 Add embeddings-only vs +Claude columns to the eval report and update baseline
- [ ] T012 Update module README and tick completed tasks in this file
- [ ] T013 Run `make lint test` and confirm CI is green before opening the PR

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
