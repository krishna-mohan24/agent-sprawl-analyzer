# Feature Specification: Config scanner

**Feature Branch**: `007-config-scanner`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Scan repositories for Agent Cards, MCP configs and LangChain/LangGraph code to record what each agent claims."

**Milestone**: M1 Foundation and thin slice | **Depends on**: 002, 004 | **Estimate**: 6-8 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Agent Cards become declared profiles (Priority: P1)

`sprawl scan --path synthetic-company/` finds Agent Card files, creates or updates Agent records and stores a DeclaredProfile (source `agent_card`) with tools, delegates and scope.

**Why this priority**: Declared data is half of the thesis; without it nothing can be compared.

**Independent Test**: Scan the synthetic company and confirm three agents with declared profiles; Sales Q&A shows scope `read-only`.

**Acceptance Scenarios**:

1. **Given** three agents with cards, **When** the scanner runs, **Then** three Agent rows and three DeclaredProfiles exist
2. **Given** the scanner already ran, **When** it runs again with no changes, **Then** no new profile versions are created

---

### User Story 2 - Code and MCP configs are recognised too (Priority: P2)

The scanner also reads MCP client configs and fingerprints Python code that builds LangChain or LangGraph agents, recording declared tools from code (source `code`) even when there is no card.

**Why this priority**: Agents without cards still declare intent in code; this widens what counts as declared.

**Independent Test**: Add a folder with a LangGraph agent and no card; scan and confirm an Agent with a `code` profile and framework `langgraph`.

**Acceptance Scenarios**:

1. **Given** a LangGraph agent without a card, **When** the scanner runs, **Then** an Agent with framework `langgraph` and a `code` profile is recorded

---

### User Story 3 - Changes create new versions (Priority: P3)

When a card changes (for example a new tool is declared), the scanner stores a new profile version so later detectors compare calls against the claim that was valid at the time.

**Why this priority**: Prevents false drift findings when an agent legitimately changes and updates its card (a planted trap).

**Independent Test**: Edit a card, rescan, and confirm version 2 is current with the old version closed.

**Acceptance Scenarios**:

1. **Given** Support Q&A's card adds a tool, **When** the scanner runs, **Then** a new version is created and the previous one has `valid_to` set

---

### Edge Cases

- Malformed card JSON: reported in the scan summary and skipped.
- Card declares an unknown tool: stored as declared; a warning lists it.
- Same agent found by card and code: both profiles kept under one Agent (matched by slug).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST provide CLI `python -m sprawl_collectors.scanner scan --path <dir>`.
- **FR-002**: Scanner MUST parse A2A Agent Cards (v1.0 and v0.3) and the project scope extension into DeclaredProfile fields.
- **FR-003**: Scanner MUST parse MCP client configs (`mcp.json`, `.mcp.json`) into declared tool servers.
- **FR-004**: Scanner MUST fingerprint Python files using AST analysis for LangChain and LangGraph agent construction and bound MCP tools.
- **FR-005**: Scanner MUST read an `OWNERS.yaml` file next to an agent (primary, backup owner ids) when present.
- **FR-006**: Scanner MUST set Agent.gateway_identity from the card's identity field so ingestion can link calls.
- **FR-007**: Scanner MUST write only declared records and Agent/Owner links, through `sprawl_core` repositories.
- **FR-008**: Scanner MUST print a summary (agents found, profiles created/unchanged/versioned, errors).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: All three thin-slice agents are recorded correctly from their cards.
- **SC-002**: A rescan with no changes creates zero new versions.
- **SC-003**: Scanning 100 agent folders completes in under 10 seconds.

## Assumptions

- Agent folders follow the layout from spec 004.
- Owner records may not exist yet; links are completed when the HR feed lands (spec 011).
