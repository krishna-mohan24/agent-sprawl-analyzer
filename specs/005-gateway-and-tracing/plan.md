# Implementation Plan: Agent gateway and tracing

**Branch**: `005-gateway-and-tracing` | **Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

Add agentgateway, OPA, OpenTelemetry Collector and Jaeger to Compose; route all traffic through the gateway; instrument agents so each call yields a span matching the span-attribute contract.

## Technical Context

**Language/Version**: Python 3.12 (backend), TypeScript 5 (UI)

**Primary Dependencies**: agentgateway, Open Policy Agent, OpenTelemetry SDK + Collector (contrib), Jaeger all-in-one

**Storage**: PostgreSQL 16

**Testing**: pytest (Python), vitest (TypeScript)

**Target Platform**: Linux containers via Docker Compose on a single machine

**Project Type**: Monorepo: web service + CLIs + web UI

**Performance Goals**: Sized for the synthetic company (18 agents); must stay usable at 100 agents

**Constraints**: Runs offline in fake-LLM mode; no real personal data

**Scale/Scope**: 18 agents, 7 tool servers, 5 teams

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Status | How this plan complies |
|---|---|---|
| I. Declared and observed stay separate | PASS | Produces observed data only |
| II. Modules talk through the core data model | PASS | Publishes `contracts/span-attributes.md` as the only interface to ingestion |
| III. Thin slice first | PASS | Keeps `make up` and the thin-slice demo working |
| IV. Measured, not claimed | PASS | Not a detector; no scoring required |
| V. Deterministic by default | PASS | No live LLM dependency in tests |
| VI. Rules before LLMs | PASS | No LLM used |
| VII. Small, reviewable PR | PASS | Single PR, reviewable in under an hour |

## Phase 0: Research

Resolve these before implementation and record answers in `research.md` in this folder:

- **R1**: Confirm agentgateway's configuration for MCP (streamable HTTP) and A2A backends, and how it authenticates bearer keys into an identity.
- **R2**: Confirm which span attributes agentgateway emits natively and which must come from agent instrumentation.
- **R3**: Confirm how agentgateway calls OPA (external authorization) and what input document OPA receives.
- **R4**: Choose a workload fingerprint source (container name via Docker labels, or a `User-Agent` set per workload).

## Design

### Networks

`edge` network: gateway, collector, Jaeger, UI. `internal` network: gateway, agents, tool servers. Agents call `http://gateway:<port>/...` for every target.

### Identity

`collectors/gateway/identities.yaml` maps key → identity, rendered from `.env` by `make gateway-config`.

### Policy

`collectors/gateway/policies/main.rego` with `default allow := true`. Policy bundle mounted read-only into OPA.

### Instrumentation

`lakeshore/agentkit/telemetry.py` sets up the OTel SDK, httpx instrumentation, baggage propagation and adds `sprawl.*` attributes where the gateway does not.

## Project Structure

### Documentation (this feature)

```text
specs/005-gateway-and-tracing/
├── spec.md
├── plan.md
├── research.md          # created during Phase 0
├── tasks.md
└── contracts/span-attributes.md
```

### Source Code (repository root)

```text
collectors/
├── gateway/
│   ├── config.yaml
│   ├── identities.yaml.tmpl
│   └── policies/main.rego
└── otel/collector.yaml
synthetic-company/src/lakeshore/agentkit/telemetry.py
docker-compose.yml   (gateway, opa, otel-collector, jaeger; edge and internal networks)
```

**Structure Decision**: Gateway and collector configuration belong to `collectors`; agent-side instrumentation lives in the agent kit.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations.
