# Feature Specification: Read API for the UI

**Feature Branch**: `009-core-api`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Expose agents, findings and the graph through a read-only HTTP API for the UI."

**Milestone**: M1 Foundation and thin slice | **Depends on**: 008 | **Estimate**: 5-6 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - List agents with claims and behaviour side by side (Priority: P1)

`GET /agents` returns each agent with team, owners, status, declared tool count and observed tool count; `GET /agents/{id}` returns declared profile and observed tools in two separate blocks.

**Why this priority**: The UI's agents page and detail panel need this.

**Independent Test**: Call `/agents` after the demo scenario and confirm three agents with counts.

**Acceptance Scenarios**:

1. **Given** the demo scenario ran and was scanned, **When** `GET /agents` is called, **Then** three agents are returned with declared and observed counts
2. **Given** an agent id, **When** `GET /agents/{id}` is called, **Then** `declared` and `observed` are separate objects

---

### User Story 2 - List and inspect findings (Priority: P1)

`GET /findings` supports filters (type, severity, status, agent) and pagination; `GET /findings/{id}` returns full evidence including linked calls and a Jaeger trace link.

**Why this priority**: Findings are the product's output.

**Independent Test**: Create a shadow finding and fetch it with a severity filter.

**Acceptance Scenarios**:

1. **Given** a high shadow finding, **When** `GET /findings?severity=high` is called, **Then** it is returned with evidence ids and a Jaeger link

---

### User Story 3 - Fetch the graph (Priority: P2)

`GET /graph` returns nodes (agents, tools) and edges with counts and risk levels, ready for Cytoscape.js.

**Why this priority**: Feeds the delegation graph view (spec 021) and the thin-slice view.

**Independent Test**: Fetch `/graph` after the demo scenario: 4 nodes plus tool nodes and 3 edges.

**Acceptance Scenarios**:

1. **Given** the demo scenario ran, **When** `GET /graph` is called, **Then** edges include Sales Q&A → Orchestrator with call_count

---

### Edge Cases

- Empty database: endpoints return empty lists, not errors.
- Unknown id: 404 with a JSON error body.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST provide a FastAPI service in `ui/api` with `GET /health`, `/agents`, `/agents/{id}`, `/findings`, `/findings/{id}`, `/graph`.
- **FR-002**: Agent detail MUST keep `declared` and `observed` as separate objects.
- **FR-003**: Findings MUST support filtering by type, severity, status and agent, with cursor pagination.
- **FR-004**: Finding detail MUST include a Jaeger URL for each referenced trace.
- **FR-005**: API MUST publish its OpenAPI document; the committed copy lives at `ui/api/openapi.json` and CI fails if it drifts.
- **FR-006**: API MUST allow CORS from the UI origin configured in `.env`.
- **FR-007**: API MUST be read-only in this spec.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: All endpoints respond in under 200 ms locally with the full synthetic company.
- **SC-002**: OpenAPI drift check runs in CI.

## Assumptions

- No authentication: the stack runs locally only.
