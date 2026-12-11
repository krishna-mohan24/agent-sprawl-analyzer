# Feature Specification: Policy feedback to the gateway

**Feature Branch**: `020-policy-feedback`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Turn high-severity findings into suggested OPA rules that a person approves and the gateway enforces."

**Milestone**: M4 Policy, UI and release | **Depends on**: 016, 017 | **Estimate**: 6-8 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Findings produce suggested rules (Priority: P1)

For hidden reach, scope violation and shadow agent findings, a template generates a Rego rule plus an OPA unit test and stores them as a PolicySuggestion linked to the finding. Example: deny `billing.delete_account` when the origin agent is Sales Q&A.

**Why this priority**: Closes the loop on the architecture slide: new rules flow back to the gateway.

**Independent Test**: Run analyze on pack v1 and list suggestions: one per eligible finding, each passing `opa test`.

**Acceptance Scenarios**:

1. **Given** the P03 hidden reach finding, **When** suggestions are generated, **Then** a rule denying delete_account for origin sales-qa exists and its test passes

---

### User Story 2 - Approve and enforce (Priority: P1)

A person approves a suggestion via CLI (UI in spec 022). The rule is written to the policy folder, OPA reloads, and the next violating call is denied and traced as `denied`.

**Why this priority**: Governance means enforcement, not just reports; humans stay in control.

**Independent Test**: Approve the P03 suggestion, rerun its scenario, and see a 403 and a `denied` call.

**Acceptance Scenarios**:

1. **Given** an approved P03 rule, **When** the P03 scenario reruns, **Then** delete_account returns 403 and ObservedCall status is `denied`
2. **Given** the same rule, **When** Billing assistant is called directly by Orchestrator for a legitimate request from another origin, **Then** the call is still allowed

---

### Edge Cases

- Rejected suggestions are kept for audit and not regenerated for the same finding fingerprint.
- Generated Rego fails `opa check`: suggestion is marked invalid and logged; never written to the policy folder.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST add a PolicySuggestion entity (finding_id, rego, test_rego, status, decided_at) via migration.
- **FR-002**: Rego MUST be generated from templates (no LLM) for hidden_reach (deny action by origin), scope_violation (deny action by caller) and shadow_agent (deny unknown identity to risky actions).
- **FR-003**: Every suggestion MUST include an OPA unit test and pass `opa check` and `opa test` before it is stored as valid.
- **FR-004**: CLI MUST provide `policy list`, `policy approve <id>`, `policy reject <id>`.
- **FR-005**: Approval MUST write the rule to `collectors/gateway/policies/generated/` and trigger an OPA bundle reload.
- **FR-006**: API MUST add `GET /policies` and `POST /policies/{id}/approve|reject`; OpenAPI updated.
- **FR-007**: A finding whose rule is approved MUST show the policy link.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: After approving the P03 rule, rerunning its scenario yields a denied call within 10 seconds.
- **SC-002**: 100% of generated rules pass `opa test`.

## Assumptions

- OPA input includes origin agent from baggage (spec 005).
