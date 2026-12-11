# Feature Specification: UI: findings workflow, alerts and eval results

**Feature Branch**: `022-ui-findings-and-alerts`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Let people acknowledge and resolve findings, approve policy suggestions, receive alerts, and see the latest eval results."

**Milestone**: M4 Policy, UI and release | **Depends on**: 020, 021 | **Estimate**: 6-8 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Work through findings (Priority: P1)

The Findings page shows counts by severity and type, lets a person acknowledge or resolve a finding, and approve or reject its policy suggestion.

**Why this priority**: Turns findings into a governance workflow.

**Independent Test**: Acknowledge a finding and approve the P03 policy from the UI; the scenario rerun is denied.

**Acceptance Scenarios**:

1. **Given** an open finding, **When** it is acknowledged, **Then** its status changes and persists after reload
2. **Given** the P03 suggestion, **When** it is approved in the UI, **Then** the rule is enforced as in spec 020

---

### User Story 2 - Alerts for new serious findings (Priority: P2)

New high or critical findings appear in an alert feed in the UI and are optionally sent to a webhook (Slack-compatible JSON).

**Why this priority**: The architecture's outputs layer includes alerts.

**Independent Test**: Configure a test webhook receiver; trigger a new high finding; one POST arrives.

**Acceptance Scenarios**:

1. **Given** `ALERT_WEBHOOK_URL` set, **When** a new high finding is created, **Then** exactly one webhook POST is sent
2. **Given** the same finding re-detected, **When** the analyzer runs again, **Then** no duplicate alert is sent

---

### User Story 3 - See how well detectors perform (Priority: P3)

An Evals page shows the latest report: precision and recall per detector, by difficulty, traps, and LLM cost.

**Why this priority**: Puts 'measured, not claimed' on screen for the demo.

**Independent Test**: Run `make eval` and open the Evals page.

**Acceptance Scenarios**:

1. **Given** a latest report exists, **When** the Evals page opens, **Then** per-detector metrics and cost are shown

---

### Edge Cases

- Webhook down: retried 3 times with backoff, then logged.
- No eval report yet: empty state explains `make eval`.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: API MUST add `PATCH /findings/{id}` (status) and `GET /evals/latest`; OpenAPI updated.
- **FR-002**: Findings page MUST show summary counts and status actions, and policy approve/reject when a suggestion exists.
- **FR-003**: Analyzer runner MUST emit alerts for newly created high and critical findings to an alert table and, if configured, to `ALERT_WEBHOOK_URL`.
- **FR-004**: UI MUST show an alert feed (bell with unread count).
- **FR-005**: UI MUST add an Evals page rendering the latest report.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Status changes persist and are reflected within one poll cycle.
- **SC-002**: Zero duplicate alerts across 10 analyzer runs.

## Assumptions

- Single local user; no authentication.
