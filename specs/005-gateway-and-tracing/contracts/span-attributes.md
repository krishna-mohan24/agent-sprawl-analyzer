# Contract: Span attributes

Every MCP or A2A call that passes the gateway MUST produce a span carrying these attributes (set by the gateway where it supports them, otherwise by agent instrumentation). The ingestion service (spec 006) relies on this contract only.

| Attribute | Example | Required | Meaning |
|---|---|---|---|
| `sprawl.caller.identity` | `sales-qa` | yes | Identity the gateway authenticated from the bearer key; `unknown` if none |
| `sprawl.caller.workload` | `lakeshore-sales-qa-1` | yes | Workload fingerprint (container name or user agent) |
| `sprawl.origin.agent` | `sales-qa` | yes | First agent in the chain, from W3C baggage |
| `sprawl.protocol` | `mcp` / `a2a` | yes | Protocol of the call |
| `sprawl.target.server` | `billing` | mcp only | MCP server name |
| `sprawl.target.action` | `delete_account` | mcp only | MCP tool name |
| `sprawl.target.agent` | `orchestrator` | a2a only | Target agent slug |
| `sprawl.arguments` | JSON string | yes | Call arguments (synthetic data only) |
| `sprawl.status` | `ok` / `error` / `denied` | yes | Outcome |

Trace context: W3C `traceparent` is propagated across every hop so a full delegation chain is one trace. Baggage key `sprawl.origin.agent` is set by the entry agent and forwarded unchanged.
