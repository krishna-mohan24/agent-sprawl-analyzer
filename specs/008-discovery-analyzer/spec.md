# Feature Specification: Discovery analyzer and detector framework

**Feature Branch**: `008-discovery-analyzer`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Find shadow agents, shared credentials and dormant agents, and establish the shared detector framework all analyzers use."

**Milestone**: M1 Foundation and thin slice | **Depends on**: 006, 007 | **Estimate**: 6-8 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Shadow agents are found (Priority: P1)

Any caller seen in traffic that has no declared profile becomes a `shadow_agent` finding with the calls as evidence.

**Why this priority**: 'Anything that makes calls is an agent' is the first capability on the deck.

**Independent Test**: Send traffic from an unregistered identity and run `make analyze`; one high-severity shadow finding appears.

**Acceptance Scenarios**:

1. **Given** calls from identity `data-export` with no profile, **When** discovery runs, **Then** one `shadow_agent` finding cites those calls
2. **Given** discovery already produced the finding, **When** it runs again, **Then** the same finding is updated, not duplicated

---

### User Story 2 - Shared credentials are found (Priority: P2)

An identity used from more than one workload fingerprint becomes a `shared_credential` finding (this is how the planted cron script with a borrowed key is caught).

**Why this priority**: A borrowed key hides a shadow workload behind a registered identity.

**Independent Test**: Send calls with one agent's key from two workloads; a `shared_credential` finding names both workloads.

**Acceptance Scenarios**:

1. **Given** identity `billing-assistant` seen from two workloads, **When** discovery runs, **Then** a finding lists both workloads and the calls

---

### User Story 3 - Dormant agents are reported (Priority: P3)

Declared agents with no traffic in the analysis window are reported as `dormant_agent` with info severity.

**Why this priority**: Unused agents are sprawl too, and the check is cheap.

**Independent Test**: Declare an agent that never runs; discovery reports it as dormant.

**Acceptance Scenarios**:

1. **Given** a declared agent with zero calls in 7 days, **When** discovery runs, **Then** an info-severity `dormant_agent` finding exists

---

### Edge Cases

- Identity `unknown` from many workloads: grouped per workload, one shadow finding each.
- Agent registered after its traffic was seen: finding auto-resolves on next run.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST provide a detector framework: a `Detector` protocol (`name`, `run(session, window) -> list[FindingDraft]`), a runner that dedupes by fingerprint, and CLI `python -m sprawl_analyzers run [--detector NAME]`.
- **FR-002**: Fingerprints MUST be stable: hash of detector, type and sorted key entities.
- **FR-003**: Runner MUST auto-resolve findings not re-detected in a run, recording the time.
- **FR-004**: Discovery MUST emit `shadow_agent` (high) for observed callers without a current DeclaredProfile.
- **FR-005**: Discovery MUST emit `shared_credential` (high) when one identity appears with more than one workload fingerprint.
- **FR-006**: Discovery MUST emit `dormant_agent` (info) for declared agents with no calls in the window (default 7 days, configurable).
- **FR-007**: Every finding MUST include evidence ids and, where known, the accountable owner and team.
- **FR-008**: Analyzers MUST read and write only through `sprawl_core`.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Planted problems #1 and #2 are detected once spec 012 lands (verified by eval in spec 013).
- **SC-002**: Zero discovery findings on the clean baseline except dormant info items.

## Assumptions

- Analysis runs on demand (CLI) and on a 60-second loop in Compose.
