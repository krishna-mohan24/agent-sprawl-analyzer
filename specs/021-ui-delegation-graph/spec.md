# Feature Specification: UI: delegation graph view

**Feature Branch**: `021-ui-delegation-graph`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "An interactive graph of agents, tools and delegation, highlighting risky paths, with a declared-versus-observed panel per agent."

**Milestone**: M4 Policy, UI and release | **Depends on**: 016 | **Estimate**: 8-10 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - See the whole company as a graph (Priority: P1)

A Graph page draws agents and tools as nodes and observed calls as edges (Cytoscape.js). Risky tools are marked, shadow agents have a dashed outline, and teams can be filtered.

**Why this priority**: The deck's strongest visual moment.

**Independent Test**: Open the Graph page on pack v1: 18 agents plus tools, with the cron workload visible.

**Acceptance Scenarios**:

1. **Given** pack v1, **When** the Graph page opens, **Then** all agents and used tools render with team colours and risky tools marked
2. **Given** the team filter set to Sales, **When** the graph updates, **Then** only Sales agents and their reach remain

---

### User Story 2 - Follow the risky chain (Priority: P1)

Selecting a hidden-reach finding or an agent highlights its paths to risky tools, dimming everything else.

**Why this priority**: Makes 'the risk only appears when you follow the chain' visible.

**Independent Test**: Select Sales Q&A: the path to delete_account is highlighted.

**Acceptance Scenarios**:

1. **Given** Sales Q&A is selected, **When** its access is shown, **Then** the path Sales Q&A → Orchestrator → Billing assistant → delete_account is highlighted

---

### User Story 3 - Claims versus behaviour side by side (Priority: P2)

An agent panel shows declared tools and scope on the left and observed tools and calls on the right, with mismatches marked.

**Why this priority**: Shows the thesis directly for any agent.

**Independent Test**: Open Expense auditor: send_external_email shows as observed but not declared.

**Acceptance Scenarios**:

1. **Given** Expense auditor, **When** its panel opens, **Then** send_external_email is marked as observed but not allowed

---

### Edge Cases

- Large graph (100 agents): layout stays under 2 seconds; labels hide when zoomed out.
- Colour is not the only cue: risky tools also use a shape and a label.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: UI MUST add a `/graph` route rendering `/graph` API data with Cytoscape.js and a deterministic layout.
- **FR-002**: Nodes MUST distinguish agents, tools, risky tools (shape plus colour) and shadow agents (dashed).
- **FR-003**: Selecting an agent or a hidden-reach finding MUST highlight its risky paths from `/agents/{id}/access`.
- **FR-004**: Agent panel MUST show declared and observed as two columns with mismatch markers.
- **FR-005**: Graph MUST support team filter, zoom, fit and search by agent name.
- **FR-006**: Findings page MUST link each hidden-reach finding to the graph with that path selected.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The demo path is visible within two clicks from the home page.
- **SC-002**: Component tests cover highlighting and the side-by-side panel.

## Assumptions

- Desktop-first; on narrow screens the panel stacks under the graph.
