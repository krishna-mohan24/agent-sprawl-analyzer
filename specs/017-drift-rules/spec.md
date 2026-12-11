# Feature Specification: Drift detection: rules

**Feature Branch**: `017-drift-rules`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Flag observed tools and actions that fall outside an agent's declared claim, using deterministic rules."

**Milestone**: M3 Analyzers | **Depends on**: 013 | **Estimate**: 5-6 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Undeclared tools and scope violations (Priority: P1)

Compare each observed call with the declared profile version valid at the time of the call. Emit `undeclared_tool` when the tool is not declared, and `scope_violation` when a risky action is made by an agent declared read-only, or an external action (send_external_email, export_data) by an agent declared internal-only.

**Why this priority**: Catches P05 and P06 cheaply and deterministically (rules before LLMs).

**Independent Test**: Run analyze on pack v1: scope violations for Expense auditor and Incident summarizer.

**Acceptance Scenarios**:

1. **Given** Expense auditor declared read-only, **When** it sends an external email, **Then** a `scope_violation` finding cites the call
2. **Given** Incident summarizer declared internal-only, **When** it calls export_data, **Then** a `scope_violation` finding cites the call

---

### User Story 2 - Legitimate changes are not drift (Priority: P1)

Calls are judged against the profile version valid when the call happened, so an agent that updates its card before using a new tool is not flagged (trap T02).

**Why this priority**: False positives destroy trust in governance tools.

**Independent Test**: Run the T02 scenario: Support Q&A uses its newly declared tool and no finding appears.

**Acceptance Scenarios**:

1. **Given** Support Q&A's card version 2 adds a tool, **When** it calls that tool after the change, **Then** no drift finding is raised

---

### Edge Cases

- Call before any profile exists: handled by discovery (shadow), not drift.
- Tool classified external but declared explicitly: allowed unless declared internal-only.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Detector `drift_rules` MUST evaluate observed calls against the DeclaredProfile version valid at `started_at`.
- **FR-002**: MUST emit `undeclared_tool` (medium) for tools not in declared tools.
- **FR-003**: MUST emit `scope_violation` (high) for risky actions by read-only agents and for external actions by internal-only agents.
- **FR-004**: External actions MUST be defined in the tool catalog (`external: true`) rather than hard-coded.
- **FR-005**: Findings MUST group calls per (agent, tool, rule) and cite up to 20 example call ids.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Eval recall 2/2 for P05 and P06; trap T02 not violated.
- **SC-002**: Runs in under 2 seconds over 10,000 calls.

## Assumptions

- Tool catalog gains an `external` flag in this spec.
