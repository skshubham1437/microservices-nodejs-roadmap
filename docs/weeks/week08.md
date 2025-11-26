# Week 8 – Resilience Patterns

**🎯 Goal:** Build fault-tolerant microservices with resilience patterns

**⏱️ Time:** 12-18 hours (2-4 hours/day)  
**📊 Difficulty:** ⭐⭐⭐⭐ (Complex failure handling)

---

## 📚 Overview

This week focuses on resilience engineering:

- Retry strategies with exponential backoff
- Timeout patterns (connection, request, total)
- Circuit breaker pattern
- Bulkhead isolation
- Rate limiting
- Chaos engineering basics
- Failure injection testing

**Key Concepts:**

- Fault tolerance
- Graceful degradation
- Fail-fast principles
- Cascading failure prevention

---

## 📅 Daily Breakdown

### Day 1 – Retry Patterns & Exponential Backoff (2-3 hours)

**Learning Objectives:**

- Understand when to retry
- Implement exponential backoff
- Add jitter to prevent thundering herd
- Handle idempotent operations

**Activities:**

📖 **Read:** (30 min)

- [Retry Pattern](https://docs.microsoft.com/en-us/azure/architecture/patterns/retry)
- [Exponential Backoff](https://aws.amazon.com/blogs/architecture/exponential-backoff-and-jitter/)
- [Idempotency](https://stripe.com/blog/idempotency)

🎯 **Task 1:** Implement Basic Retry (45 min)

```typescript
// src/utils/retry.ts
export interface RetryOptions {
  maxAttempts: number;
  initialDelay: number;
  maxDelay: number;
  factor: number;
  jitter: boolean;
  retryableErrors?: string[];
}

export async function retry<T>(
  fn: () => Promise<T>,
  options: RetryOptions
): Promise<T> {
  const {
    maxAttempts = 3,
    initialDelay = 1000,
    maxDelay = 30000,
    factor = 2,
    jitter = true,
  } = options;

  let attempt = 0;
  let delay = initialDelay;

  while (attempt < maxAttempts) {
    try {
      return await fn();
    } catch (error) {
      attempt++;

      // Check if error is retryable
      if (!isRetryable(error, options.retryableErrors)) {
        throw error;
      }

      // Last attempt - throw error
      if (attempt >= maxAttempts) {
        console.error(`Failed after ${maxAttempts} attempts:`, error);
        throw error;
      }

      // Calculate delay with exponential backoff
      const currentDelay = Math.min(delay, maxDelay);

      // Add jitter to prevent thundering herd
      const actualDelay = jitter
        ? currentDelay * (0.5 + Math.random() * 0.5)
        : currentDelay;

      console.log(
        `Attempt ${attempt} failed. Retrying in ${Math.round(
          actualDelay
        )}ms...`,
        error instanceof Error ? error.message : error
      );

      await sleep(actualDelay);

      // Increase delay for next attempt
      delay *= factor;
    }
  }

  throw new Error("Max retry attempts reached");
}

function isRetryable(error: any, retryableErrors?: string[]): boolean {
  // Network errors are generally retryable
  if (error.code === "ECONNREFUSED" || error.code === "ETIMEDOUT") {
    return true;
  }

  // 5xx errors are retryable
  if (error.response?.status >= 500) {
    return true;
  }

  // 429 (Too Many Requests) is retryable
  if (error.response?.status === 429) {
    return true;
  }

  // Check custom retryable errors
  if (retryableErrors && error.message) {
    return retryableErrors.some((msg) => error.message.includes(msg));
  }

  return false;
}

function sleep(ms: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

// Usage example
async function fetchUser(userId: string) {
  return retry(() => axios.get(`/api/users/${userId}`), {
    maxAttempts: 3,
    initialDelay: 1000,
    maxDelay: 10000,
    factor: 2,
    jitter: true,
    retryableErrors: ["ECONNREFUSED", "Service Unavailable"],
  });
}
```

🎯 **Task 2:** Implement Axios Retry Interceptor (60 min)

```typescript
// src/config/axios-retry.ts
import axios, { AxiosError, AxiosInstance } from "axios";

export function configureRetry(instance: AxiosInstance) {
  instance.interceptors.response.use(
    (response) => response,
    async (error: AxiosError) => {
      const config: any = error.config;

      // Initialize retry count
      config.__retryCount = config.__retryCount || 0;

      // Check if we should retry
      if (!shouldRetry(error, config)) {
        return Promise.reject(error);
      }

      // Increment retry count
      config.__retryCount += 1;

      // Calculate delay
      const delay = calculateDelay(config.__retryCount);

      console.log(
        `Retrying request (${config.__retryCount}/${config.maxRetries || 3}): ${
          config.url
        }`,
        `Delay: ${delay}ms`
      );

      // Wait before retry
      await new Promise((resolve) => setTimeout(resolve, delay));

      // Retry request
      return instance(config);
    }
  );
}

function shouldRetry(error: AxiosError, config: any): boolean {
  const maxRetries = config.maxRetries || 3;

  // Don't retry if max attempts reached
  if (config.__retryCount >= maxRetries) {
    return false;
  }

  // Don't retry if no response (network error)
  if (!error.response) {
    return true;
  }

  // Retry on 5xx errors
  if (error.response.status >= 500) {
    return true;
  }

  // Retry on 429 (rate limit)
  if (error.response.status === 429) {
    return true;
  }

  // Retry on 408 (request timeout)
  if (error.response.status === 408) {
    return true;
  }

  // Don't retry on 4xx errors (except 408, 429)
  return false;
}

function calculateDelay(retryCount: number): number {
  const baseDelay = 1000; // 1 second
  const maxDelay = 30000; // 30 seconds
  const factor = 2;

  // Exponential backoff
  const delay = Math.min(
    baseDelay * Math.pow(factor, retryCount - 1),
    maxDelay
  );

  // Add jitter (±25%)
  const jitter = delay * 0.25 * (Math.random() * 2 - 1);

  return Math.round(delay + jitter);
}

// Create configured axios instance
export const apiClient = axios.create({
  baseURL: process.env.API_BASE_URL,
  timeout: 5000,
  maxRetries: 3,
});

configureRetry(apiClient);
```

🎯 **Task 3:** Implement Idempotency (45 min)

```typescript
// src/middleware/idempotency.ts
import { Request, Response, NextFunction } from "express";
import { RedisClient } from "../config/redis";

const redis = new RedisClient();

export const idempotencyMiddleware = () => {
  return async (req: Request, res: Response, next: NextFunction) => {
    // Only apply to POST, PUT, PATCH, DELETE
    if (!["POST", "PUT", "PATCH", "DELETE"].includes(req.method)) {
      return next();
    }

    const idempotencyKey = req.headers["idempotency-key"] as string;

    if (!idempotencyKey) {
      return res.status(400).json({
        error: "Idempotency-Key header is required",
      });
    }

    // Check if request was already processed
    const cachedResponse = await redis.get(`idempotency:${idempotencyKey}`);

    if (cachedResponse) {
      console.log(
        `Returning cached response for idempotency key: ${idempotencyKey}`
      );
      const { status, body } = JSON.parse(cachedResponse);
      return res.status(status).json(body);
    }

    // Store original send function
    const originalSend = res.send;

    // Override send to cache response
    res.send = function (body: any): Response {
      // Cache successful responses (2xx)
      if (res.statusCode >= 200 && res.statusCode < 300) {
        const responseData = {
          status: res.statusCode,
          body: typeof body === "string" ? JSON.parse(body) : body,
        };

        // Cache for 24 hours
        redis.setex(
          `idempotency:${idempotencyKey}`,
          86400,
          JSON.stringify(responseData)
        );
      }

      return originalSend.call(this, body);
    };

    next();
  };
};

// Usage
app.use(idempotencyMiddleware());

app.post("/api/orders", async (req, res) => {
  // This endpoint is now idempotent
  const order = await createOrder(req.body);
  res.status(201).json(order);
});
```

**Test idempotency:**

```bash
# Generate idempotency key
IDEMPOTENCY_KEY=$(uuidgen)

# Make first request
curl -X POST http://localhost:3000/api/orders \
  -H "Idempotency-Key: $IDEMPOTENCY_KEY" \
  -H "Content-Type: application/json" \
  -d '{"userId": "123", "items": [{"productId": "456", "quantity": 2}]}'

# Make duplicate request (should return cached response)
curl -X POST http://localhost:3000/api/orders \
  -H "Idempotency-Key: $IDEMPOTENCY_KEY" \
  -H "Content-Type: application/json" \
  -d '{"userId": "123", "items": [{"productId": "456", "quantity": 2}]}'
```

📝 **Document retry strategy:**

```markdown
# Retry Strategy

## When to Retry

✅ Network errors (ECONNREFUSED, ETIMEDOUT)
✅ 5xx server errors
✅ 429 Too Many Requests
✅ 408 Request Timeout
❌ 4xx client errors (except 408, 429)
❌ Authentication errors (401, 403)
❌ Not found errors (404)

## Retry Configuration

- **Max Attempts:** 3
- **Initial Delay:** 1 second
- **Max Delay:** 30 seconds
- **Backoff Factor:** 2 (exponential)
- **Jitter:** ±25% (prevent thundering herd)

## Idempotency Requirements

All retry operations must be idempotent:

- Use `Idempotency-Key` header for POST/PUT/PATCH
- Generate unique keys per operation
- Cache successful responses for 24 hours
```

---

## 📦 Week 8 Deliverables

```
week-08-resilience/
├── src/
│   ├── utils/
│   │   ├── retry.ts
│   │   └── timeout.ts
│   ├── middleware/
│   │   └── idempotency.ts
│   ├── config/
│   │   └── axios-retry.ts
│   └── clients/
│       └── user-client.ts
├── docs/
│   ├── resilience-config.md
│   ├── chaos-test-plan.md
│   └── circuit-breaker-config.json
```
