# Feature Specification: LLM-driven traffic generator

**Feature Branch**: `014-llm-traffic-generator`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Generate realistic, randomised requests across agents in live mode with Claude, with budget guardrails, and record runs for deterministic replay."

**Milestone**: M2 Synthetic company and evals | **Depends on**: 012 | **Estimate**: 5-6 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Realistic random traffic in live mode (Priority: P1)

`make traffic N=200 LLM_MODE=live` sends varied, seeded requests from request templates to entry agents, with agents reasoning live on Claude. This adds realistic noise on top of scripted scenarios.

**Why this priority**: Detectors must work on messy traffic, not just scripted paths.

**Independent Test**: Run 20 live requests and confirm calls are spread across most agents with varied arguments.

**Acceptance Scenarios**:

1. **Given** an API key and budget, **When** 20 requests run, **Then** at least 12 distinct agents receive calls

---

### User Story 2 - Budget guardrails (Priority: P1)

Runs stop when a request count, token or dollar cap is reached, and report what was spent.

**Why this priority**: Keeps a personal project affordable.

**Independent Test**: Set `TRAFFIC_MAX_USD=0.10` and confirm the run stops at the cap with a summary.

**Acceptance Scenarios**:

1. **Given** a $0.10 cap, **When** the run reaches it, **Then** it stops cleanly and prints spend so far

---

### User Story 3 - Record and replay (Priority: P2)

A live run can be exported as a snapshot (ObservedCall and edge rows plus scripted responses) and replayed into a fresh database for deterministic evals.

**Why this priority**: Lets evals include realistic traffic without calling Claude every time.

**Independent Test**: Export a live run, reset, import, and confirm identical row counts and an identical eval report.

**Acceptance Scenarios**:

1. **Given** an exported snapshot, **When** it is imported into a fresh database, **Then** eval results match the original run

---

### Edge Cases

- Rate limiting from the API: exponential backoff, counted in the summary.
- Agent error mid-request: logged and the run continues.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST provide request templates per agent with seeded random slot filling (customers, invoices, employees from the seeded data).
- **FR-002**: System MUST provide `make traffic N=… LLM_MODE=live` with `TRAFFIC_MAX_REQUESTS`, `TRAFFIC_MAX_TOKENS`, `TRAFFIC_MAX_USD` caps.
- **FR-003**: Generator MUST record token usage and cost via `record_llm_usage`.
- **FR-004**: System MUST provide `make snapshot-export NAME=…` and `make snapshot-import NAME=…`.
- **FR-005**: Eval harness MUST accept `--snapshot NAME` to score a recorded run.
- **FR-006**: Fake mode MUST also work (picks scripted responses) so the generator is testable in CI.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A 200-request live run costs under the configured cap and finishes in under 30 minutes.
- **SC-002**: Snapshot replay reproduces eval results exactly.

## Assumptions

- `ANTHROPIC_MODEL_AGENT` defaults to a small, inexpensive Claude model.
