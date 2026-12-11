# Feature Specification: Trace ingestion

**Feature Branch**: `006-trace-ingestion`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Turn gateway spans into ObservedCall rows and derived Edges in Postgres."

**Milestone**: M1 Foundation and thin slice | **Depends on**: 002, 005 | **Estimate**: 6-8 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Every observed call becomes a row (Priority: P1)

The collector also exports spans to an ingestion service, which normalises each span into one ObservedCall linked to its agent, tool and parent call.

**Why this priority**: Analyzers read clean rows from Postgres, not raw traces.

**Independent Test**: Run the demo scenario and query ObservedCall: one row per hop with correct caller, target, parent and origin.

**Acceptance Scenarios**:

1. **Given** the demo scenario ran, **When** ObservedCall is queried, **Then** four rows exist (three A2A/MCP hops plus the tool call) linked by parent_call_id
2. **Given** the collector retries the same batch, **When** the service receives duplicates, **Then** no duplicate rows are created

---

### User Story 2 - Who-calls-whom edges are maintained (Priority: P1)

Each ingested call updates an Edge: `delegates` for A2A calls, `uses` for MCP calls, with counts and first/last seen times.

**Why this priority**: The delegation graph (spec 016) and the UI graph read edges.

**Independent Test**: Run the demo scenario twice and confirm three edges each with call_count 2.

**Acceptance Scenarios**:

1. **Given** an A2A call from Sales Q&A to Orchestrator, **When** it is ingested, **Then** a `delegates` edge exists with call_count incremented

---

### User Story 3 - Unknown callers are kept, never dropped (Priority: P2)

Calls whose identity matches no Agent are stored with the raw identity and workload, so discovery can find shadow agents.

**Why this priority**: Shadow agents are only discoverable if their traffic is kept.

**Independent Test**: Send a call with no key and confirm an ObservedCall row with `caller_identity='unknown'`.

**Acceptance Scenarios**:

1. **Given** a call with an unknown key, **When** it is ingested, **Then** the row exists with null caller_agent_id and the workload fingerprint

---

### Edge Cases

- Span missing required attributes: stored in a `rejected_spans` log table with the reason; counter exposed.
- Child span arrives before its parent: parent_call_id is filled in by a periodic linker.
- Target tool not in catalog: Tool row created with risk `risky` (unknown is treated as risky) and flagged.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST provide an ingestion service accepting OTLP/HTTP JSON at `POST /v1/traces`.
- **FR-002**: The collector MUST export to both Jaeger and the ingestion service.
- **FR-003**: Ingestion MUST map spans to ObservedCall using only `contracts/span-attributes.md` from spec 005.
- **FR-004**: Ingestion MUST resolve `caller_identity` to an Agent via `Agent.gateway_identity`, leaving it null when unknown.
- **FR-005**: Ingestion MUST be idempotent on span_id.
- **FR-006**: Ingestion MUST link parent calls and set origin_agent_id from the `sprawl.origin.agent` attribute.
- **FR-007**: Ingestion MUST upsert Edges (`delegates` for a2a, `uses` for mcp) with call_count and seen times.
- **FR-008**: System MUST expose ingestion counters (received, stored, rejected) at `/metrics`.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% of demo scenario calls are stored within 10 seconds of the scenario finishing.
- **SC-002**: Zero duplicate rows after replaying the same OTLP batch three times.

## Assumptions

- Agents are registered with a gateway_identity by the scanner (spec 007) or seed data; until then calls store as unknown and are re-linked later.
