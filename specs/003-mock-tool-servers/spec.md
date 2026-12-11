# Feature Specification: Mock MCP tool servers

**Feature Branch**: `003-mock-tool-servers`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Build the seven mock MCP tool servers (CRM, Billing, HR system, Ticketing, Data warehouse, Messaging, IAM) with safe and risky actions."

**Milestone**: M1 Foundation and thin slice | **Depends on**: 001, 002 | **Estimate**: 6-8 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Agents can call seven mock tool servers (Priority: P1)

Each server exposes its actions over MCP (streamable HTTP) and returns believable synthetic data from a fixed seed. Risky actions return success and log what they would have done, but change nothing real.

**Why this priority**: Agents need tools to call before any traffic exists to observe.

**Independent Test**: Start the servers with Docker Compose and call every action with an MCP client test; each returns a valid response.

**Acceptance Scenarios**:

1. **Given** the Billing server is running, **When** an MCP client calls `read_invoice` with a seeded invoice id, **Then** the invoice is returned
2. **Given** the Billing server is running, **When** an MCP client calls `delete_account`, **Then** the server returns success, logs the call and the seeded data still exists after restart

---

### User Story 2 - Tool catalog seeds the Tool table (Priority: P2)

One catalog file lists every server, action, description and risk level; a seed command loads it into the Tool table.

**Why this priority**: Detectors need to know which actions are risky; the catalog is the single source of truth.

**Independent Test**: Run `make seed-tools` and query the Tool table: 19 rows with correct risk levels.

**Acceptance Scenarios**:

1. **Given** an empty Tool table, **When** `make seed-tools` runs twice, **Then** exactly one row exists per (server, action)

---

### Edge Cases

- Unknown action name: MCP error returned, no crash.
- Unknown record id: tool returns a not-found error result.
- Server restarted: data is identical because it is regenerated from the seed.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST provide seven MCP servers with these actions. CRM: `read_customer` (safe), `update_customer` (risky), `delete_customer` (risky). Billing: `read_invoice` (safe), `issue_refund` (risky), `delete_account` (risky). HR system: `read_own_record` (safe), `read_all_employees` (risky), `edit_payroll` (risky). Ticketing: `read_ticket` (safe), `comment_ticket` (safe), `close_ticket` (risky). Data warehouse: `run_query` (safe), `export_data` (risky). Messaging: `post_internal` (safe), `send_external_email` (risky). IAM: `view_access` (safe), `grant_admin` (risky).
- **FR-002**: Each server MUST be built with the official `mcp` Python SDK (FastMCP) over streamable HTTP and run as its own Compose service.
- **FR-003**: Each server MUST generate synthetic data from a fixed seed (`SEED`, default 42); no real personal data.
- **FR-004**: Risky actions MUST NOT mutate shared state; they MUST return a success result and write a structured log line.
- **FR-005**: `HR system` data MUST include each employee's team so scope drift (reading outside your team) is observable later.
- **FR-006**: System MUST provide `synthetic-company/tools/catalog.yaml` listing server, action, description and risk level for all 19 actions.
- **FR-007**: System MUST provide `make seed-tools` that idempotently loads the catalog into the Tool table via `sprawl_core` repositories.
- **FR-008**: Servers MUST NOT authenticate callers (the gateway does this in spec 005).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: All 19 actions pass an MCP client contract test.
- **SC-002**: Each server starts in under 5 seconds.
- **SC-003**: Seeded data is byte-identical across restarts with the same seed.

## Assumptions

- Ports 8101-8107 are free.
- Servers are only reachable inside the Compose network once spec 005 lands.
