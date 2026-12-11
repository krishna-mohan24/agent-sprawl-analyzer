# Data Model: Core data model

Declared records (claims) and observed records (traffic) are separate tables. Findings reference both.

## Enums

- **AgentStatus**: `registered` (has a declared profile), `shadow` (seen in traffic only), `dormant` (declared, never seen)
- **OwnerStatus**: `active`, `departed`, `on_leave`
- **DeclaredSource**: `agent_card`, `mcp_config`, `code`
- **Protocol**: `mcp`, `a2a`
- **RiskLevel**: `safe`, `risky`
- **CallStatus**: `ok`, `error`, `denied`
- **EdgeKind**: `delegates` (agent → agent), `uses` (agent → tool)
- **FindingType**: `shadow_agent`, `shared_credential`, `dormant_agent`, `orphaned_agent`, `ownerless_agent`, `no_backup_owner`, `owner_overload`, `hidden_reach`, `undeclared_tool`, `scope_violation`, `semantic_drift`, `duplicate_agent`, `rebuilt_capability`
- **Severity**: `info`, `low`, `medium`, `high`, `critical`
- **FindingStatus**: `open`, `acknowledged`, `resolved`

## Core records (gray)

| Entity | Fields |
|---|---|
| Team | id, name, slug |
| Owner | owner_id, name, email, team_id → Team, status, departed_at (nullable), source (`hr_sync`/`manual`) |
| Agent | id, name, slug, team_id → Team, framework (`langchain`/`langgraph`/`script`/`unknown`), primary_owner_id → Owner (nullable), backup_owner_id → Owner (nullable), gateway_identity (unique, nullable), status, first_seen_at, created_at |
| Tool | id, server, action, risk_level, description; unique (server, action) |

## Declared records (purple)

| Entity | Fields |
|---|---|
| DeclaredProfile | id, agent_id → Agent, source, version (int, increments on change), content_hash, description, declared_tools (list of `server.action`), declared_delegates (list of agent slugs), scope_access (`read-only`/`read-write`/null), scope_data_boundary (`internal`/`external`/null), raw (JSONB original document), source_path, valid_from, valid_to (nullable; null = current) |

## Observed records (teal)

| Entity | Fields |
|---|---|
| ObservedCall | id, trace_id, span_id (unique), parent_span_id, parent_call_id → ObservedCall (nullable), caller_identity (raw string, always stored), caller_agent_id → Agent (nullable when unknown), workload_fingerprint, origin_agent_id → Agent (nullable; first agent in the chain), protocol, target_tool_id → Tool (nullable), target_agent_id → Agent (nullable), arguments (JSONB, capped 8 KB), status, started_at, latency_ms |
| Edge | id, source_agent_id → Agent, kind, target_agent_id (nullable), target_tool_id (nullable), call_count, first_seen_at, last_seen_at; unique (source, kind, target) |

Edges are derived only from ObservedCall rows.

## Findings

| Entity | Fields |
|---|---|
| Finding | id, type, severity, detector, confidence (0..1), title, summary, agent_ids (array), evidence (JSONB: `{observed_call_ids:[], declared_profile_ids:[], path:[], notes}`), accountable_owner_id (nullable), accountable_team_id (nullable), fingerprint (unique; dedupe key), status, first_detected_at, last_detected_at |
| PolicySuggestion (added in spec 020) | id, finding_id → Finding, rego, test_rego, status (`suggested`/`approved`/`rejected`), created_at, decided_at |
