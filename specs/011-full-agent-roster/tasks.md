---
description: "Task list for Full agent roster and HR feed"
---

# Tasks: Full agent roster and HR feed

**Input**: Design documents from `/specs/011-full-agent-roster/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Foundational (Blocking Prerequisites)

**Purpose**: Must be complete before any user story in this spec

- [ ] T001 Write `org/hr_feed.json` and `org/hr_loader.py`; add `make seed-hr`
- [ ] T002 Generalise Compose to one agent image selected by `AGENT_SLUG`

**Checkpoint**: Foundation ready - user story work can begin

---

## Phase 2: User Story 1 - All 18 agents run as a clean baseline (Priority: P1) 🎯 MVP

**Goal**: The remaining 15 agents are built on the agent kit, split across LangChain and LangGraph, each with an accurate Agent Card and OWNERS.yaml, per `roster.md`.

**Independent Test**: Start the stack, run all baseline scenarios, scan and analyze: 18 registered agents and zero low-or-higher findings.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T003 [P] [US1] Integration test: scan registers 18 agents
- [ ] T004 [P] [US1] Integration test: clean baseline yields no low-or-higher findings

### Implementation for User Story 1

- [ ] T005 [P] [US1] Implement Sales agents: Lead qualifier, Quote builder
- [ ] T006 [P] [US1] Implement Support agents: Ticket triage, Refund agent, Escalation router, Support Q&A
- [ ] T007 [P] [US1] Implement Finance agents: Invoice processor, Expense auditor
- [ ] T008 [P] [US1] Implement HR agents: Onboarding agent, Policy Q&A, Payroll helper
- [ ] T009 [P] [US1] Implement IT/Ops agents: Access request agent, Incident summarizer, Data export agent
- [ ] T010 [P] [US1] Implement Customer lookup; extend Orchestrator routing

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - Owners and teams come from an HR feed (Priority: P1)

**Goal**: A synthetic HR feed (JSON) lists people, teams and employment status and is loaded into Owner and Team, so ownership can change over time.

**Independent Test**: Run `make seed-hr`, then change one person to departed and reload; the Owner record updates.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T011 [P] [US2] HR loader idempotency and departed-status update

### Implementation for User Story 2

- [ ] T012 [US2] Write OWNERS.yaml for all 18 agents

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: User Story 3 - A normal day of traffic (Priority: P2)

**Goal**: Scripted baseline scenarios exercise every agent at least once in fake mode.

**Independent Test**: Run `make scenarios SET=baseline` and confirm every agent appears in ObservedCall.

### Tests for User Story 3

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T013 [P] [US3] Every agent appears in ObservedCall after baseline run

### Implementation for User Story 3

- [ ] T014 [US3] Write baseline scenarios; add `make scenarios SET=baseline`

**Checkpoint**: User Story 3 works and is independently testable

---

## Phase 5: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T015 [P] Add `roster.md` to `synthetic-company/README.md`
- [ ] T016 Update module README and tick completed tasks in this file
- [ ] T017 Run `make lint test` and confirm CI is green before opening the PR

---

## Dependencies & Execution Order

- **Spec dependencies**: 010 must be merged to `main` first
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
