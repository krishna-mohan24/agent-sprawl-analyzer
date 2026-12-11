---
description: "Task list for Policy feedback to the gateway"
---

# Tasks: Policy feedback to the gateway

**Input**: Design documents from `/specs/020-policy-feedback/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Foundational (Blocking Prerequisites)

**Purpose**: Must be complete before any user story in this spec

- [ ] T001 Add PolicySuggestion model and migration
- [ ] T002 Add OPA CLI to the analyzer image; enable `--watch` in Compose

**Checkpoint**: Foundation ready - user story work can begin

---

## Phase 2: User Story 1 - Findings produce suggested rules (Priority: P1) 🎯 MVP

**Goal**: For hidden reach, scope violation and shadow agent findings, a template generates a Rego rule plus an OPA unit test and stores them as a PolicySuggestion linked to the finding. Example: deny `billing.delete_account` when the origin agent is Sales Q&A.

**Independent Test**: Run analyze on pack v1 and list suggestions: one per eligible finding, each passing `opa test`.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T003 [P] [US1] Rendered Rego for P03, P05 and P01 passes `opa test`

### Implementation for User Story 1

- [ ] T004 [US1] Write Rego templates and tests
- [ ] T005 [US1] Implement `generate.py` hooked into the runner after detectors

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - Approve and enforce (Priority: P1)

**Goal**: A person approves a suggestion via CLI (UI in spec 022). The rule is written to the policy folder, OPA reloads, and the next violating call is denied and traced as `denied`.

**Independent Test**: Approve the P03 suggestion, rerun its scenario, and see a 403 and a `denied` call.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T006 [P] [US2] Integration: approve P03 rule then scenario returns 403

### Implementation for User Story 2

- [ ] T007 [US2] Implement `cli.py` approve/reject and atomic write
- [ ] T008 [US2] Add policies router and regenerate OpenAPI

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T009 [P] Document the approval flow in `collectors/README.md`
- [ ] T010 Update module README and tick completed tasks in this file
- [ ] T011 Run `make lint test` and confirm CI is green before opening the PR

---

## Dependencies & Execution Order

- **Spec dependencies**: 016, 017 must be merged to `main` first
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
