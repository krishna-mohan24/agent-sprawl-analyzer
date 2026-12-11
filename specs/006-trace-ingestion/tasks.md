---
description: "Task list for Trace ingestion"
---

# Tasks: Trace ingestion

**Input**: Design documents from `/specs/006-trace-ingestion/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Foundational (Blocking Prerequisites)

**Purpose**: Must be complete before any user story in this spec

- [ ] T001 Create FastAPI app skeleton with `/health` and Compose service `ingest`

**Checkpoint**: Foundation ready - user story work can begin

---

## Phase 2: User Story 1 - Every observed call becomes a row (Priority: P1) 🎯 MVP

**Goal**: The collector also exports spans to an ingestion service, which normalises each span into one ObservedCall linked to its agent, tool and parent call.

**Independent Test**: Run the demo scenario and query ObservedCall: one row per hop with correct caller, target, parent and origin.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T002 [P] [US1] Unit tests for `normalize.py` using recorded OTLP JSON fixtures
- [ ] T003 [P] [US1] Integration test: demo scenario yields linked ObservedCall rows

### Implementation for User Story 1

- [ ] T004 [US1] Implement `/v1/traces` parsing and `normalize.py`
- [ ] T005 [US1] Implement idempotent upsert on span_id
- [ ] T006 [US1] Add otlphttp exporter to the collector config

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - Who-calls-whom edges are maintained (Priority: P1)

**Goal**: Each ingested call updates an Edge: `delegates` for A2A calls, `uses` for MCP calls, with counts and first/last seen times.

**Independent Test**: Run the demo scenario twice and confirm three edges each with call_count 2.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T007 [P] [US2] Edge counts after two scenario runs

### Implementation for User Story 2

- [ ] T008 [US2] Implement `edges.py` upsert

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: User Story 3 - Unknown callers are kept, never dropped (Priority: P2)

**Goal**: Calls whose identity matches no Agent are stored with the raw identity and workload, so discovery can find shadow agents.

**Independent Test**: Send a call with no key and confirm an ObservedCall row with `caller_identity='unknown'`.

### Tests for User Story 3

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T009 [P] [US3] Unknown caller stored with workload

### Implementation for User Story 3

- [ ] T010 [US3] Implement `relink.py` background task
- [ ] T011 [US3] Implement rejected-span logging and `/metrics`

**Checkpoint**: User Story 3 works and is independently testable

---

## Phase 5: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T012 Update module README and tick completed tasks in this file
- [ ] T013 Run `make lint test` and confirm CI is green before opening the PR

---

## Dependencies & Execution Order

- **Spec dependencies**: 002, 005 must be merged to `main` first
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
