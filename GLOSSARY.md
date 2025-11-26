# 📖 Microservices Glossary

**A comprehensive reference of terms, concepts, and technologies used throughout this roadmap.**

**Last Updated:** November 26, 2025

---

## How to Use This Glossary

- **Bold terms** are cross-referenced within this glossary
- *Italicized terms* are related concepts
- Links provided for further reading

---

## A

### API (Application Programming Interface)
A set of rules and protocols that allows different software applications to communicate with each other. In microservices, APIs define how services interact.

### API Gateway
A server that acts as the single entry point for all client requests in a microservices architecture. It handles **routing**, authentication, **rate limiting**, and request aggregation. Examples: Kong, Express Gateway, AWS API Gateway.

### APM (Application Performance Monitoring)
Tools and practices for monitoring application performance and availability. Examples: New Relic, DataDog, Dynatrace.

### Asynchronous Communication
Communication pattern where the sender doesn't wait for an immediate response. Typically implemented using **message queues** or **event streams**. Opposite of **synchronous communication**.

---

## B

### Bounded Context
A DDD concept that defines clear boundaries around a specific model. Within a bounded context, terms have specific meanings. In microservices, each service typically represents one bounded context.

### Bulkhead Pattern
A **resilience pattern** that isolates resources (threads, connections, memory) to prevent failures in one part of the system from affecting others. Named after ship bulkheads that compartmentalize damage.

---

## C

### CAP Theorem
Fundamental theorem stating that a distributed system can only guarantee two of three properties: **Consistency**, **Availability**, and **Partition Tolerance**. Important for understanding distributed system trade-offs.

### Cache
Temporary storage layer for frequently accessed data to improve performance. Common implementations: **Redis**, Memcached.

### Choreography
**Event-driven** approach where services independently react to events without central coordination. Compare with **Orchestration**.

### Circuit Breaker
**Resilience pattern** that prevents cascading failures by "opening" the circuit when a service fails repeatedly, temporarily stopping requests to give it time to recover. Implemented by libraries like Opossum.

### CI/CD (Continuous Integration/Continuous Deployment)
Practices of automatically testing and deploying code changes. **CI** automates testing on every commit; **CD** automates deployment to production.

### ConfigMap
**Kubernetes** resource for storing non-sensitive configuration data as key-value pairs. See also **Secrets**.

### Consistency
In distributed systems, the guarantee that all nodes see the same data at the same time. Types include **strong consistency** and **eventual consistency**.

### Container
Lightweight, standalone package that includes everything needed to run an application (code, runtime, dependencies). **Docker** is the most popular containerization platform.

### CORS (Cross-Origin Resource Sharing)
Security feature that controls which domains can access resources on your server. Essential for APIs consumed by web browsers.

### CQRS (Command Query Responsibility Segregation)
Pattern that separates read operations (queries) from write operations (commands), often using different data models for each.

---

## D

### DDD (Domain-Driven Design)
Software design approach that focuses on modeling software based on the business domain. Core concepts include **bounded contexts**, **aggregates**, and **entities**.

### Deployment
The process of making a new version of software available for use. In microservices, deployments are typically independent per service.

### Docker
Platform for developing, shipping, and running applications in **containers**. De facto standard for containerization.

### Docker Compose
Tool for defining and running multi-container Docker applications using YAML configuration files.

---

## E

### ELK Stack (Elasticsearch, Logstash, Kibana)
Popular stack for centralized logging. **Elasticsearch** stores logs, **Logstash** processes them, **Kibana** visualizes them.

### Event
A notification that something happened in the system. Events are the foundation of **event-driven architecture**.

### Event-Driven Architecture
Architecture pattern where services communicate by publishing and subscribing to events. Promotes loose coupling.

### Event Sourcing
Pattern where state changes are stored as a sequence of events rather than just the current state. Enables audit trails and time-travel debugging.

### Eventual Consistency
Consistency model where the system will become consistent eventually, but may be temporarily inconsistent. Common in distributed systems for better availability.

---

## F

### Fallback
Alternative behavior when a service call fails. Part of **resilience patterns**. Example: returning cached data when database is unavailable.

---

## G

### Graceful Shutdown
Process of cleanly stopping a service by finishing in-flight requests before exiting. Prevents data loss and improves reliability.

### Grafana
Open-source platform for monitoring and observability. Commonly used with **Prometheus** for visualizing metrics.

### gRPC (Google Remote Procedure Call)
Modern RPC framework using Protocol Buffers. Offers better performance than **REST** for service-to-service communication.

---

