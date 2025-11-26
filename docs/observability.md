# Observability Deep Dive

Pillars: Logs, Metrics, Traces (+ Events)

Logging:

- Structured JSON (timestamp, level, service, correlationId, message)
- Correlation IDs propagate via headers (X-Request-ID)
- Sampling strategy: debug logs suppressed in prod

Metrics:

- RED: Rate, Errors, Duration
- USE (Utilization, Saturation, Errors) for resources
- Custom business metrics: orders_created_total, payment_failures_total

Tracing:

- OpenTelemetry SDK + auto-instrumentation
- Span attributes: http.method, db.statement (sanitized), user.id (if allowed)
- Sampling: dev 100%, prod 20% with tail-based for errors

Dashboards:

- Latency p50/p95/p99 per service
- Error rate per route
- Circuit breaker open counts
- Queue lag (Kafka consumer offset difference)

Alerting (SLO/Error Budgets):

- SLO: p95 latency <500ms, availability 99.5%
- Error budget: (1 - SLO) window; triggers freeze on risky deploys

Prometheus Rules Example (conceptual):

- High error rate alert >5% for 5m
- Elevated latency p95 >800ms for 10m

Log Retention Strategy:

- 7d hot, 30d warm, archive beyond

Cost Control:

- Cardinality limits for labels
- Metric hygiene review monthly
