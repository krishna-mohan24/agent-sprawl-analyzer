---
description: "Task list for Agent gateway and tracing"
---

# Tasks: Agent gateway and tracing

**Input**: Design documents from `/specs/005-gateway-and-tracing/`

**Prerequisites**: plan.md (required), spec.md (required for user stories)

**Tests**: Required by the constitution (principle VII). Write tests first and confirm they fail.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)

---

## Phase 1: Foundational (Blocking Prerequisites)

**Purpose**: Must be complete before any user story in this spec

- [ ] T001 Complete Phase 0 research and write `research.md`
- [ ] T002 Add `gateway`, `opa`, `otel-collector` and `jaeger` services and the two networks to Compose

**Checkpoint**: Foundation ready - user story work can begin

---

## Phase 2: User Story 1 - All agent traffic passes through one gateway (Priority: P1) 🎯 MVP

**Goal**: Agents reach tool servers and other agents only through agentgateway. The gateway authenticates each caller from its bearer key and maps it to an identity. Direct access to servers is blocked by the Docker network layout.

**Independent Test**: Run the demo scenario and confirm it succeeds through the gateway; try a direct call from an agent container to the Billing server and confirm it fails.

### Tests for User Story 1

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T003 [P] [US1] Integration test: demo scenario succeeds through the gateway
- [ ] T004 [P] [US1] Integration test: direct call from an agent container to a tool server is refused

### Implementation for User Story 1

- [ ] T005 [US1] Write `collectors/gateway/config.yaml` with MCP and A2A routes
- [ ] T006 [US1] Implement `make gateway-config` rendering `identities.yaml` from `.env`
- [ ] T007 [US1] Repoint agent and tool base URLs to the gateway in `.env.example`

**Checkpoint**: User Story 1 works and is independently testable

---

## Phase 3: User Story 2 - Every call becomes a trace with the agreed attributes (Priority: P1)

**Goal**: Each MCP and A2A call produces a span with the attributes in `contracts/span-attributes.md`, exported through the OpenTelemetry Collector to Jaeger.

**Independent Test**: Run the demo scenario, open Jaeger and confirm the spans carry every required attribute.

### Tests for User Story 2

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T008 [P] [US2] Integration test: demo trace contains all required attributes and is one trace

### Implementation for User Story 2

- [ ] T009 [US2] Write `collectors/otel/collector.yaml` (OTLP in, Jaeger out)
- [ ] T010 [US2] Implement `agentkit/telemetry.py` with traceparent and baggage propagation
- [ ] T011 [US2] Map native gateway attributes to the contract (collector `attributes` processor if needed)

**Checkpoint**: User Story 2 works and is independently testable

---

## Phase 4: User Story 3 - A policy hook is in place (Priority: P2)

**Goal**: The gateway consults OPA for every call. The default policy allows everything; spec 020 adds real rules.

**Independent Test**: Swap in a test policy that denies `billing.delete_account` and confirm the call returns 403 and is traced with status `denied`.

### Tests for User Story 3

> Write these tests FIRST and confirm they FAIL before implementation

- [ ] T012 [P] [US3] Integration test: a deny rule returns 403 and the span is `denied`

### Implementation for User Story 3

- [ ] T013 [US3] Write `policies/main.rego` with default allow and an input schema comment
- [ ] T014 [US3] Wire gateway external authorization to OPA, failing open

**Checkpoint**: User Story 3 works and is independently testable

---

## Phase 5: Polish & Cross-Cutting Concerns

**Purpose**: Documentation and checks that span the stories

- [ ] T015 [P] Document the traffic path and how to open Jaeger in `collectors/README.md`
- [ ] T016 Update module README and tick completed tasks in this file
- [ ] T017 Run `make lint test` and confirm CI is green before opening the PR

---

## Dependencies & Execution Order

- **Spec dependencies**: 004 must be merged to `main` first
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
