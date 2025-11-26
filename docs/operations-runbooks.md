# Operations & Runbooks

Runbook Template:

1. Symptom
2. Detection (alerts, logs, metrics)
3. Diagnostic Steps
4. Mitigation/Workaround
5. Resolution
6. Postmortem link

Common Scenarios:

- High Latency
  - Check service CPU/memory
  - Inspect DB connection pool saturation
  - Review recent deploy
- Error Spike
  - Check dependency health (payment provider)
  - Review circuit breaker state
- Kafka Lag
  - Check consumer throughput
  - Scale replicas or increase fetch size
- Pod CrashLoopBackOff
  - kubectl logs --previous
  - Validate env vars & secret mounts

On-Call Checklist:

- Access to dashboards & logs
- Escalation matrix
- Communication channels prepared (Slack, status page)

Incident Severity Levels:

- SEV1: Data loss / full outage
- SEV2: Degraded major functionality
- SEV3: Minor partial degradation

Escalation:

- SEV1: Page immediately, cross-team swarm
- SEV2: Page on-call, update status channel
- SEV3: Create ticket, schedule fix

Postmortem Essentials:

- Timeline
- Root cause
- Contributing factors
- Action items (with owners & due dates)

Change Management:

- PR checklist (tests, security scan, docs updated)
- Deploy windows (if needed) or progressive delivery
