---
description: "Task list for Core data model"
---

# Tasks: Core data model

**Input**: Design documents from `/specs/002-core-data-model/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Foundational (Blocking Prerequisites)

**Purpose**: Must be complete before any user story in this spec

- [ ] T001 Add SQLAlchemy, Alembic, psycopg and Pydantic to `core/pyproject.toml`
- [ ] T002 Create `core/src/sprawl_core/db.py` with engine and `get_session()` from `DATABASE_URL`
- [ ] T003 Create pytest fixture in `core/tests/conftest.py` providing a migrated test database

**Checkpoint**: Foundation ready - user story work can begin

---

## Phase 2: User Story 1 - Store and query every entity (Priority: P1) 🎯 MVP

**Goal**: Any module can create, read and list the eight entities from the data model diagram using one shared Python package (`sprawl_core`).

**Independent Test**: Run the repository tests: each entity is created, read back and listed against a real Postgres database.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T004 [P] [US1] Write round-trip tests for each entity in `core/tests/test_models.py`

### Implementation for User Story 1

- [ ] T005 [US1] Implement enums in `core/src/sprawl_core/enums.py`
- [ ] T006 [US1] Implement models in `core/src/sprawl_core/models.py` per data-model.md
- [ ] T007 [US1] Generate and hand-review migration `0001_initial.py`
- [ ] T008 [P] [US1] Implement repositories for owners, agents and tools
- [ ] T009 [P] [US1] Implement repositories for observed calls, edges and findings (fingerprint upsert)

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - Keep claims and traffic separate by design (Priority: P1)

**Goal**: Declared profiles and observed calls live in separate tables; an observed call from an unknown caller is still stored, and a declared profile change creates a new version instead of overwriting.

**Independent Test**: Store a call whose caller has no Agent record and confirm it persists with `caller_agent_id` empty; store two versions of a profile and confirm both remain.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T010 [P] [US2] Test unknown-caller ObservedCall persists with null `caller_agent_id`
- [ ] T011 [P] [US2] Test DeclaredProfile versioning closes the old version
- [ ] T012 [P] [US2] Test that no other package defines tables

### Implementation for User Story 2

- [ ] T013 [US2] Implement versioned upsert in `repositories/declared.py`
- [ ] T014 [US2] Implement argument truncation at 8 KB in `repositories/observed.py`

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: User Story 3 - Publish the model as a contract (Priority: P2)

**Goal**: The model is exported as Pydantic schemas and JSON Schema files so the API, UI and benchmark users share one definition.

**Independent Test**: Run `uv run python -m sprawl_core.export_schemas` and validate a sample Finding JSON against the generated schema.

### Tests for User Story 3

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T015 [P] [US3] Test schema validation rejects an unknown finding type

### Implementation for User Story 3

- [ ] T016 [US3] Implement Pydantic schemas in `schemas.py`
- [ ] T017 [US3] Implement `export_schemas.py` writing JSON Schema to `core/schemas/`

**Checkpoint**: User Story 3 works and is independently testable

---

## Phase 5: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T018 [P] Document the model in `core/README.md` with the diagram from the deck
- [ ] T019 Update module README and tick completed tasks in this file
- [ ] T020 Run `make lint test` and confirm CI is green before opening the PR

---

## Dependencies & Execution Order

- **Spec dependencies**: 001 must be merged to `main` first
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
