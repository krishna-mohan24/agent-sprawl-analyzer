# Contract: ground_truth.yaml

```yaml
version: 1
problem_pack: v1
problems:
  - id: P01
    title: Shadow agent
    type: shadow_agent            # one of the FindingType enum values
    agents: [data-export-agent]   # key agents; a finding must involve at least one
    detector: discovery
    difficulty: easy              # easy | medium | hard
    evidence_hint: No Agent Card; calls export_data
traps:
  - id: T01
    title: Similar names, different jobs
    must_not_flag:
      type: duplicate_agent
      agents: [ticket-triage, escalation-router]
```

Matching rule (used by spec 013): a finding matches a problem when `finding.type == problem.type` and the finding's agents intersect `problem.agents`. A finding that matches a trap is a false positive. Any other finding of low severity or above is also a false positive.
