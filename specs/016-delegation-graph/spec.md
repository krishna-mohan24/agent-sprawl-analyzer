# Feature Specification: Delegation graph and hidden reach

**Feature Branch**: `016-delegation-graph`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Follow observed call chains to compute each agent's real effective access and flag agents that can reach risky actions their claims don't allow."

**Milestone**: M3 Analyzers | **Depends on**: 013 | **Estimate**: 8-10 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Compute effective access (Priority: P1)

For every agent, the graph analyzer follows observed `delegates` edges (recursive SQL, cycle-safe) to list every tool reachable directly or through other agents, with the path.

**Why this priority**: This is the deck's centrepiece: an agent's real blast radius, not its declared one.

**Independent Test**: Query Sales Q&A's effective access after problem scenarios: Billing `delete_account` via Orchestrator and Billing assistant.

**Acceptance Scenarios**:

1. **Given** pack v1 scenarios ran, **When** effective access for Sales Q&A is computed, **Then** it includes `billing.delete_account` with path Sales Q&A → Orchestrator → Billing assistant
2. **Given** a delegation cycle A → B → A, **When** access is computed, **Then** it terminates and lists each tool once with the shortest path

---

### User Story 2 - Flag hidden reach (Priority: P1)

If an agent can reach a risky action through at least one hop and its own claim does not allow it (declared read-only, or the action is not in its declared tools), emit `hidden_reach` with the full path and the owners along it.

**Why this priority**: Catches P03 and P04: no single agent looks dangerous; the chain is.

**Independent Test**: Run analyze on pack v1: hidden reach findings for Sales Q&A and Onboarding agent, none for clean agents.

**Acceptance Scenarios**:

1. **Given** pack v1, **When** the graph analyzer runs, **Then** findings exist for Sales Q&A (delete_account) and Onboarding agent (grant_admin)
2. **Given** Orchestrator delegates to Billing assistant and declares that delegation, **When** the analyzer runs, **Then** no finding for Orchestrator itself, because its declared delegates include the agent that holds the tool

---

### User Story 3 - Expose access through the API (Priority: P2)

`GET /agents/{id}/access` and path data on `/graph` let the UI highlight risky paths.

**Why this priority**: The demo needs the path visible on screen.

**Independent Test**: Call the endpoint for Sales Q&A and receive the path.

**Acceptance Scenarios**:

1. **Given** Sales Q&A, **When** `GET /agents/{id}/access` is called, **Then** risky tools are returned with paths and hop counts

---

### Edge Cases

- Very long chains: maximum depth `GRAPH_MAX_DEPTH` (default 6).
- Denied calls (status `denied`) do not create reach.
- Edges older than the window (default 30 days) are ignored.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST compute effective access with a recursive CTE over observed `delegates` and `uses` edges, with cycle protection and max depth.
- **FR-002**: Only observed edges with status ok within the window MUST count.
- **FR-003**: Detector `delegation_graph` MUST emit `hidden_reach` per (origin agent, risky tool) when the origin's current declared claim does not allow that tool: declared access read-only, or tool not in its declared tools and not reachable through its declared delegates.
- **FR-004**: Severity MUST be high for one intermediate hop and critical for actions in the `delete_*` or `grant_*` families.
- **FR-005**: Evidence MUST include the path, the ObservedCall ids proving each hop and each hop's owner.
- **FR-006**: API MUST add `GET /agents/{id}/access` and path data to `/graph`; OpenAPI updated.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Eval recall 2/2 for P03 and P04 with zero false positives on clean agents.
- **SC-002**: Effective access for 100 agents computes in under 2 seconds.

## Assumptions

- Edges are derived only from observed calls (spec 006).
