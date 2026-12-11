---
description: "Task list for UI: findings workflow, alerts and eval results"
---

# Tasks: UI: findings workflow, alerts and eval results

**Input**: Design documents from `/specs/022-ui-findings-and-alerts/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Foundational (Blocking Prerequisites)

**Purpose**: Must be complete before any user story in this spec

- [ ] T001 Add alerts table and migration

**Checkpoint**: Foundation ready - user story work can begin

---

## Phase 2: User Story 1 - Work through findings (Priority: P1) 🎯 MVP

**Goal**: The Findings page shows counts by severity and type, lets a person acknowledge or resolve a finding, and approve or reject its policy suggestion.

**Independent Test**: Acknowledge a finding and approve the P03 policy from the UI; the scenario rerun is denied.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T002 [P] [US1] API tests for PATCH status
- [ ] T003 [P] [US1] Component test for status and policy actions

### Implementation for User Story 1

- [ ] T004 [US1] Implement endpoint and FindingsPage actions

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - Alerts for new serious findings (Priority: P2)

**Goal**: New high or critical findings appear in an alert feed in the UI and are optionally sent to a webhook (Slack-compatible JSON).

**Independent Test**: Configure a test webhook receiver; trigger a new high finding; one POST arrives.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T005 [P] [US2] No duplicate alerts across reruns

### Implementation for User Story 2

- [ ] T006 [US2] Implement `alerts.py` and webhook sender
- [ ] T007 [US2] Implement AlertBell

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: User Story 3 - See how well detectors perform (Priority: P3)

**Goal**: An Evals page shows the latest report: precision and recall per detector, by difficulty, traps, and LLM cost.

**Independent Test**: Run `make eval` and open the Evals page.

### Tests for User Story 3

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T008 [P] [US3] Component test for EvalsPage

### Implementation for User Story 3

- [ ] T009 [US3] Implement `/evals/latest` and EvalsPage

**Checkpoint**: User Story 3 works and is independently testable

---

## Phase 5: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T010 Update module README and tick completed tasks in this file
- [ ] T011 Run `make lint test` and confirm CI is green before opening the PR

---

## Dependencies & Execution Order

- **Spec dependencies**: 020, 021 must be merged to `main` first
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
