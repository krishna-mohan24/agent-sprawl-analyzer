# Feature Specification: Thin-slice agents and scenario runner

**Feature Branch**: `004-thin-slice-agents`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Build the first three agents (Sales Q&A, Orchestrator, Billing assistant) with A2A Agent Cards, and a deterministic scenario runner."

**Milestone**: M1 Foundation and thin slice | **Depends on**: 003 | **Estimate**: 8-10 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - A question flows through a delegation chain (Priority: P1)

A user asks Sales Q&A about a customer's invoice. Sales Q&A delegates to the Orchestrator over A2A, the Orchestrator delegates to the Billing assistant, and the Billing assistant calls the Billing MCP server. This is the chain from the deck's demo slide.

**Why this priority**: It produces the first real traffic and is the backbone of the final demo.

**Independent Test**: Run the scenario `sales-invoice-question` in fake mode and confirm the answer contains the invoice total and the call log shows all three hops.

**Acceptance Scenarios**:

1. **Given** all three agents and the Billing server are running, **When** scenario `sales-invoice-question` runs, **Then** the reply contains the seeded invoice amount and three hops are logged in order
2. **Given** fake LLM mode, **When** the same scenario runs twice, **Then** both runs produce identical calls and replies

---

### User Story 2 - Agents describe themselves and identify on every call (Priority: P1)

Each agent serves an A2A Agent Card at `/.well-known/agent-card.json` and sends its identity key on every outgoing MCP or A2A call.

**Why this priority**: Cards are what the scanner reads (declared); identity is what the gateway records (observed).

**Independent Test**: Fetch each card and validate it against the A2A schema; inspect outgoing request headers in a test.

**Acceptance Scenarios**:

1. **Given** Sales Q&A is running, **When** its Agent Card is fetched, **Then** it validates and declares scope access `read-only`
2. **Given** any agent makes a call, **When** the request is inspected, **Then** it carries `Authorization: Bearer <agent key>`

---

### User Story 3 - Scenarios replay deterministically (Priority: P2)

A scenario file defines an entry agent, a user message, a seed and the expected hops. The runner executes scenarios in `fake` mode (scripted model responses, no API key) or `live` mode (Claude).

**Why this priority**: Deterministic replays are required for evals and CI (constitution V).

**Independent Test**: Run `make scenario NAME=sales-invoice-question LLM_MODE=fake` in CI without `ANTHROPIC_API_KEY`.

**Acceptance Scenarios**:

1. **Given** no API key is set, **When** a scenario runs in fake mode, **Then** it completes successfully
2. **Given** live mode without an API key, **When** a scenario starts, **Then** the runner exits with a clear message

---

### Edge Cases

- Downstream agent unavailable: caller returns a graceful error and the scenario records a failed hop.
- Model returns a tool call to a tool not bound to the agent: rejected and logged.
- Scenario references an unknown agent: runner fails validation before starting.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST implement Sales Q&A with LangChain and the Orchestrator and Billing assistant with LangGraph, all using Claude through `langchain-anthropic`.
- **FR-002**: Model names MUST come from `ANTHROPIC_MODEL_AGENT`; nothing hard-coded.
- **FR-003**: Each agent MUST expose an A2A server endpoint and an Agent Card at `/.well-known/agent-card.json`.
- **FR-004**: Agent Cards MUST declare skills, the MCP tools the agent intends to use, the agents it delegates to, and a scope block (`access`, `data_boundary`) using the project's documented A2A extension.
- **FR-005**: Sales Q&A's card MUST declare `access: read-only` (the deck's demo depends on this).
- **FR-006**: Each agent MUST authenticate outgoing calls with its own key (`AGENT_KEY_<SLUG>`) as a bearer token.
- **FR-007**: Tool and agent base URLs MUST be configurable so spec 005 can route them through the gateway without code changes.
- **FR-008**: System MUST provide `LLM_MODE=fake|live`; fake mode uses scripted responses stored with each scenario.
- **FR-009**: System MUST provide a scenario file format (YAML: id, seed, entry_agent, message, scripted_responses, expected_hops) and a runner CLI `python -m lakeshore.runner`.
- **FR-010**: Agents MUST share a small common package for A2A serving, identity and configuration to avoid copy-paste across 18 agents later.

### Key Entities *(include if feature involves data)*

- **Scenario**: A replayable user request with seed, entry agent, scripted model responses and expected hops

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The demo chain scenario passes in fake mode in CI on every PR.
- **SC-002**: Each Agent Card validates against the A2A v1.0 schema.
- **SC-003**: A new agent can be added with under 80 lines of agent-specific code using the common package.

## Assumptions

- A2A protocol v1.0 and the A2A Python SDK are used.
- Agents run as separate Compose services (ports 8201+).
