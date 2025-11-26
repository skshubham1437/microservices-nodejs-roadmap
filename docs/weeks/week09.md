# Week 9 – Observability

**🎯 Goal:** Implement comprehensive observability for microservices

**⏱️ Time:** 12-18 hours (2-4 hours/day)  
**📊 Difficulty:** ⭐⭐⭐⭐ (Multiple tools and concepts)

---

## 📚 Overview

This week focuses on observability (the three pillars):

- **Logs:** Structured logging with correlation IDs
- **Metrics:** Application and business metrics
- **Traces:** Distributed tracing across services
- Visualization with Grafana
- Alerting and anomaly detection

**Key Concepts:**

- The three pillars of observability
- Correlation across logs, metrics, and traces
- Performance monitoring
- Debugging distributed systems

---

## 📅 Daily Breakdown

### Day 1 – Structured Logging & Correlation IDs (2-3 hours)

**Learning Objectives:**

- Implement structured logging
- Add correlation IDs
- Configure log levels
- Centralize log aggregation

**Activities:**

📖 **Read:** (30 min)

- [Structured Logging Best Practices](https://www.thoughtworks.com/insights/blog/structured-logging)
- [Correlation IDs](https://hilton.org.uk/blog/microservices-correlation-id)

🎯 **Task 1:** Setup Pino Logger (60 min)

```bash
npm install pino pino-pretty
npm install --save-dev @types/pino
```

```typescript
// src/config/logger.ts
import pino from "pino";

const isDevelopment = process.env.NODE_ENV === "development";

export const logger = pino({
  level: process.env.LOG_LEVEL || "info",

  // Pretty print in development
  transport: isDevelopment
    ? {
        target: "pino-pretty",
        options: {
          colorize: true,
          translateTime: "HH:MM:ss Z",
          ignore: "pid,hostname",
        },
      }
    : undefined,

  // Base fields included in all logs
  base: {
    service: process.env.SERVICE_NAME || "user-service",
    environment: process.env.NODE_ENV || "development",
    version: process.env.APP_VERSION || "1.0.0",
  },

  // Serialize errors properly
  serializers: {
    err: pino.stdSerializers.err,
    req: pino.stdSerializers.req,
    res: pino.stdSerializers.res,
  },

  // Format timestamp
  timestamp: () => `,"time":"${new Date().toISOString()}"`,

  // Redact sensitive fields
  redact: {
    paths: [
      "req.headers.authorization",
      "req.headers.cookie",
      "password",
      "creditCard",
      "ssn",
    ],
    remove: true,
  },
});

// Child logger with additional context
export function createChildLogger(context: Record<string, any>) {
  return logger.child(context);
}
```

🎯 **Task 2:** Implement Correlation ID Middleware (60 min)

```typescript
// src/middleware/correlation-id.ts
import { Request, Response, NextFunction } from "express";
import { v4 as uuidv4 } from "uuid";
import { AsyncLocalStorage } from "async_hooks";

export const asyncLocalStorage = new AsyncLocalStorage<Map<string, any>>();

export const correlationIdMiddleware = (
  req: Request,
  res: Response,
  next: NextFunction
) => {
  // Get correlation ID from header or generate new one
  const correlationId =
    (req.headers["x-correlation-id"] as string) ||
    (req.headers["x-request-id"] as string) ||
    uuidv4();

  // Store in async local storage
  const store = new Map<string, any>();
  store.set("correlationId", correlationId);
  store.set("userId", (req as any).user?.id);
  store.set("path", req.path);
  store.set("method", req.method);

  // Set response header
  res.setHeader("X-Correlation-ID", correlationId);

  // Run request in context
  asyncLocalStorage.run(store, () => {
    next();
  });
};

// Get correlation ID from anywhere in the request lifecycle
export function getCorrelationId(): string | undefined {
  return asyncLocalStorage.getStore()?.get("correlationId");
}

export function getUserId(): string | undefined {
  return asyncLocalStorage.getStore()?.get("userId");
}
```

```typescript
// src/middleware/request-logger.ts
import { Request, Response, NextFunction } from "express";
import { logger } from "../config/logger";
import { getCorrelationId } from "./correlation-id";

export const requestLogger = (
  req: Request,
  res: Response,
  next: NextFunction
) => {
  const start = Date.now();
  const correlationId = getCorrelationId();

  // Log incoming request
  logger.info(
    {
      type: "request",
      correlationId,
      method: req.method,
      path: req.path,
      query: req.query,
      ip: req.ip,
      userAgent: req.headers["user-agent"],
    },
    "Incoming request"
  );

  // Log response
  res.on("finish", () => {
    const duration = Date.now() - start;

    logger.info(
      {
        type: "response",
        correlationId,
        method: req.method,
        path: req.path,
        statusCode: res.statusCode,
        duration,
      },
      `Request completed in ${duration}ms`
    );
  });

  next();
};
```

🎯 **Task 3:** Enhanced Logging Throughout Application (45 min)

```typescript
// src/services/user.service.ts
import { logger } from "../config/logger";
import { getCorrelationId, getUserId } from "../middleware/correlation-id";

export class UserService {
  private log = logger.child({ component: "UserService" });

  async getUser(userId: string) {
    const correlationId = getCorrelationId();

    this.log.info({ userId, correlationId }, "Fetching user");

    try {
      const user = await this.repository.findById(userId);

      if (!user) {
        this.log.warn({ userId, correlationId }, "User not found");
        throw new Error("User not found");
      }

      this.log.debug({ userId, correlationId }, "User fetched successfully");
      return user;
    } catch (error) {
      this.log.error(
        {
          userId,
          correlationId,
          err: error,
        },
        "Failed to fetch user"
      );
      throw error;
    }
  }

  async createUser(userData: any) {
    const correlationId = getCorrelationId();
    const requesterId = getUserId();

    this.log.info(
      {
        correlationId,
        requesterId,
        email: userData.email,
      },
      "Creating new user"
    );

    try {
      const user = await this.repository.create(userData);

      this.log.info(
        {
          userId: user.id,
          correlationId,
        },
        "User created successfully"
      );

      return user;
    } catch (error) {
      this.log.error(
        {
          correlationId,
          err: error,
          userData: { email: userData.email }, // Don't log full userData (may contain password)
        },
        "Failed to create user"
      );
      throw error;
    }
  }
}
```

**Apply middlewares:**

```typescript
// src/app.ts
import express from "express";
import { correlationIdMiddleware } from "./middleware/correlation-id";
import { requestLogger } from "./middleware/request-logger";
import { logger } from "./config/logger";

const app = express();

// Apply middlewares
app.use(correlationIdMiddleware);
app.use(requestLogger);

// Routes...

// Error handler with logging
app.use((err: any, req: any, res: any, next: any) => {
  logger.error(
    {
      err,
      correlationId: req.correlationId,
      method: req.method,
      path: req.path,
    },
    "Unhandled error"
  );

  res.status(err.statusCode || 500).json({
    error: err.message,
    correlationId: req.correlationId,
  });
});
```

📝 **Document logging strategy:**

````markdown
# Logging Strategy

## Log Levels

| Level | Usage                      | Example                  |
| ----- | -------------------------- | ------------------------ |
| fatal | System crash               | Database connection lost |
| error | Errors requiring attention | Failed to process order  |
| warn  | Potential issues           | High response time       |
| info  | Important events           | User logged in           |
| debug | Detailed debugging         | Cache hit/miss           |
| trace | Very detailed debugging    | Function entry/exit      |

## Structured Log Format

```json
{
  "level": "info",
  "time": "2025-01-15T10:30:45.123Z",
  "service": "user-service",
  "environment": "production",
  "version": "1.2.3",
  "correlationId": "550e8400-e29b-41d4-a716-446655440000",
  "component": "UserService",
  "userId": "user-123",
  "msg": "User fetched successfully"
}
```
````

## Correlation IDs

- Generated for each request
- Passed between services via `X-Correlation-ID` header
- Enables tracing requests across services
- Stored in AsyncLocalStorage for automatic inclusion

## Sensitive Data

Never log:

- Passwords
- API keys
- Credit card numbers
- Session tokens
- Personal identifiable information (PII)

Use redaction for fields that might contain sensitive data.

````

---

### Day 2 – Metrics with Prometheus (3-4 hours)

**Learning Objectives:**
- Expose Prometheus metrics
- Create custom metrics
- Monitor application health
- Set up Prometheus server

**Activities:**

📖 **Read:** (30 min)
- [Prometheus Overview](https://prometheus.io/docs/introduction/overview/)
- [Prometheus Best Practices](https://prometheus.io/docs/practices/naming/)

🎯 **Task 1:** Setup Prometheus Client (60 min)

```bash
npm install prom-client
````

```typescript
// src/config/metrics.ts
import {
  register,
  collectDefaultMetrics,
  Counter,
  Histogram,
  Gauge,
} from "prom-client";

// Collect default metrics (CPU, memory, event loop, etc.)
collectDefaultMetrics({
  prefix: "user_service_",
  gcDurationBuckets: [0.001, 0.01, 0.1, 1, 2, 5],
});

// HTTP request metrics
export const httpRequestDuration = new Histogram({
  name: "http_request_duration_seconds",
  help: "Duration of HTTP requests in seconds",
  labelNames: ["method", "route", "status_code"],
  buckets: [0.1, 0.3, 0.5, 0.7, 1, 3, 5, 7, 10],
});

export const httpRequestTotal = new Counter({
  name: "http_requests_total",
  help: "Total number of HTTP requests",
  labelNames: ["method", "route", "status_code"],
});

// Business metrics
export const userRegistrations = new Counter({
  name: "user_registrations_total",
  help: "Total number of user registrations",
  labelNames: ["status"], // success, failed
});

export const activeUsers = new Gauge({
  name: "active_users",
  help: "Number of currently active users",
});

export const orderCreations = new Counter({
  name: "order_creations_total",
  help: "Total number of orders created",
  labelNames: ["status", "payment_method"],
});

export const orderValue = new Histogram({
  name: "order_value_dollars",
  help: "Order value in dollars",
  labelNames: ["payment_method"],
  buckets: [10, 25, 50, 100, 250, 500, 1000],
});

// Database metrics
export const dbQueryDuration = new Histogram({
  name: "db_query_duration_seconds",
  help: "Database query duration in seconds",
  labelNames: ["operation", "table"],
  buckets: [0.001, 0.005, 0.01, 0.05, 0.1, 0.5, 1],
});

export const dbConnectionPoolSize = new Gauge({
  name: "db_connection_pool_size",
  help: "Current database connection pool size",
  labelNames: ["status"], // idle, active
});

// External API metrics
export const externalApiCalls = new Counter({
  name: "external_api_calls_total",
  help: "Total external API calls",
  labelNames: ["service", "status"],
});

export const externalApiDuration = new Histogram({
  name: "external_api_duration_seconds",
  help: "External API call duration",
  labelNames: ["service"],
  buckets: [0.1, 0.5, 1, 2, 5, 10],
});

// Metrics registry
export { register };
```

🎯 **Task 2:** Metrics Middleware (60 min)

```typescript
// src/middleware/metrics.ts
import { Request, Response, NextFunction } from "express";
import { httpRequestDuration, httpRequestTotal } from "../config/metrics";

export const metricsMiddleware = (
  req: Request,
  res: Response,
  next: NextFunction
) => {
  const start = Date.now();

  res.on("finish", () => {
    const duration = (Date.now() - start) / 1000;
    const route = req.route?.path || req.path;
    const labels = {
      method: req.method,
      route,
      status_code: res.statusCode.toString(),
    };

    // Record metrics
    httpRequestDuration.observe(labels, duration);
    httpRequestTotal.inc(labels);
  });

  next();
};
```

```typescript
// src/routes/metrics.routes.ts
import { Router } from "express";
import { register } from "../config/metrics";

const router = Router();

// Expose metrics endpoint for Prometheus
router.get("/metrics", async (req, res) => {
  res.set("Content-Type", register.contentType);
  res.end(await register.metrics());
});

export default router;
```

🎯 **Task 3:** Business Metrics Integration (60 min)

```typescript
// src/services/user.service.ts
import { userRegistrations, activeUsers } from "../config/metrics";

export class UserService {
  async createUser(userData: any) {
    try {
      const user = await this.repository.create(userData);

      // Increment success counter
      userRegistrations.inc({ status: "success" });

      // Update active users gauge
      const activeCount = await this.repository.countActive();
      activeUsers.set(activeCount);

      return user;
    } catch (error) {
      // Increment failure counter
      userRegistrations.inc({ status: "failed" });
      throw error;
    }
  }
}
```

```typescript
// src/services/order.service.ts
import { orderCreations, orderValue, dbQueryDuration } from "../config/metrics";

export class OrderService {
  async createOrder(userId: string, items: any[]) {
    const start = Date.now();

    try {
      const total = this.calculateTotal(items);
      const order = await this.repository.create({
        userId,
        items,
        total,
        status: "PENDING",
      });

      const duration = (Date.now() - start) / 1000;

      // Record metrics
      dbQueryDuration.observe(
        { operation: "insert", table: "orders" },
        duration
      );

      orderCreations.inc({
        status: "success",
        payment_method: "credit_card",
      });

      orderValue.observe({ payment_method: "credit_card" }, total);

      return order;
    } catch (error) {
      orderCreations.inc({
        status: "failed",
        payment_method: "credit_card",
      });
      throw error;
    }
  }
}
```

🎯 **Task 4:** Setup Prometheus Server (45 min)

```yaml
# docker-compose.yml (add to existing)
services:
  prometheus:
    image: prom/prometheus:latest
    container_name: prometheus
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus/prometheus.yml:/etc/prometheus/prometheus.yml
      - prometheus-data:/prometheus
    command:
      - "--config.file=/etc/prometheus/prometheus.yml"
      - "--storage.tsdb.path=/prometheus"
      - "--web.console.libraries=/usr/share/prometheus/console_libraries"
      - "--web.console.templates=/usr/share/prometheus/consoles"
    networks:
      - microservices-network

volumes:
  prometheus-data:
```

```yaml
# prometheus/prometheus.yml
global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  - job_name: "user-service"
    static_configs:
      - targets: ["user-service:3000"]
    metrics_path: "/metrics"

  - job_name: "order-service"
    static_configs:
      - targets: ["order-service:3001"]
    metrics_path: "/metrics"

  - job_name: "product-service"
    static_configs:
      - targets: ["product-service:3002"]
    metrics_path: "/metrics"

  - job_name: "api-gateway"
    static_configs:
      - targets: ["api-gateway:8000"]
    metrics_path: "/metrics"
```

**Start Prometheus:**

```bash
docker-compose up -d prometheus

# Access Prometheus UI
open http://localhost:9090

# Query examples
# Total HTTP requests: sum(rate(http_requests_total[5m])) by (method, route)
# P95 latency: histogram_quantile(0.95, http_request_duration_seconds_bucket)
# Error rate: sum(rate(http_requests_total{status_code=~"5.."}[5m]))
```

---

### Day 3 – Grafana Dashboards (2-3 hours)

**Learning Objectives:**

- Setup Grafana
- Create dashboards
- Visualize metrics
- Configure alerts

**Activities:**

📖 **Read:** (30 min)

- [Grafana Documentation](https://grafana.com/docs/grafana/latest/)
- [Prometheus Data Source](https://grafana.com/docs/grafana/latest/datasources/prometheus/)

🎯 **Task 1:** Setup Grafana (30 min)

```yaml
# docker-compose.yml (add to existing)
services:
  grafana:
    image: grafana/grafana:latest
    container_name: grafana
    ports:
      - "3001:3000"
    environment:
      - GF_SECURITY_ADMIN_USER=admin
      - GF_SECURITY_ADMIN_PASSWORD=admin123
      - GF_USERS_ALLOW_SIGN_UP=false
    volumes:
      - grafana-data:/var/lib/grafana
      - ./grafana/provisioning:/etc/grafana/provisioning
      - ./grafana/dashboards:/var/lib/grafana/dashboards
    depends_on:
      - prometheus
    networks:
      - microservices-network

volumes:
  grafana-data:
```

```yaml
# grafana/provisioning/datasources/prometheus.yml
apiVersion: 1

datasources:
  - name: Prometheus
    type: prometheus
    access: proxy
    url: http://prometheus:9090
    isDefault: true
    editable: false
```

```yaml
# grafana/provisioning/dashboards/default.yml
apiVersion: 1

providers:
  - name: "Default"
    orgId: 1
    folder: ""
    type: file
    disableDeletion: false
    updateIntervalSeconds: 10
    allowUiUpdates: true
    options:
      path: /var/lib/grafana/dashboards
```

**Start Grafana:**

```bash
docker-compose up -d grafana

# Access Grafana
open http://localhost:3001
# Login: admin / admin123
```

🎯 **Task 2:** Create Service Health Dashboard (90 min)

Create `grafana/dashboards/service-health.json`:

```json
{
  "dashboard": {
    "title": "Microservices Health Dashboard",
    "panels": [
      {
        "id": 1,
        "title": "Request Rate",
        "type": "graph",
        "targets": [
          {
            "expr": "sum(rate(http_requests_total[5m])) by (service)",
            "legendFormat": "{{service}}"
          }
        ]
      },
      {
        "id": 2,
        "title": "Error Rate",
        "type": "graph",
        "targets": [
          {
            "expr": "sum(rate(http_requests_total{status_code=~\"5..\"}[5m])) by (service)",
            "legendFormat": "{{service}} errors"
          }
        ]
      },
      {
        "id": 3,
        "title": "P95 Latency",
        "type": "graph",
        "targets": [
          {
            "expr": "histogram_quantile(0.95, sum(rate(http_request_duration_seconds_bucket[5m])) by (le, service))",
            "legendFormat": "{{service}} p95"
          }
        ]
      },
      {
        "id": 4,
        "title": "Active Connections",
        "type": "stat",
        "targets": [
          {
            "expr": "sum(db_connection_pool_size{status=\"active\"}) by (service)"
          }
        ]
      }
    ]
  }
}
```

**Key metrics to visualize:**

1. **Request Rate:** `rate(http_requests_total[5m])`
2. **Error Rate:** `rate(http_requests_total{status_code=~"5.."}[5m])`
3. **Latency (P50, P95, P99):** `histogram_quantile(0.95, http_request_duration_seconds_bucket)`
4. **CPU Usage:** `process_cpu_seconds_total`
5. **Memory Usage:** `process_resident_memory_bytes`
6. **Active Users:** `active_users`
7. **Order Value:** `sum(order_value_dollars_sum) / sum(order_value_dollars_count)`

🎯 **Task 3:** Configure Alerts (45 min)

```yaml
# prometheus/alert-rules.yml
groups:
  - name: service_alerts
    interval: 30s
    rules:
      # High error rate
      - alert: HighErrorRate
        expr: |
          sum(rate(http_requests_total{status_code=~"5.."}[5m])) by (service)
          / sum(rate(http_requests_total[5m])) by (service) > 0.05
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "High error rate on {{ $labels.service }}"
          description: "Error rate is {{ $value | humanizePercentage }}"

      # High latency
      - alert: HighLatency
        expr: |
          histogram_quantile(0.95,
            sum(rate(http_request_duration_seconds_bucket[5m])) by (le, service)
          ) > 1
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "High latency on {{ $labels.service }}"
          description: "P95 latency is {{ $value }}s"

      # Service down
      - alert: ServiceDown
        expr: up{job=~".*-service"} == 0
        for: 1m
        labels:
          severity: critical
        annotations:
          summary: "Service {{ $labels.job }} is down"
          description: "Service has been down for more than 1 minute"

      # High memory usage
      - alert: HighMemoryUsage
        expr: |
          process_resident_memory_bytes / 1024 / 1024 > 500
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "High memory usage on {{ $labels.service }}"
          description: "Memory usage is {{ $value }}MB"
```

---

### Day 4 – Distributed Tracing with OpenTelemetry (3-4 hours)

**Learning Objectives:**

- Setup OpenTelemetry
- Instrument services
- Visualize traces with Jaeger
- Correlate traces with logs

**Activities:**

📖 **Read:** (30 min)

- [OpenTelemetry Overview](https://opentelemetry.io/docs/)
- [Distributed Tracing](https://opentelemetry.io/docs/concepts/observability-primer/#distributed-traces)

🎯 **Task 1:** Setup Jaeger (30 min)

```yaml
# docker-compose.yml (add to existing)
services:
  jaeger:
    image: jaegertracing/all-in-one:latest
    container_name: jaeger
    environment:
      - COLLECTOR_ZIPKIN_HOST_PORT=:9411
    ports:
      - "5775:5775/udp"
      - "6831:6831/udp"
      - "6832:6832/udp"
      - "5778:5778"
      - "16686:16686" # Jaeger UI
      - "14268:14268"
      - "14250:14250"
      - "9411:9411"
    networks:
      - microservices-network
```

```bash
docker-compose up -d jaeger

# Access Jaeger UI
open http://localhost:16686
```

🎯 **Task 2:** Instrument Services with OpenTelemetry (120 min)

```bash
npm install @opentelemetry/sdk-node @opentelemetry/auto-instrumentations-node @opentelemetry/exporter-jaeger
```

```typescript
// src/tracing.ts
import { NodeSDK } from "@opentelemetry/sdk-node";
import { getNodeAutoInstrumentations } from "@opentelemetry/auto-instrumentations-node";
import { JaegerExporter } from "@opentelemetry/exporter-jaeger";
import { Resource } from "@opentelemetry/resources";
import { SemanticResourceAttributes } from "@opentelemetry/semantic-conventions";

const jaegerExporter = new JaegerExporter({
  endpoint: process.env.JAEGER_ENDPOINT || "http://localhost:14268/api/traces",
});

const sdk = new NodeSDK({
  resource: new Resource({
    [SemanticResourceAttributes.SERVICE_NAME]:
      process.env.SERVICE_NAME || "user-service",
    [SemanticResourceAttributes.SERVICE_VERSION]:
      process.env.APP_VERSION || "1.0.0",
  }),
  traceExporter: jaegerExporter,
  instrumentations: [
    getNodeAutoInstrumentations({
      "@opentelemetry/instrumentation-http": {
        enabled: true,
      },
      "@opentelemetry/instrumentation-express": {
        enabled: true,
      },
      "@opentelemetry/instrumentation-pg": {
        enabled: true,
      },
      "@opentelemetry/instrumentation-redis": {
        enabled: true,
      },
    }),
  ],
});

sdk.start();

process.on("SIGTERM", () => {
  sdk
    .shutdown()
    .then(() => console.log("Tracing terminated"))
    .catch((error) => console.log("Error terminating tracing", error))
    .finally(() => process.exit(0));
});

export default sdk;
```

```typescript
// src/index.ts
import "./tracing"; // Must be first!
import express from "express";
// ... rest of imports
```

🎯 **Task 3:** Custom Spans and Attributes (60 min)

```typescript
// src/utils/tracing.ts
import { trace, context, SpanStatusCode } from "@opentelemetry/api";

const tracer = trace.getTracer("user-service");

export async function withSpan<T>(
  name: string,
  fn: () => Promise<T>,
  attributes?: Record<string, any>
): Promise<T> {
  return tracer.startActiveSpan(name, async (span) => {
    try {
      // Add custom attributes
      if (attributes) {
        Object.entries(attributes).forEach(([key, value]) => {
          span.setAttribute(key, value);
        });
      }

      const result = await fn();
      span.setStatus({ code: SpanStatusCode.OK });
      return result;
    } catch (error: any) {
      span.setStatus({
        code: SpanStatusCode.ERROR,
        message: error.message,
      });
      span.recordException(error);
      throw error;
    } finally {
      span.end();
    }
  });
}

// Usage in service
export class UserService {
  async getUser(userId: string) {
    return withSpan(
      "UserService.getUser",
      async () => {
        const user = await this.repository.findById(userId);
        return user;
      },
      { userId }
    );
  }

  async createUser(userData: any) {
    return withSpan(
      "UserService.createUser",
      async () => {
        // Nested span
        const validated = await withSpan(
          "validateUserData",
          () => this.validate(userData),
          { email: userData.email }
        );

        const user = await withSpan("saveUser", () =>
          this.repository.create(validated)
        );

        await withSpan(
          "sendWelcomeEmail",
          () => this.emailService.sendWelcome(user.email),
          { userId: user.id }
        );

        return user;
      },
      { email: userData.email }
    );
  }
}
```

📝 **Document tracing strategy:**

```markdown
# Distributed Tracing Strategy

## What to Trace

- HTTP requests/responses
- Database queries
- External API calls
- Message queue operations
- Cache operations
- Business operations (create order, process payment)

## Span Attributes

Include relevant context:

- `user.id`: User making request
- `order.id`: Order being processed
- `payment.method`: Payment method used
- `db.statement`: SQL query
- `http.status_code`: HTTP status
- `error.message`: Error details (if failed)

## Trace Sampling

- Development: 100% sampling
- Production: 10% sampling (or based on rules)
- Always sample errors
- Always sample slow requests (> 1s)

## Correlation

- Trace ID in logs
- Correlation ID propagated across services
- Link traces to metrics and logs
```

---

### Day 5 – Integration & Analysis (2-3 hours)

**Learning Objectives:**

- Integrate all observability tools
- Perform bottleneck analysis
- Create runbooks
- Document incident response

**Activities:**

🎯 **Task 1:** Complete Observability Stack (60 min)

Ensure all components are running and integrated:

```bash
# Check all services
docker-compose ps

# Services should include:
# - Prometheus (metrics)
# - Grafana (visualization)
# - Jaeger (tracing)
# - All microservices with instrumentation

# Test metrics endpoint
curl http://localhost:3000/metrics

# Test Prometheus queries
curl 'http://localhost:9090/api/v1/query?query=up'

# Access UIs
open http://localhost:3001  # Grafana
open http://localhost:16686 # Jaeger
open http://localhost:9090  # Prometheus
```

🎯 **Task 2:** Bottleneck Analysis Exercise (90 min)

**Scenario:** Slow order creation

1. **Check Grafana Dashboard**

   - High P95 latency on `/api/orders` endpoint
   - Increased response time from 200ms to 2000ms

2. **Query Prometheus**

   ```
   histogram_quantile(0.95,
     rate(http_request_duration_seconds_bucket{route="/api/orders"}[5m])
   )
   ```

3. **Check Jaeger Traces**

   - Find slow traces for order creation
   - Identify which span is taking longest
   - Example: Database query taking 1.5s

4. **Check Logs**

   - Filter by correlation ID from trace
   - Look for error messages or warnings
   - Example: "Slow query detected: SELECT \* FROM products WHERE ..."

5. **Root Cause**

   - Missing database index on products table
   - N+1 query problem
   - Lock contention

6. **Fix and Verify**
   - Add database index
   - Optimize queries
   - Monitor metrics to confirm improvement

📝 **Create documentation:**

```markdown
# Observability Runbook

## Investigating High Latency

### 1. Grafana Dashboard

- Go to Service Health Dashboard
- Identify affected service and endpoint
- Check P95/P99 latency graphs
- Look for anomalies in request rate

### 2. Prometheus Queries
```

# P95 latency by route

histogram_quantile(0.95, sum(rate(http_request_duration_seconds_bucket[5m])) by (le, route))

# Slow database queries

rate(db_query_duration_seconds_sum[5m]) / rate(db_query_duration_seconds_count[5m])

````

### 3. Jaeger Traces
- Search for traces with duration > 1s
- Identify slowest spans
- Check span attributes for context
- Look for database queries, external API calls

### 4. Logs
- Use correlation ID from trace
- Filter logs: `grep <correlation-id>`
- Look for errors, warnings
- Check timing information

### 5. Common Issues
- Missing database indexes
- N+1 queries
- Slow external APIs
- Memory leaks
- Lock contention

## Investigating Errors

### 1. Check Error Rate
- Grafana: Error rate graph
- Filter by service and status code

### 2. Find Error Logs
```bash
# Recent errors
grep "level\":\"error" logs/*.log | tail -n 50

# Specific correlation ID
grep "<correlation-id>" logs/*.log
````

### 3. Check Stack Traces

- Logs should include full stack trace
- Identify error source
- Check recent code changes

### 4. Correlate with Traces

- Find failing traces in Jaeger
- Check span status (error)
- Review span events/exceptions

## Alert Response

### High Error Rate Alert

1. Check Grafana for affected services
2. Review recent deployments
3. Check error logs for patterns
4. Rollback if needed
5. Create incident report

### High Latency Alert

1. Identify bottleneck using traces
2. Check database performance
3. Review recent traffic patterns
4. Scale if needed
5. Optimize queries/code

### Service Down Alert

1. Check service health endpoint
2. Review logs for crash reason
3. Check resource usage (CPU/memory)
4. Restart service if needed
5. Investigate root cause

```

---

## 📝 Week 9 Checkpoint Quiz

Test your understanding:

### Questions

1. **What are the three pillars of observability?**
   <details>
   <summary>Answer</summary>
   Logs (what happened), Metrics (aggregated measurements), Traces (request flow across services).
   </details>

2. **Why use correlation IDs?**
   <details>
   <summary>Answer</summary>
   To trace a request across multiple services and correlate logs, metrics, and traces.
   </details>

3. **What's the difference between structured and unstructured logging?**
   <details>
   <summary>Answer</summary>
   Structured: Machine-readable JSON format. Unstructured: Plain text messages.
   </details>

4. **What metrics indicate service health?**
   <details>
   <summary>Answer</summary>
   Request rate, error rate, latency (P50, P95, P99), resource usage (CPU, memory), active connections.
   </details>

5. **When should you create custom spans in tracing?**
   <details>
   <summary>Answer</summary>
   For important business operations, database queries, external API calls, or any operation you want to measure independently.
   </details>

6. **What's trace sampling and why use it?**
   <details>
   <summary>Answer</summary>
   Recording only a percentage of traces to reduce overhead. Use 100% in dev, 10-20% in production.
   </details>

7. **How do you find slow database queries?**
   <details>
   <summary>Answer</summary>
   Check metrics for query duration, look at traces for database spans, enable slow query logs.
   </details>

8. **What should you never log?**
   <details>
   <summary>Answer</summary>
   Passwords, API keys, credit card numbers, session tokens, PII without proper redaction.
   </details>

---

## ⚠️ Common Pitfalls

**❌ Logging Too Much**
- Logs everything at debug level in production
- Fills disk space, hard to find important information
- Use appropriate log levels

**❌ No Correlation IDs**
- Can't trace requests across services
- Hard to debug distributed issues

**❌ Not Using Structured Logging**
- Can't query or aggregate logs effectively
- Use JSON format

**❌ High Cardinality Metrics**
- Too many unique label combinations
- Overwhelms Prometheus
- Keep cardinality low

**❌ No Trace Sampling**
- 100% sampling in production
- High overhead
- Use sampling (10-20%)

**❌ Ignoring Business Metrics**
- Only tracking technical metrics
- Track order value, user registrations, etc.

**❌ No Alerting**
- Collect metrics but don't alert
- Set up alerts for critical issues

---

## 📦 Week 9 Deliverables

```

week-09-observability/
├── src/
│ ├── config/
│ │ ├── logger.ts
│ │ └── metrics.ts
│ ├── middleware/
│ │ ├── correlation-id.ts
│ │ ├── request-logger.ts
│ │ └── metrics.ts
│ ├── tracing.ts
│ └── utils/
│ └── tracing.ts
├── prometheus/
│ ├── prometheus.yml
│ └── alert-rules.yml
├── grafana/
│ ├── provisioning/
│ │ ├── datasources/
│ │ └── dashboards/
│ └── dashboards/
│ ├── service-health.json
│ └── business-metrics.json
└── docs/
├── logging.md
├── metrics.md
├── tracing.md
└── runbook.md

```

### Required Deliverables:

✅ **Logging**
- Structured logging with Pino
- Correlation IDs implemented
- Log levels configured
- Sensitive data redacted

✅ **Metrics**
- Prometheus client integrated
- Custom business metrics
- Metrics endpoint exposed
- Prometheus server running

✅ **Dashboards**
- Grafana configured
- Service health dashboard
- Business metrics dashboard
- Alerts configured

✅ **Tracing**
- OpenTelemetry integrated
- Jaeger running
- Custom spans implemented
- Traces correlated with logs

✅ **Documentation**
- Logging strategy
- Metrics documentation
- Runbook for common issues
- Alert response procedures

---

## 📚 Additional Resources

**Observability:**
- [Observability Engineering Book](https://www.oreilly.com/library/view/observability-engineering/9781492076438/)
- [Google SRE Book - Monitoring](https://sre.google/sre-book/monitoring-distributed-systems/)

**Tools:**
- [Prometheus](https://prometheus.io/docs/)
- [Grafana](https://grafana.com/docs/)
- [Jaeger](https://www.jaegertracing.io/docs/)
- [OpenTelemetry](https://opentelemetry.io/docs/)

**Best Practices:**
- [The RED Method](https://www.weave.works/blog/the-red-method-key-metrics-for-microservices-architecture/)
- [The USE Method](http://www.brendangregg.com/usemethod.html)
```
