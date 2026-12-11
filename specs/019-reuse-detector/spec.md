# Feature Specification: Reuse: duplicate and rebuilt capability detection

**Feature Branch**: `019-reuse-detector`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "Spot duplicate agents and rebuilt capabilities, and warn teams before they build an agent that already exists."

**Milestone**: M3 Analyzers | **Depends on**: 013 | **Estimate**: 8-10 hours

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Duplicates among existing agents (Priority: P1)

Candidate pairs are found from two signals, similarity of declared descriptions and skills (local embeddings) and overlap of observed tool usage, and a Claude check confirms each candidate. It flags Billing assistant and Refund agent (P08) but not Ticket triage and Escalation router (trap T01).

**Why this priority**: 'Does this already exist?' is one of the deck's five questions.

**Independent Test**: Run analyze on pack v1 in fake mode: one duplicate finding for P08, none for T01.

**Acceptance Scenarios**:

1. **Given** pack v1, **When** reuse runs, **Then** a `duplicate_agent` finding links Billing assistant and Refund agent
2. **Given** Ticket triage and Escalation router, **When** reuse runs, **Then** no duplicate finding is raised

---

### User Story 2 - Rebuilt capabilities (Priority: P1)

When an agent's observed tool usage covers another agent's whole capability while never delegating to it, emit `rebuilt_capability` (P09: Quote builder re-implements Customer lookup).

**Why this priority**: Rebuilding inside another agent is the quietest form of duplication.

**Independent Test**: Run analyze on pack v1: a rebuilt-capability finding for Quote builder and Customer lookup.

**Acceptance Scenarios**:

1. **Given** Quote builder calls CRM read_customer itself, **When** reuse runs, **Then** a finding names Customer lookup as the existing capability and its owner

---

### User Story 3 - Check before you build (Priority: P2)

`sprawl reuse check --card path/to/new-card.json` (and a GitHub Action) compares a proposed agent with existing ones and lists the top overlaps with owners.

**Why this priority**: Prevents duplicates at PR time, the 'warn when a new agent overlaps' capability from the deck.

**Independent Test**: Run the check with a card that describes refunds; Refund agent and Billing assistant are listed.

**Acceptance Scenarios**:

1. **Given** a new card describing refund handling, **When** the check runs, **Then** existing overlapping agents and owners are listed with scores
2. **Given** a PR adding that card, **When** the GitHub Action runs, **Then** it posts a warning annotation (does not block)

---

### Edge Cases

- Agent with no traffic yet: only the declared signal is used.
- Embedding model unavailable offline: cached embeddings are committed for the synthetic company.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Detector `reuse` MUST compute declared similarity with a local sentence-transformers embedding model (no extra LLM provider) and observed similarity as Jaccard overlap of used tools.
- **FR-002**: Candidate pairs above `REUSE_CANDIDATE_THRESHOLD` MUST be confirmed by a Claude check with structured output (same, overlapping, different) and fake-mode cassettes.
- **FR-003**: MUST emit `duplicate_agent` (medium) for confirmed pairs and `rebuilt_capability` (medium) when agent A's observed tools include all of agent B's tools and A never delegates to B.
- **FR-004**: MUST provide CLI `reuse check --card <path>` returning the top 5 overlaps with owners and scores.
- **FR-005**: MUST provide a GitHub Action workflow that runs the check for changed Agent Cards and annotates the PR.
- **FR-006**: Eval report MUST show embeddings-only versus embeddings+Claude results.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Eval recall 2/2 for P08 and P09; trap T01 not violated.
- **SC-002**: Check-before-build returns results in under 3 seconds.

## Assumptions

- Embeddings use a small local model (for example all-MiniLM-L6-v2); this keeps 'Claude only' for LLM calls.
