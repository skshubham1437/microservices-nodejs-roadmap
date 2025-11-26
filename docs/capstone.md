# Capstone – E-commerce Microservices System

Services:

- Auth (Keycloak integration)
- API Gateway (Kong/Express Gateway)
- User, Product, Inventory, Order, Payment, Notification

Key Features:

- REST external, gRPC internal
- Kafka/RabbitMQ events (Order workflow Saga)
- Resilience (Retry, Timeout, Circuit Breaker, Bulkhead)
- Observability (Prometheus, Grafana, Jaeger, Structured Logging)
- CI/CD (GitHub Actions) → Docker → K8s

Daily Breakdown (Condensed):

1. Repo + Auth + Gateway
2. User/Product/Inventory + service comms
3. Order + Payment + Saga choreography
4. Messaging infra + Notification service
5. gRPC internal calls + REST external endpoints
6. Resilience + Security enhancements
7. Observability stack
8. Dockerfiles + Compose test
9. K8s manifests + Helm charts
10. CI/CD pipelines
11. Documentation (C4, API, architecture)
12. Demo polish, README, video

MVP Checklist:

- 8 services running locally Compose & K8s
- CI pipeline (test + build + push + deploy)
- Basic metrics/logs/traces
- Saga workflow success + compensation path

Stretch:

- Full dashboards, tracing coverage
- Rate limiting + mTLS (optional)
- Performance test baseline

Repo Structure (Suggested):

```
/ services
  / auth
  / user
  / product
  / inventory
  / order
  / payment
  / notification
  / gateway
/ proto
/ contracts
/ docker
/ k8s
  / base
  / overlays/dev
/ helm
/ observability
  / grafana
  / prometheus
  / jaeger
/docs
```

Diagrams:

- C4: context, container, component
- Saga sequence diagram
- Deployment architecture

Testing:

- Unit (Jest) per service
- Integration (Supertest)
- Contract (Pact)
- E2E flow (orders) script
- Load (k6) baseline

Security:

- JWT validation end-to-end
- Dependency scanning (Trivy, npm audit)
- Secrets via env + K8s Secrets (not in Git)

Observability Targets:

- p95 latency < 500ms (User/Product)
- Error rate < 1% normal load
- Trace 100% during dev, sample 20% prod

Documentation:

- README root overview
- docs/architecture.md (link diagrams)
- docs/services/\*.md responsibilities

Demo Tips:

- Use seeded data
- Record flows: signup → add product → place order → payment failure recovery
