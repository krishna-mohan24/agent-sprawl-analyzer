# Feature Specification: Demo, write-up and open benchmark

**Feature Branch**: `023-demo-and-benchmark-release`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "One-command demo of the deck's story, a write-up draft with real eval numbers, and the synthetic company packaged as an open benchmark."

**Milestone**: M4 Policy, UI and release | **Depends on**: 022 | **Estimate**: 6-8 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - One command runs the demo story (Priority: P1)

`make demo` starts the stack, seeds data, runs the clean baseline then pack v1, analyzes, and opens the UI on the hidden-reach finding: 'This agent claims read-only access, and here is the path where it can delete customer records.'

**Why this priority**: The demo is what a hiring manager or your manager sees first.

**Independent Test**: From a clean clone, `make demo` reaches the highlighted path in the UI with no manual steps.

**Acceptance Scenarios**:

1. **Given** a clean clone with `.env`, **When** `make demo` runs, **Then** the browser opens on the Sales Q&A hidden-reach path
2. **Given** the demo, **When** `docs/demo-script.md` is followed, **Then** every step matches what the screen shows

---

### User Story 2 - Write-up with real numbers (Priority: P2)

`docs/writeup.md` follows the outline 'Registries record claims; here is how to verify them', with tables generated from the latest eval report.

**Why this priority**: The write-up is how the work gets shared.

**Independent Test**: Run `make writeup-tables` and confirm the tables match `evals/reports/latest`.

**Acceptance Scenarios**:

1. **Given** a latest eval report, **When** `make writeup-tables` runs, **Then** metric tables in the write-up are regenerated

---

### User Story 3 - Publish the benchmark (Priority: P3)

The synthetic company, answer key and scoring CLI are documented so others can plug in their own detector: export findings as JSON, run the scorer.

**Why this priority**: The deck's final step: publish the benchmark as open source.

**Independent Test**: Score a hand-written findings JSON file with `sprawl-bench score findings.json` and get a report.

**Acceptance Scenarios**:

1. **Given** a findings JSON file in the documented format, **When** the scorer runs, **Then** a report with precision and recall is printed

---

### Edge Cases

- Demo on a slow machine: `make demo` waits on health checks rather than fixed sleeps.
- No API key: demo runs entirely in fake mode.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST provide `make demo` that runs end to end in fake mode and opens the UI at the P03 path.
- **FR-002**: System MUST provide `docs/demo-script.md` with the five-minute narrative from the deck.
- **FR-003**: System MUST provide `docs/writeup.md` (outline plus generated metric tables) and `make writeup-tables`.
- **FR-004**: System MUST provide `synthetic-company/BENCHMARK.md` describing the company, problems, traps, findings JSON format and scoring.
- **FR-005**: System MUST provide a scoring CLI that accepts an external findings JSON file.
- **FR-006**: Root README MUST link the deck, demo script, write-up and benchmark.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: `make demo` completes from a clean clone in under 10 minutes.
- **SC-002**: An outside user can score their own findings file following only BENCHMARK.md.

## Assumptions

- Benchmark is released under the repository's MIT licence.
