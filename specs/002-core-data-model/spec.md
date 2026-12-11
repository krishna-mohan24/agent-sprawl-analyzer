# Feature Specification: Core data model

**Feature Branch**: `002-core-data-model`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Define the shared data model (Owner, Team, Agent, Declared profile, Tool, Observed call, Edge, Finding) that every module reads and writes."

**Milestone**: M1 Foundation and thin slice | **Depends on**: 001 | **Estimate**: 6-8 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Store and query every entity (Priority: P1)

Any module can create, read and list the eight entities from the data model diagram using one shared Python package (`sprawl_core`).

**Why this priority**: Every module talks through this model (constitution II); nothing else can start until it exists.

**Independent Test**: Run the repository tests: each entity is created, read back and listed against a real Postgres database.

**Acceptance Scenarios**:

1. **Given** an empty database after `alembic upgrade head`, **When** a test creates an Owner, Team, Agent, Tool, DeclaredProfile, ObservedCall, Edge and Finding, **Then** each record reads back with identical values
2. **Given** a migrated database, **When** `alembic downgrade base` runs, **Then** all tables are removed without error

---

### User Story 2 - Keep claims and traffic separate by design (Priority: P1)

Declared profiles and observed calls live in separate tables; an observed call from an unknown caller is still stored, and a declared profile change creates a new version instead of overwriting.

**Why this priority**: This is the project's core principle (constitution I); getting it wrong breaks every detector.

**Independent Test**: Store a call whose caller has no Agent record and confirm it persists with `caller_agent_id` empty; store two versions of a profile and confirm both remain.

**Acceptance Scenarios**:

1. **Given** no Agent named `ghost`, **When** an ObservedCall with caller_identity `ghost` is stored, **Then** the row is saved with `caller_agent_id` null
2. **Given** a DeclaredProfile version 1, **When** a changed profile for the same agent and source is saved, **Then** version 2 is current and version 1 gets `valid_to` set

---

### User Story 3 - Publish the model as a contract (Priority: P2)

The model is exported as Pydantic schemas and JSON Schema files so the API, UI and benchmark users share one definition.

**Why this priority**: Other modules and outside benchmark users need a stable, documented format.

**Independent Test**: Run `uv run python -m sprawl_core.export_schemas` and validate a sample Finding JSON against the generated schema.

**Acceptance Scenarios**:

1. **Given** the schemas are exported, **When** a Finding with an unknown type is validated, **Then** validation fails naming the field

---

### Edge Cases

- Agent deleted while calls reference it: agents are never hard-deleted; status changes instead.
- Two scanners report the same agent from different sources: one DeclaredProfile per (agent, source), both kept.
- Arguments larger than 8 KB: truncated and marked `_truncated: true`.
- Same finding detected twice: `fingerprint` unique constraint updates `last_detected_at` instead of inserting.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST provide SQLAlchemy 2.x models and an Alembic migration for every entity and enum listed in `data-model.md`.
- **FR-002**: Declared records (DeclaredProfile) and observed records (ObservedCall, Edge) MUST be separate tables with no column copied between them.
- **FR-003**: ObservedCall MUST store `caller_identity` as raw text and allow `caller_agent_id` to be null.
- **FR-004**: Saving a changed DeclaredProfile MUST create a new version and close the previous one (`valid_to`), never overwrite it.
- **FR-005**: Agent MUST reference a primary and an optional backup Owner; Owner MUST carry `status` and `departed_at`.
- **FR-006**: Tool MUST be unique on (server, action) and carry a risk level.
- **FR-007**: Finding MUST carry type, severity, detector, confidence, agent ids, evidence references, accountable owner/team and a unique fingerprint.
- **FR-008**: Package MUST expose repository functions (`upsert_*`, `get_*`, `list_*`) so other modules never write raw SQL to these tables.
- **FR-009**: Package MUST provide a `get_session()` helper configured from `DATABASE_URL`.
- **FR-010**: Package MUST export Pydantic v2 schemas and JSON Schema files to `core/schemas/`.

### Key Entities *(include if feature involves data)*

- **Owner**: A person accountable for agents; active, departed or on leave; belongs to a Team
- **Team**: Group that is the fallback accountable party when an owner leaves
- **Agent**: Any workload that makes MCP or A2A calls; registered, shadow or dormant
- **DeclaredProfile**: What an agent claims: tools, delegates, scope, description; versioned
- **Tool**: One action on one MCP server, with a risk level
- **ObservedCall**: One MCP or A2A call seen at the gateway
- **Edge**: Aggregated who-calls-whom relation derived from observed calls
- **Finding**: A detected problem with evidence from declared and/or observed records

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% of entities round-trip through create/read tests against Postgres.
- **SC-002**: Migration upgrade and downgrade both succeed in CI.
- **SC-003**: No module other than `core` defines tables (checked by a test that scans for `DeclarativeBase` subclasses).

## Assumptions

- Postgres 16 from spec 001 is available.
- UUIDs are used as primary keys except Owner, which uses the HR `owner_id`.