## H

### Health Check
Endpoint (typically `/health`) that returns the service's operational status. Used by **load balancers** and **Kubernetes** for determining service availability.

### Helm
Package manager for **Kubernetes** applications. Helm "charts" define K8s resources as reusable templates.

### Horizontal Pod Autoscaler (HPA)
**Kubernetes** feature that automatically scales the number of pod replicas based on metrics like CPU or memory usage.

### HTTP/HTTPS
Protocol for communication between clients and servers. **HTTPS** adds encryption via TLS/SSL.

---

## I

### Idempotency
Property where performing an operation multiple times has the same effect as performing it once. Critical for reliable distributed systems.

### Ingress
**Kubernetes** resource that manages external access to services, typically HTTP/HTTPS. Provides load balancing, SSL termination, and routing.

---

## J

### Jaeger
Open-source distributed **tracing** system. Helps track requests across multiple microservices.

### JWT (JSON Web Token)
Compact, URL-safe token format for transmitting claims between parties. Commonly used for **authentication** and authorization.

---

## K

### Kafka
Distributed **event streaming** platform for high-throughput, fault-tolerant message processing. Alternative to **RabbitMQ**.

### Keycloak
Open-source identity and access management solution. Supports **OAuth2**, **OpenID Connect**, and **SAML**.

### Kubernetes (K8s)
Open-source container orchestration platform for automating deployment, scaling, and management of containerized applications.

### kubectl
Command-line tool for interacting with **Kubernetes** clusters.

---

## L

### Latency
Time delay between a request and response. Lower latency means faster response times.

### Load Balancer
Component that distributes incoming requests across multiple service instances. Can be software (Nginx, HAProxy) or hardware-based.

### Logging
Practice of recording application events and errors. Essential for debugging and monitoring microservices.

---

## M

### Message Queue
System for asynchronous communication where messages are stored until processed. Examples: **RabbitMQ**, **Kafka**, AWS SQS.

### Metrics
Numerical measurements of system behavior (CPU usage, request count, response time). Collected by tools like **Prometheus**.

### Microservice
Small, independently deployable service that focuses on a specific business capability. Core component of **microservices architecture**.

### Microservices Architecture
Architectural style where an application is structured as a collection of loosely coupled, independently deployable **microservices**.

### Minikube
Tool for running **Kubernetes** clusters locally for development and testing.

### Monolith
Traditional architecture where all functionality is in a single, tightly-coupled application. Opposite of **microservices architecture**.

---

## N

### Namespace
**Kubernetes** feature for logically separating resources within a cluster. Provides scope for names.

### Node.js
JavaScript runtime built on Chrome's V8 engine. Popular choice for building microservices due to its asynchronous, event-driven nature.

---

## O

### OAuth2
Authorization framework that enables applications to obtain limited access to user accounts. Standard for API authorization.

### Observability
Ability to understand internal system state by examining outputs (logs, metrics, traces). Key pillars: **logging**, **metrics**, **tracing**.

### OpenAPI (formerly Swagger)
Specification for describing RESTful APIs. Enables automated documentation, client generation, and validation.

### OpenID Connect (OIDC)
Identity layer on top of **OAuth2** for authentication. Adds user identity information.

### Orchestration
Centralized approach where a coordinator (orchestrator) controls the flow of logic. Compare with **Choreography**. Also refers to container orchestration via **Kubernetes**.

---

## P

### Pod
Smallest deployable unit in **Kubernetes**. Represents one or more containers that share resources.

### Prometheus
Open-source monitoring system and time series database. De facto standard for metrics in cloud-native applications.

### Protocol Buffers (Protobuf)
Language-neutral data serialization format by Google. Used by **gRPC** for efficient communication.

---

## Q

### Queue
Data structure where messages are processed in **FIFO** (First In, First Out) order. Core concept in **message queues**.

---

## R

### RabbitMQ
Open-source **message broker** that implements AMQP protocol. Alternative to **Kafka**.

### Rate Limiting
Technique to control the number of requests a client can make in a given time period. Protects services from overload.

### Redis
In-memory data store used for caching, session management, and message brokering. Extremely fast due to in-memory operation.

### Replica
Copy of a service instance. **Kubernetes** manages replicas for high availability and scaling.

### Resilience
Ability of a system to handle and recover from failures. Implemented through patterns like **Circuit Breaker**, **Retry**, **Bulkhead**, and **Timeout**.

### REST (Representational State Transfer)
Architectural style for designing networked applications using HTTP methods (GET, POST, PUT, DELETE) on resources.

