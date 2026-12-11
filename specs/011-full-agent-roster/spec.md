# Feature Specification: Full agent roster and HR feed

**Feature Branch**: `011-full-agent-roster`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Build all 18 agents of Lakeshore Supply Co. as a clean baseline with accurate cards, plus the HR feed for owners and teams."

**Milestone**: M2 Synthetic company and evals | **Depends on**: 010 | **Estimate**: 10-12 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - All 18 agents run as a clean baseline (Priority: P1)

The remaining 15 agents are built on the agent kit, split across LangChain and LangGraph, each with an accurate Agent Card and OWNERS.yaml, per `roster.md`.

**Why this priority**: The benchmark needs a realistic company; a clean baseline lets us prove detectors raise no false alarms before problems are planted.

**Independent Test**: Start the stack, run all baseline scenarios, scan and analyze: 18 registered agents and zero low-or-higher findings.

**Acceptance Scenarios**:

1. **Given** the full stack is running, **When** `make scan` runs, **Then** 18 agents are registered across 5 teams plus Shared
2. **Given** baseline scenarios ran, **When** `make analyze` runs, **Then** no finding above info severity exists

---

### User Story 2 - Owners and teams come from an HR feed (Priority: P1)

A synthetic HR feed (JSON) lists people, teams and employment status and is loaded into Owner and Team, so ownership can change over time.

**Why this priority**: Ownership rules (spec 015) need a source of truth that can say someone has left.

**Independent Test**: Run `make seed-hr`, then change one person to departed and reload; the Owner record updates.

**Acceptance Scenarios**:

1. **Given** the HR feed, **When** `make seed-hr` runs, **Then** owners and teams exist and every agent has active primary and backup owners
2. **Given** a person is marked departed in the feed, **When** the feed reloads, **Then** Owner.status is `departed` with `departed_at` set

---

### User Story 3 - A normal day of traffic (Priority: P2)

Scripted baseline scenarios exercise every agent at least once in fake mode.

**Why this priority**: Detectors need traffic for every agent, including clean ones, to measure false positives.

**Independent Test**: Run `make scenarios SET=baseline` and confirm every agent appears in ObservedCall.

**Acceptance Scenarios**:

1. **Given** baseline scenarios, **When** they run in fake mode, **Then** all 18 agents have at least one observed call

---

### Edge Cases

- An agent container fails to start: scenarios touching it fail loudly; others continue.
- HR feed references a team that does not exist: load fails validation listing the row.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST implement the 15 remaining agents listed in `roster.md` on the shared agent kit, roughly half LangChain and half LangGraph.
- **FR-002**: Each agent MUST have an accurate Agent Card (tools, delegates, scope) and an OWNERS.yaml naming active primary and backup owners.
- **FR-003**: Orchestrator MUST be extended to delegate to Billing assistant, Refund agent and Customer lookup as listed.
- **FR-004**: Payroll helper MUST only request employees of its own team in the baseline.
- **FR-005**: System MUST provide `synthetic-company/org/hr_feed.json` (about 30 people across 5 teams) and `make seed-hr` loading it idempotently into Owner and Team.
- **FR-006**: System MUST provide at least one baseline scenario per agent under `scenarios/baseline/`, all runnable in fake mode.
- **FR-007**: Running scan + baseline scenarios + analyze on the clean baseline MUST produce no finding above info severity.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 18 agents registered; 100% have at least one observed call after baseline scenarios.
- **SC-002**: Zero low-or-higher findings on the clean baseline (the false-positive floor).
- **SC-003**: Full stack starts in under 2 minutes.

## Assumptions

- All agents use `ANTHROPIC_MODEL_AGENT` in live mode; fake mode is used in CI.
- Machine has at least 8 GB RAM for the full Compose stack.
