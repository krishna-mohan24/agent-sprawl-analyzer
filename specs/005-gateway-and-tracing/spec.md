# Feature Specification: Agent gateway and tracing

**Feature Branch**: `005-gateway-and-tracing`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Put agentgateway in front of all MCP and A2A traffic, with an OPA policy hook, and export every call as OpenTelemetry traces to Jaeger."

**Milestone**: M1 Foundation and thin slice | **Depends on**: 004 | **Estimate**: 8-10 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - All agent traffic passes through one gateway (Priority: P1)

Agents reach tool servers and other agents only through agentgateway. The gateway authenticates each caller from its bearer key and maps it to an identity. Direct access to servers is blocked by the Docker network layout.

**Why this priority**: The gateway is the single place where observed behaviour is captured; anything that bypasses it is invisible.

**Independent Test**: Run the demo scenario and confirm it succeeds through the gateway; try a direct call from an agent container to the Billing server and confirm it fails.

**Acceptance Scenarios**:

1. **Given** the stack is running, **When** the demo scenario runs, **Then** every hop goes through the gateway and succeeds
2. **Given** an agent container, **When** it calls the Billing server directly, **Then** the connection is refused
3. **Given** a call with no or an unknown key, **When** it reaches the gateway, **Then** it is still forwarded and recorded with identity `unknown`

---

### User Story 2 - Every call becomes a trace with the agreed attributes (Priority: P1)

Each MCP and A2A call produces a span with the attributes in `contracts/span-attributes.md`, exported through the OpenTelemetry Collector to Jaeger.

**Why this priority**: Traces are the raw observed data every detector depends on.

**Independent Test**: Run the demo scenario, open Jaeger and confirm the spans carry every required attribute.

**Acceptance Scenarios**:

1. **Given** the demo scenario ran, **When** its trace is opened in Jaeger, **Then** it shows Sales Q&A → Orchestrator → Billing assistant → Billing `read_invoice` in one trace
2. **Given** any span from the run, **When** its attributes are inspected, **Then** all required attributes from the contract are present

---

### User Story 3 - A policy hook is in place (Priority: P2)

The gateway consults OPA for every call. The default policy allows everything; spec 020 adds real rules.

**Why this priority**: Policy feedback (deck slide 5) needs an enforcement point; wiring it early keeps later work small.

**Independent Test**: Swap in a test policy that denies `billing.delete_account` and confirm the call returns 403 and is traced with status `denied`.

**Acceptance Scenarios**:

1. **Given** the default policy, **When** any call is made, **Then** it is allowed
2. **Given** a deny rule for `billing.delete_account`, **When** that action is called, **Then** the gateway returns 403 and the span has `sprawl.status=denied`

---

### Edge Cases

- Collector down: gateway keeps serving traffic; spans are dropped and a warning is logged.
- OPA unavailable: gateway fails open in this project (documented) so demos are not blocked.
- Agent forgets to forward baggage: origin falls back to the caller identity and the gap is logged.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST run agentgateway as a Compose service routing MCP traffic to the seven tool servers and A2A traffic to agents.
- **FR-002**: Tool servers and agents MUST sit on an internal network reachable only by the gateway; agents reach each other and tools only via the gateway.
- **FR-003**: Gateway MUST map bearer keys to agent identities from a config file generated from `.env`; unknown or missing keys MUST be recorded as `unknown`, not rejected.
- **FR-004**: Gateway MUST call OPA for each request with caller identity, origin agent, protocol, target and action; the default policy MUST allow all.
- **FR-005**: Agents MUST be instrumented with the OpenTelemetry SDK and propagate W3C `traceparent` and baggage `sprawl.origin.agent` across A2A and MCP calls.
- **FR-006**: Every call MUST produce a span with the attributes in `contracts/span-attributes.md`.
- **FR-007**: System MUST run an OpenTelemetry Collector receiving OTLP and exporting to Jaeger.
- **FR-008**: System MUST run Jaeger with its UI available at `localhost:16686`.
- **FR-009**: Agent base URLs from spec 004 MUST point at the gateway via configuration only.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% of calls in the demo scenario appear in Jaeger with all required attributes.
- **SC-002**: The full demo chain appears as a single trace.
- **SC-003**: Gateway adds under 50 ms median latency per hop locally.

## Assumptions

- agentgateway (Linux Foundation project) supports MCP and A2A routing and OpenTelemetry tracing.
- Exact native attribute names are confirmed in research and mapped to the contract.