### Retry Pattern
**Resilience pattern** where failed operations are automatically retried, often with exponential backoff.

---

## S

### Saga
Pattern for managing distributed transactions across multiple services. Can be implemented via **choreography** or **orchestration**.

### Secrets
Sensitive configuration data (passwords, API keys, certificates). In **Kubernetes**, managed via Secrets resources.

### Service Discovery
Mechanism for services to find and communicate with each other dynamically. Examples: Consul, Eureka.

### Service Mesh
Infrastructure layer that handles service-to-service communication, providing features like load balancing, encryption, and observability. Examples: Istio, Linkerd.

### Sidecar Pattern
Pattern where auxiliary functionality (logging, monitoring, proxy) runs in a separate container alongside the main application container.

### Synchronous Communication
Communication pattern where the sender waits for an immediate response. Typically HTTP/REST or **gRPC**. Opposite of **asynchronous communication**.

---

## T

### Timeout
Maximum time to wait for an operation to complete. Essential **resilience pattern** to prevent indefinite waits.

### Tracing (Distributed Tracing)
Following a request's path through multiple services. Helps identify performance bottlenecks and failures. Tools: **Jaeger**, Zipkin.

### Transaction
Sequence of operations treated as a single unit. In distributed systems, managed via **Saga pattern** since traditional ACID transactions don't work across services.

---

## U

### Ubiquitous Language
**DDD** concept where the team uses consistent terminology from the business domain throughout code and communication.

---

## V

### Volume
**Kubernetes** abstraction for persistent storage. Allows data to survive pod restarts.

---

## W

### WebSocket
Protocol for bidirectional, real-time communication over a single TCP connection. Used for chat apps, live updates, etc.

---

## Y

### YAML (YAML Ain't Markup Language)
Human-readable data serialization format. Used extensively in **Kubernetes**, **Docker Compose**, and CI/CD configurations.

---

## Z

### Zero Downtime Deployment
Deployment strategy that updates services without any service interruption. Techniques include **blue-green** deployments and **rolling updates**.

---

## Acronyms Quick Reference

| Acronym | Full Form |
|---------|-----------|
| **API** | Application Programming Interface |
| **APM** | Application Performance Monitoring |
| **CAP** | Consistency, Availability, Partition Tolerance |
| **CI/CD** | Continuous Integration/Continuous Deployment |
| **CORS** | Cross-Origin Resource Sharing |
| **CQRS** | Command Query Responsibility Segregation |
| **DDD** | Domain-Driven Design |
| **DTO** | Data Transfer Object |
| **ELK** | Elasticsearch, Logstash, Kibana |
| **gRPC** | Google Remote Procedure Call |
| **HPA** | Horizontal Pod Autoscaler |
| **HTTP/S** | HyperText Transfer Protocol (Secure) |
| **JWT** | JSON Web Token |
| **K8s** | Kubernetes (8 letters between K and s) |
| **OIDC** | OpenID Connect |
| **REST** | Representational State Transfer |
| **RPC** | Remote Procedure Call |
| **SLA** | Service Level Agreement |
| **TLS/SSL** | Transport Layer Security / Secure Sockets Layer |
| **YAML** | YAML Ain't Markup Language |

---

## Common Patterns

### Resilience Patterns
- **Circuit Breaker** - Prevent cascading failures
- **Retry** - Automatically retry failed operations
- **Timeout** - Limit wait time for operations
- **Bulkhead** - Isolate resources
- **Fallback** - Provide alternative behavior
- **Rate Limiting** - Control request rate

### Communication Patterns
- **Request-Response** - Synchronous, direct communication
- **Publish-Subscribe** - Asynchronous, event-based
- **Request-Async Response** - Async with callback
- **Fire and Forget** - No response expected

### Data Patterns
- **Database per Service** - Each service owns its data
- **Saga** - Distributed transactions
- **Event Sourcing** - Store events, not state
- **CQRS** - Separate read and write models

### Deployment Patterns
- **Blue-Green** - Two identical environments
- **Canary** - Gradual rollout to subset
- **Rolling Update** - Sequential pod updates

---

## Need More Information?

- **Not finding a term?** Check [FAQ.md](./FAQ.md)
- **Technical issues?** See [TROUBLESHOOTING.md](./TROUBLESHOOTING.md)
- **Learning resources?** Review [RESOURCES.md](./RESOURCES.md)
- **Suggest addition?** Open an issue or PR

---

**Last Updated:** November 26, 2025  
**Contribute:** Missing a term? Please submit a PR!  
**License:** MIT

