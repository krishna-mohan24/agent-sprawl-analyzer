# Roadmap and spec index

Each spec is one small pull request into `main`. Specs follow the GitHub Spec Kit layout (`specs/NNN-name/spec.md`, `plan.md`, `tasks.md`) and the rules in `.specify/memory/constitution.md`.

Planning assumes 10-15 hours per week. Build order follows the deck: thin slice end to end first, then deepen.


## M1 Foundation and thin slice (Weeks 1-6)

| Spec | Delivers | Depends on | Estimate |
|---|---|---|---|
| [001 Repository foundation](../specs/001-repo-foundation/spec.md) | Set up the monorepo with six modules, tooling, Docker Compose and CI so every later spec has a working base. | - | 4-6 hours |
| [002 Core data model](../specs/002-core-data-model/spec.md) | Define the shared data model (Owner, Team, Agent, Declared profile, Tool, Observed call, Edge, Finding) that every module reads and writes. | 001 | 6-8 hours |
| [003 Mock MCP tool servers](../specs/003-mock-tool-servers/spec.md) | Build the seven mock MCP tool servers (CRM, Billing, HR system, Ticketing, Data warehouse, Messaging, IAM) with safe and risky actions. | 001, 002 | 6-8 hours |
| [004 Thin-slice agents and scenario runner](../specs/004-thin-slice-agents/spec.md) | Build the first three agents (Sales Q&A, Orchestrator, Billing assistant) with A2A Agent Cards, and a deterministic scenario runner. | 003 | 8-10 hours |
| [005 Agent gateway and tracing](../specs/005-gateway-and-tracing/spec.md) | Put agentgateway in front of all MCP and A2A traffic, with an OPA policy hook, and export every call as OpenTelemetry traces to Jaeger. | 004 | 8-10 hours |
| [006 Trace ingestion](../specs/006-trace-ingestion/spec.md) | Turn gateway spans into ObservedCall rows and derived Edges in Postgres. | 002, 005 | 6-8 hours |
| [007 Config scanner](../specs/007-config-scanner/spec.md) | Scan repositories for Agent Cards, MCP configs and LangChain/LangGraph code to record what each agent claims. | 002, 004 | 6-8 hours |
| [008 Discovery analyzer and detector framework](../specs/008-discovery-analyzer/spec.md) | Find shadow agents, shared credentials and dormant agents, and establish the shared detector framework all analyzers use. | 006, 007 | 6-8 hours |
| [009 Read API for the UI](../specs/009-core-api/spec.md) | Expose agents, findings and the graph through a read-only HTTP API for the UI. | 008 | 5-6 hours |
| [010 UI shell: agents and findings](../specs/010-ui-shell/spec.md) | Build the basic web view that completes the thin slice: an agents page and a findings page. | 009 | 6-8 hours |

## M2 Synthetic company and evals (Weeks 7-10)

| Spec | Delivers | Depends on | Estimate |
|---|---|---|---|
| [011 Full agent roster and HR feed](../specs/011-full-agent-roster/spec.md) | Build all 18 agents of Lakeshore Supply Co. as a clean baseline with accurate cards, plus the HR feed for owners and teams. | 010 | 10-12 hours |
| [012 Planted problems and answer key](../specs/012-planted-problems/spec.md) | Plant the ten problems from the deck on top of the clean baseline, add the false-positive traps, and write the answer key (ground_truth.yaml). | 011 | 8-10 hours |
| [013 Eval harness](../specs/013-eval-harness/spec.md) | Score every detector against the answer key: precision, recall, results by difficulty, traps as false positives, plus cost and latency. | 012 | 6-8 hours |
| [014 LLM-driven traffic generator](../specs/014-llm-traffic-generator/spec.md) | Generate realistic, randomised requests across agents in live mode with Claude, with budget guardrails, and record runs for deterministic replay. | 012 | 5-6 hours |

## M3 Analyzers (Weeks 11-14)

| Spec | Delivers | Depends on | Estimate |
|---|---|---|---|
| [015 Ownership rules](../specs/015-ownership-rules/spec.md) | Detect orphaned agents, ownerless agents, missing backup owners and (optionally) owner overload, naming the accountable team. | 013 | 4-5 hours |
| [016 Delegation graph and hidden reach](../specs/016-delegation-graph/spec.md) | Follow observed call chains to compute each agent's real effective access and flag agents that can reach risky actions their claims don't allow. | 013 | 8-10 hours |
| [017 Drift detection: rules](../specs/017-drift-rules/spec.md) | Flag observed tools and actions that fall outside an agent's declared claim, using deterministic rules. | 013 | 5-6 hours |
| [018 Drift detection: LLM judge](../specs/018-drift-llm-judge/spec.md) | Use a Claude judge to catch semantic drift the rules cannot see, with structured output, cost controls and evals against the rules-only baseline. | 017 | 8-10 hours |
| [019 Reuse: duplicate and rebuilt capability detection](../specs/019-reuse-detector/spec.md) | Spot duplicate agents and rebuilt capabilities, and warn teams before they build an agent that already exists. | 013 | 8-10 hours |

## M4 Policy, UI and release (Weeks 15-18)

| Spec | Delivers | Depends on | Estimate |
|---|---|---|---|
| [020 Policy feedback to the gateway](../specs/020-policy-feedback/spec.md) | Turn high-severity findings into suggested OPA rules that a person approves and the gateway enforces. | 016, 017 | 6-8 hours |
| [021 UI: delegation graph view](../specs/021-ui-delegation-graph/spec.md) | An interactive graph of agents, tools and delegation, highlighting risky paths, with a declared-versus-observed panel per agent. | 016 | 8-10 hours |
| [022 UI: findings workflow, alerts and eval results](../specs/022-ui-findings-and-alerts/spec.md) | Let people acknowledge and resolve findings, approve policy suggestions, receive alerts, and see the latest eval results. | 020, 021 | 6-8 hours |
| [023 Demo, write-up and open benchmark](../specs/023-demo-and-benchmark-release/spec.md) | One-command demo of the deck's story, a write-up draft with real eval numbers, and the synthetic company packaged as an open benchmark. | 022 | 6-8 hours |

## Checkpoints

- **After 010**: thin slice works end to end (3 agents → gateway → store → discovery → basic view).
- **After 013**: every detector is scored against the answer key in CI.
- **After 019**: all four capabilities (discover, map, detect drift, reuse) are measured.
- **After 023**: one-command demo, write-up with real numbers, open benchmark.

## Planted problem → spec coverage

| Problem | Detector spec |
|---|---|
| P01 Shadow agent, P02 Shadow script | 008 Discovery |
| P03 Hidden reach, P04 Privilege escalation | 016 Delegation graph |
| P05 False scope claim, P06 Data leak risk | 017 Drift rules |
| P07 Subtle drift | 018 Drift LLM judge |
| P08 Duplicate, P09 Rebuilt capability | 019 Reuse |
| P10 Orphaned owner | 015 Ownership rules |
