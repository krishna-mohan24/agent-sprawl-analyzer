---
description: "Task list for Mock MCP tool servers"
---

# Tasks: Mock MCP tool servers

**Input**: Design documents from `/specs/003-mock-tool-servers/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Foundational (Blocking Prerequisites)

**Purpose**: Must be complete before any user story in this spec

- [ ] T001 Add mcp, Faker and PyYAML dependencies to `synthetic-company/pyproject.toml`
- [ ] T002 Implement `tools/base.py` (FastMCP factory, seeded data, `risky_action` decorator)

**Checkpoint**: Foundation ready - user story work can begin

---

## Phase 2: User Story 1 - Agents can call seven mock tool servers (Priority: P1) 🎯 MVP

**Goal**: Each server exposes its actions over MCP (streamable HTTP) and returns believable synthetic data from a fixed seed. Risky actions return success and log what they would have done, but change nothing real.

**Independent Test**: Start the servers with Docker Compose and call every action with an MCP client test; each returns a valid response.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T003 [P] [US1] Write MCP client contract tests for all 19 actions in `synthetic-company/tests/test_tools.py`

### Implementation for User Story 1

- [ ] T004 [P] [US1] Implement CRM and Billing servers
- [ ] T005 [P] [US1] Implement HR system and Ticketing servers
- [ ] T006 [P] [US1] Implement Data warehouse, Messaging and IAM servers
- [ ] T007 [US1] Add `__main__.py` and seven Compose services on ports 8101-8107

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - Tool catalog seeds the Tool table (Priority: P2)

**Goal**: One catalog file lists every server, action, description and risk level; a seed command loads it into the Tool table.

**Independent Test**: Run `make seed-tools` and query the Tool table: 19 rows with correct risk levels.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T008 [P] [US2] Test that `seed_catalog` is idempotent

### Implementation for User Story 2

- [ ] T009 [US2] Write `tools/catalog.yaml`
- [ ] T010 [US2] Implement `seed_catalog.py` and `make seed-tools`

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T011 [P] Document servers and actions in `synthetic-company/README.md`
- [ ] T012 Update module README and tick completed tasks in this file
- [ ] T013 Run `make lint test` and confirm CI is green before opening the PR

---

## Dependencies & Execution Order

- **Spec dependencies**: 001, 002 must be merged to `main` first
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
