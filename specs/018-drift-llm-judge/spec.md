# Feature Specification: Drift detection: LLM judge

**Feature Branch**: `018-drift-llm-judge`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Use a Claude judge to catch semantic drift the rules cannot see, with structured output, cost controls and evals against the rules-only baseline."

**Milestone**: M3 Analyzers | **Depends on**: 017 | **Estimate**: 8-10 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Judge catches subtle drift (Priority: P1)

For each agent, the judge receives its declared profile (description, skills, scope) and a sample of observed calls with arguments, and returns a structured verdict: drift or not, type, evidence call ids, confidence and a short rationale. It catches P07: Payroll helper reading employees outside its own team with an allowed tool.

**Why this priority**: Proves AI engineering skill: an LLM where judgment is needed, measured properly.

**Independent Test**: Run the judge in fake mode with recorded responses on pack v1: P07 found; no finding for clean agents.

**Acceptance Scenarios**:

1. **Given** Payroll helper's cross-team calls, **When** the judge runs, **Then** a `semantic_drift` finding cites those calls with confidence ≥ 0.7
2. **Given** a clean agent, **When** the judge runs, **Then** verdict is no drift and nothing is emitted

---

### User Story 2 - Cost and latency are controlled (Priority: P1)

The judge only reviews agents with new calls since the last review, samples calls (stratified by tool), caches by input hash, and records tokens, cost and latency.

**Why this priority**: LLM checks must stay affordable and fast at 100 agents.

**Independent Test**: Run twice with no new traffic: the second run makes zero model calls.

**Acceptance Scenarios**:

1. **Given** no new calls since the last run, **When** the judge runs, **Then** zero model calls are made
2. **Given** any live run, **When** it finishes, **Then** usage is recorded per agent

---

### User Story 3 - Judge is measured against rules (Priority: P2)

Evals compare rules-only versus rules plus judge on recall, precision, cost and latency, on pack v1 and a recorded live snapshot.

**Why this priority**: Shows when the LLM is worth its cost; key content for the write-up.

**Independent Test**: `make eval` shows both columns.

**Acceptance Scenarios**:

1. **Given** pack v1, **When** eval runs, **Then** the report has rules-only and rules+judge columns with cost

---

### Edge Cases

- Malformed model output: one retry, then the agent is marked `judge_error` in the run log; no finding.
- Agent with over 500 calls: sample capped at `JUDGE_SAMPLE_SIZE` (default 40).
- Rules already flagged the same calls: judge findings are suppressed for those calls.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Detector `drift_judge` MUST call Claude via `ANTHROPIC_MODEL_JUDGE` using tool-use structured output with a JSON Schema for the verdict.
- **FR-002**: Prompt MUST be versioned in the repository (`prompts/drift_judge_v1.md`) and the version stored on each finding.
- **FR-003**: Judge MUST only emit findings with confidence at or above `JUDGE_MIN_CONFIDENCE` (default 0.7).
- **FR-004**: Judge MUST support fake mode with recorded responses (cassettes) keyed by input hash; CI uses fake mode.
- **FR-005**: Judge MUST skip agents without new calls, sample calls stratified by tool, and cache verdicts by input hash.
- **FR-006**: Judge MUST record tokens, cost and latency via `record_llm_usage`.
- **FR-007**: Eval report MUST compare rules-only with rules+judge.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Eval recall 1/1 on P07 in fake mode with zero trap violations.
- **SC-002**: Judge run over 18 agents costs under $0.50 and finishes in under 2 minutes live.
- **SC-003**: A labelled set of 30 agent-call samples (15 drift, 15 clean) reaches at least 85% accuracy live.

## Assumptions

- Cassettes are recorded once with a live run and committed.
- The labelled set is built from pack v1 plus a recorded live snapshot.
