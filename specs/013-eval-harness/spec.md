# Feature Specification: Eval harness

**Feature Branch**: `013-eval-harness`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Score every detector against the answer key: precision, recall, results by difficulty, traps as false positives, plus cost and latency."

**Milestone**: M2 Synthetic company and evals | **Depends on**: 012 | **Estimate**: 6-8 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Score findings against the answer key (Priority: P1)

`make eval` runs the full pipeline (pack v1, scenarios, scan, analyze), matches findings to problems and reports precision and recall per detector and by difficulty.

**Why this priority**: 'Measured, not claimed' is how the project stands out (constitution IV).

**Independent Test**: With only discovery implemented, `make eval` reports P01 and P02 found and other detectors as not implemented.

**Acceptance Scenarios**:

1. **Given** discovery is the only detector, **When** `make eval` runs, **Then** discovery shows recall 2/2 and other detectors show `n/a`, not zero
2. **Given** a finding matching no problem, **When** it is scored, **Then** it counts as a false positive

---

### User Story 2 - Traps and the clean baseline catch false positives (Priority: P1)

Trap matches and any low-or-higher finding on clean agents count as false positives; a separate clean-baseline run reports its finding count.

**Why this priority**: Precision only means something if false positives are hunted for deliberately.

**Independent Test**: Force a duplicate finding for Ticket triage and Escalation router; eval reports trap T01 violated.

**Acceptance Scenarios**:

1. **Given** a finding violating trap T01, **When** eval runs, **Then** the report lists T01 as violated and precision drops

---

### User Story 3 - Reports are saved and guarded in CI (Priority: P2)

Each run writes JSON and Markdown reports with git sha, model names, token usage, cost and latency per detector. CI runs eval in fake mode and fails if any detector's recall or precision drops below its recorded baseline.

**Why this priority**: Prevents regressions and produces the numbers for the write-up.

**Independent Test**: Lower a detector's output in a branch and confirm the CI eval job fails.

**Acceptance Scenarios**:

1. **Given** a recorded baseline, **When** a change lowers recall, **Then** the CI eval job fails naming the detector

---

### Edge Cases

- Detector crashes mid-run: report marks it `error`, others still score.
- Finding with multiple agents matches two problems: counted once, for the best match (same type first).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST provide `python -m sprawl_evals run --pack v1` and `make eval` orchestrating reset, pack, scenarios, scan, analyze and scoring.
- **FR-002**: Scoring MUST use the matching rule in spec 012's ground-truth contract.
- **FR-003**: Report MUST show per detector: true positives, false positives, false negatives, precision, recall; and recall by difficulty.
- **FR-004**: Detectors with no implementation MUST show `n/a`.
- **FR-005**: Report MUST include a clean-baseline run (`--pack none`) with its count of low-or-higher findings.
- **FR-006**: Report MUST include tokens, cost (USD) and latency per LLM-using detector, read from the run log written by detectors.
- **FR-007**: Reports MUST be written to `evals/reports/<timestamp>/report.json` and `report.md`; the latest is copied to `evals/reports/latest/`.
- **FR-008**: CI MUST run eval in fake mode and compare against `evals/baseline.json` thresholds.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A full fake-mode eval completes in under 5 minutes.
- **SC-002**: Report numbers are reproducible: two runs on the same commit give identical results in fake mode.

## Assumptions

- Detectors record LLM usage through a shared helper in `sprawl_core` (`record_llm_usage`).
