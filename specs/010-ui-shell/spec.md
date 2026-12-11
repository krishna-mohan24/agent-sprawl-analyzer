# Feature Specification: UI shell: agents and findings

**Feature Branch**: `010-ui-shell`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Build the basic web view that completes the thin slice: an agents page and a findings page."

**Milestone**: M1 Foundation and thin slice | **Depends on**: 009 | **Estimate**: 6-8 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - See every agent at a glance (Priority: P1)

An Agents page lists every agent with team, owner, status (registered, shadow, dormant) and declared versus observed tool counts. Shadow agents stand out.

**Why this priority**: Completes the thin slice: 3 agents → gateway → store → one detector → basic view.

**Independent Test**: Run the demo and the analyzer, open the UI and see three agents; add a shadow caller and see it appear marked as shadow.

**Acceptance Scenarios**:

1. **Given** the demo ran, **When** the Agents page opens, **Then** three agents are listed with counts
2. **Given** a shadow agent exists, **When** the page refreshes, **Then** it appears with a shadow badge

---

### User Story 2 - See and inspect findings (Priority: P1)

A Findings page lists findings by severity with filters; selecting one shows its evidence and a link to the trace in Jaeger.

**Why this priority**: Findings are what the user acts on.

**Independent Test**: Open a shadow finding and follow its Jaeger link.

**Acceptance Scenarios**:

1. **Given** a shadow finding, **When** it is selected, **Then** its evidence calls and a working Jaeger link are shown

---

### Edge Cases

- API unreachable: a clear banner with retry.
- No findings: an empty state explaining how to run the analyzer.
- Narrow screens: tables scroll horizontally, nothing overlaps.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST provide a React + TypeScript + Vite app in `ui/web` with routes `/agents` and `/findings`.
- **FR-002**: The API client MUST be generated from `ui/api/openapi.json` (openapi-typescript) and used through TanStack Query.
- **FR-003**: Agents page MUST show name, team, primary owner, status badge, declared tool count and observed tool count, sortable.
- **FR-004**: Findings page MUST filter by severity, type and status and show evidence and Jaeger links in a side panel.
- **FR-005**: UI MUST poll every 10 seconds so new findings appear without reload.
- **FR-006**: UI MUST run as a Compose service on `localhost:5173`.
- **FR-007**: README MUST include a thin-slice walkthrough: `make up`, `make scenario`, `make scan`, `make analyze`, open the UI.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The thin-slice walkthrough works from a clean clone in under 15 minutes.
- **SC-002**: Component tests cover both pages and the empty and error states.

## Assumptions

- Desktop browser is the primary target; layout remains usable at 768 px.

## Out of Scope

- Graph view (spec 021)
- Finding status changes and alerts (spec 022)
