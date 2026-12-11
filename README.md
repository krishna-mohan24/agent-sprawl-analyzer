# Agent Sprawl Analyzer

**Registries record what AI agents claim. This project checks those claims against what agents actually do.**

Enterprises are deploying AI agents faster than they can track them. Agent registries and Agent Cards describe what each agent *says* it does, but nothing confirms that the description is true. Agent Sprawl Analyzer compares an agent's **declared** profile (Agent Cards, MCP configs, code, owner records) with its **observed** behaviour (real traffic through a gateway). Organisations can then answer four questions:

| Capability | Question it answers |
|---|---|
| **Discover** | Which agents are running, including ones nobody registered? |
| **Map** | What can each agent actually reach, directly or by delegating to other agents? |
| **Detect drift** | Where does an agent's behaviour go beyond what it claims? |
| **Reuse** | Is a team about to build an agent that already exists? |

> **Status: early build.** The repository foundation (spec 001) is in place. Features land spec by spec (see [Roadmap](#roadmap)).

---

## Quickstart

**You need:** Docker (running), [uv](https://docs.astral.sh/uv/), Node 20+ and [pnpm](https://pnpm.io).

```bash
git clone https://github.com/krishna-mohan24/agent-sprawl-analyzer.git
cd agent-sprawl-analyzer
cp .env.example .env   # local settings; change POSTGRES_PORT if 5432 is taken
make up                # start Postgres and wait until it is healthy
make test              # run pytest and vitest (installs dependencies on first run)
```

| Command | What it does |
|---|---|
| `make up` | Start Postgres and wait until it is healthy |
| `make down` | Stop containers and keep the data |
| `make clean` | Stop containers and **delete** the database volume |
| `make test` | Run pytest across all Python packages, then vitest for the web UI |
| `make lint` | Run ruff, ruff format --check, mypy (strict for `core`) and eslint |
| `make fmt` | Format Python and auto-fix eslint issues |

To run the web UI in dev mode, use `pnpm -C ui/web dev`. Optionally, run `uv run pre-commit install` to check formatting on every commit.

---

## How it works

```
 Agents (LangGraph, A2A)          Repos (Agent Cards, MCP configs, code)
          │                                     │
          ▼                                     ▼
   agentgateway + OPA ──OTel──▶  Trace ingestion     Config scanner
          │                          │ (observed)        │ (declared)
          ▼                          ▼                   ▼
   Mock MCP tool servers         ┌──────── Postgres (core data model) ────────┐
                                 │  Declared and observed are stored apart;    │
                                 │  findings are the only place they meet      │
                                 └──────────────────┬──────────────────────────┘
                                                    ▼
                    Analyzers: discovery · ownership · delegation graph ·
                               drift (rules + LLM judge) · reuse
                                                    │
                       ┌────────────────────────────┼─────────────────────┐
                       ▼                            ▼                     ▼
                Findings + UI            Suggested OPA policies     Eval harness
                                         (approved by a person,     (scored against
                                          enforced by the gateway)  the answer key)
```

1. **Collect.** All MCP and A2A traffic passes through [agentgateway](https://agentgateway.dev), which exports every call as an OpenTelemetry span. A scanner reads repositories to record what each agent claims.
2. **Store.** Spans become `ObservedCall` rows and derived `Edge`s. Claims become `DeclaredProfile` rows. The two are never merged.
3. **Analyze.** Detectors compare the declared and observed data and emit `Finding`s, each linked to the evidence behind it.
4. **Act.** High-severity findings turn into suggested OPA rules. Once a person approves a rule, the gateway enforces it.
5. **Measure.** Every detector is scored for precision and recall against a synthetic company with known, planted problems.

## The synthetic company: Lakeshore Supply Co.

To measure the detectors, the project builds a fictional company with **18 agents**, **7 mock MCP tool servers** (CRM, Billing, HR, Ticketing, Data warehouse, Messaging, IAM) and an HR feed of owners and teams. On top of a clean baseline we plant ten problems and add false-positive traps, then record everything in an answer key (`ground_truth.yaml`).

| Planted problem | Caught by |
|---|---|
| P01 Shadow agent, P02 Shadow script | Discovery |
| P03 Hidden reach, P04 Privilege escalation | Delegation graph |
| P05 False scope claim, P06 Data leak risk | Drift rules |
| P07 Subtle drift | Drift LLM judge |
| P08 Duplicate, P09 Rebuilt capability | Reuse |
| P10 Orphaned owner | Ownership rules |

All companies, people and records are synthetic. The finished company will be published as an open benchmark (spec 023).

## Design principles

The full rules are in the [constitution](.specify/memory/constitution.md). The short version:

- **Declared and observed stay separate.** Findings are the only place the two meet, and every finding cites its evidence.
- **Measured, not claimed.** Every detector reports precision and recall, split by difficulty and including traps. Every LLM feature also records cost and latency.
- **Rules before LLMs.** Ownership, shadow agents, delegation paths and undeclared tools are handled with plain queries and graph traversal. Claude is used only where judgment is needed, such as semantic drift or confirming duplicates, and always returns structured output.
- **Deterministic by default.** Scenarios use fixed seeds, and every LLM component has a `fake` mode, so CI runs without an API key.
- **Thin slice first.** The system works end to end before any one layer gets sophisticated.

## Tech stack

| Layer | Choice |
|---|---|
| Backend | Python 3.12, `uv` workspaces, FastAPI, SQLAlchemy 2 + Alembic, Pydantic v2, Typer |
| Agents | LangChain / LangGraph with Claude (`langchain-anthropic`) |
| Protocols | MCP (tools), A2A with Agent Cards (agent-to-agent) |
| Traffic and policy | agentgateway, OPA (Rego) |
| Telemetry | OpenTelemetry SDK and Collector, Jaeger |
| Storage | PostgreSQL 16 (recursive SQL for the delegation graph, no graph DB) |
| UI | React + TypeScript + Vite, Cytoscape.js, TanStack Query, pnpm |
| Runtime | Docker Compose on a single machine |

The monorepo has six modules: `synthetic-company`, `collectors`, `core`, `analyzers`, `evals` and `ui`. They exchange data only through the shared data model in `core`.

## Roadmap

There are 23 specs across four milestones. Each spec becomes one pull request. The full index, with dependencies and estimates, is in [docs/roadmap.md](docs/roadmap.md).

| Milestone | Specs | Outcome |
|---|---|---|
| **M1** Foundation and thin slice | 001–010 | 3 agents → gateway → store → discovery → basic UI, working end to end |
| **M2** Synthetic company and evals | 011–014 | All 18 agents, planted problems, answer key, and an eval harness in CI |
| **M3** Analyzers | 015–019 | Ownership, delegation graph, drift (rules + LLM judge), reuse |
| **M4** Policy, UI and release | 020–023 | Policy feedback, graph UI, findings workflow, one-command demo, open benchmark |

## Repository layout

```
.
├── core/                 # sprawl_core: shared data model; the only package others import
├── collectors/           # sprawl_collectors: trace ingestion and config scanning
├── analyzers/            # sprawl_analyzers: detectors that emit findings
├── evals/                # sprawl_evals: scores detectors against the answer key
├── synthetic-company/    # lakeshore: Lakeshore Supply Co. agents, tools, scenarios
├── ui/
│   ├── api/              # sprawl_api: read API for the web UI
│   └── web/              # React + TypeScript + Vite app
├── docs/                 # Project deck and roadmap
├── specs/NNN-name/       # One folder per spec: spec.md, plan.md, tasks.md
├── .specify/             # Constitution and Spec Kit templates
├── pyproject.toml        # uv workspace root and shared ruff/mypy/pytest config
├── docker-compose.yml    # Local stack (Postgres 16 for now)
├── Makefile              # up, down, clean, test, lint, fmt
└── .env.example          # Every environment variable, documented
```

Each Python module is a uv workspace member with a `src/` layout and its own `tests/`.

## Contributing

1. Pick the lowest-numbered spec whose dependencies are merged.
2. Create a branch named after the spec folder, for example `001-repo-foundation`.
3. Work through `tasks.md`, ticking boxes as you go. Detectors are test-first: write the failing test from the answer key before the implementation.
4. Open a PR. The spec's acceptance scenarios are the review checklist. CI must pass `make lint`, `make test` and `make eval` (fake mode).

Specs follow the [GitHub Spec Kit](https://github.com/github/spec-kit) layout and read fine in any Markdown viewer.

## License

[MIT](LICENSE)
