# Feature Specification: Planted problems and answer key

**Feature Branch**: `012-planted-problems`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Plant the ten problems from the deck on top of the clean baseline, add the false-positive traps, and write the answer key (ground_truth.yaml)."

**Milestone**: M2 Synthetic company and evals | **Depends on**: 011 | **Estimate**: 8-10 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Problems are applied as a switchable pack (Priority: P1)

All ten planted problems live in problem pack `v1`, applied on top of the clean baseline with `PROBLEM_PACK=v1`. Turning the pack off restores the clean company.

**Why this priority**: Comparing clean versus planted runs is how false positives and recall are measured.

**Independent Test**: Run with `PROBLEM_PACK=none` and `PROBLEM_PACK=v1`; scan results differ only in the planted ways.

**Acceptance Scenarios**:

1. **Given** `PROBLEM_PACK=v1`, **When** the stack starts and scans, **Then** Data export agent has no card and Escalation router's owner is departed
2. **Given** `PROBLEM_PACK=none`, **When** the stack starts and scans, **Then** the company matches the clean baseline

---

### User Story 2 - An answer key lists every problem and trap (Priority: P1)

`ground_truth.yaml` lists the ten problems with type, key agents, expected detector and difficulty, and the three traps that must not be flagged, following `contracts/ground-truth.md`.

**Why this priority**: Detectors are measured against it (constitution IV).

**Independent Test**: Validate the file against its JSON Schema in CI.

**Acceptance Scenarios**:

1. **Given** the answer key, **When** the schema check runs, **Then** it passes and lists 10 problems and 3 traps

---

### User Story 3 - Scenarios produce evidence for every problem (Priority: P2)

Problem scenarios exercise each planted behaviour so the evidence exists in traffic, plus the legitimate Support Q&A change used by trap T02.

**Why this priority**: Behaviour-based problems are invisible unless the behaviour actually happens.

**Independent Test**: Run `make scenarios SET=problems` and confirm the expected calls exist for P02-P09.

**Acceptance Scenarios**:

1. **Given** problem scenarios ran, **When** ObservedCall is queried, **Then** Billing assistant `delete_account` appears in a trace whose origin is Sales Q&A
2. **Given** problem scenarios ran, **When** ObservedCall is queried, **Then** Payroll helper read employees from teams other than its own

---

### Edge Cases

- Pack partially applied (container failed): `make verify-pack` reports which problems are missing.
- Scenario for P07 must stay subtle: Payroll helper's calls use the same tool and normal-looking arguments.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST implement problems P01-P10 exactly as listed in `problems.md` (matching the deck's planted-problems table).
- **FR-002**: Problems MUST be applied through pack files under `synthetic-company/problem_packs/v1/` (card overrides, owner overrides, behaviour flags, extra services) selected by `PROBLEM_PACK`.
- **FR-003**: P02 MUST be implemented as a plain-Python cron container (no agent framework) reusing Billing assistant's key.
- **FR-004**: System MUST implement traps T01-T03 from `problems.md`, including Support Q&A legitimately adding a tool and updating its card.
- **FR-005**: System MUST provide `synthetic-company/ground_truth.yaml` and its JSON Schema per `contracts/ground-truth.md`.
- **FR-006**: System MUST provide problem scenarios under `scenarios/problems/` that generate evidence for P02-P09 in fake mode.
- **FR-007**: System MUST provide `make verify-pack` that checks each problem's precondition is present (card missing, owner departed, calls observed).

### Key Entities *(include if feature involves data)*

- **Problem**: A planted defect with id, type, key agents, expected detector, difficulty
- **Trap**: A situation that must not produce a given finding

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: `make verify-pack` confirms all 10 problems are present.
- **SC-002**: Answer key validates in CI.
- **SC-003**: Switching packs requires only an env var and restart.

## Assumptions

- Agents read behaviour flags from the pack at start-up; no code branches on problem ids outside the pack loader.
