# Feature Specification: Ownership rules

**Feature Branch**: `015-ownership-rules`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Detect orphaned agents, ownerless agents, missing backup owners and (optionally) owner overload, naming the accountable team."

**Milestone**: M3 Analyzers | **Depends on**: 013 | **Estimate**: 4-5 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Orphaned and ownerless agents are flagged (Priority: P1)

An agent whose primary owner has departed becomes `orphaned_agent` (high). An agent with no primary owner becomes `ownerless_agent` (high). Each names the team as the accountable fallback.

**Why this priority**: Answers 'who owns this agent?' and 'who is accountable?' from the deck.

**Independent Test**: With pack v1, run analyze: Escalation router is orphaned (P10); shadow agents are ownerless.

**Acceptance Scenarios**:

1. **Given** Escalation router's owner departed, **When** ownership runs, **Then** an orphaned finding names the Support team as accountable
2. **Given** an agent with no primary owner, **When** ownership runs, **Then** an ownerless finding exists

---

### User Story 2 - Weak ownership is surfaced (Priority: P2)

Agents with no backup owner get `no_backup_owner` (low). Owner overload (one person owning more than N agents) is available but off by default.

**Why this priority**: Single points of failure are cheap to catch; overload matters at scale.

**Independent Test**: Remove a backup owner and confirm a low finding; enable overload with N=2 and confirm it fires.

**Acceptance Scenarios**:

1. **Given** an agent with no backup, **When** ownership runs, **Then** a low `no_backup_owner` finding exists
2. **Given** `OWNER_OVERLOAD_MAX=2`, **When** one person owns 3 agents, **Then** an `owner_overload` finding exists

---

### Edge Cases

- Owner on leave: not orphaned; a low finding only if the backup is also unavailable.
- Owner returns (status active again): finding auto-resolves.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Detector `ownership` MUST implement the four rules as specified with severities high, high, low, medium.
- **FR-002**: Findings MUST set accountable_owner (backup if available) and accountable_team.
- **FR-003**: Owner overload MUST be off unless `OWNER_OVERLOAD_MAX` is set.
- **FR-004**: Detector MUST be pure SQL rules (no LLM).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Eval shows ownership recall 1/1 for P10 and zero trap violations.
- **SC-002**: Detector runs in under 1 second at 100 agents.

## Assumptions

- Shadow agents with no owner yield both a discovery and an ownership finding; the UI groups them by agent.
