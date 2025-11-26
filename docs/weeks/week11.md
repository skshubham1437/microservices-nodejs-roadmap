# Week 11 – Performance & Load Testing

**🎯 Goal:** Optimize performance and conduct comprehensive load testing

**⏱️ Time:** 12-18 hours (2-4 hours/day)  
**📊 Difficulty:** ⭐⭐⭐⭐ (Performance analysis and optimization)

---

## 📚 Overview

This week focuses on performance optimization and load testing:
- Load testing with k6 and Artillery
- Performance profiling and bottleneck identification
- Database query optimization
- Caching strategies (Redis, cache-aside pattern)
- CDN integration and static asset optimization
- Rate limiting algorithms
- Performance monitoring and SLO definition

**Key Concepts:**
- Load testing vs stress testing
- Performance profiling
- Query optimization
- Caching patterns
- Rate limiting strategies

---

## 📅 Daily Breakdown

### Day 1 – Load Testing Setup (2-3 hours)

**Learning Objectives:**
- Install and configure k6
- Create load testing scripts
- Understand load testing metrics
- Analyze test results

**Activities:**

📖 **Read:** (30 min)
- [k6 Documentation](https://k6.io/docs/)
- [Load Testing Best Practices](https://k6.io/docs/testing-guides/test-types/)
- [Understanding Load Testing Metrics](https://k6.io/docs/using-k6/metrics/)

🎯 **Task 1:** Install k6 (15 min)

```bash
# macOS
brew install k6

# Linux
sudo gpg -k
sudo gpg --no-default-keyring --keyring /usr/share/keyrings/k6-archive-keyring.gpg --keyserver hkp://keyserver.ubuntu.com:80 --recv-keys C5AD17C747E3415A3642D57D77C6C491D6AC1D69
echo "deb [signed-by=/usr/share/keyrings/k6-archive-keyring.gpg] https://dl.k6.io/deb stable main" | sudo tee /etc/apt/sources.list.d/k6.list
sudo apt-get update
sudo apt-get install k6

# Verify installation
k6 version
```

🎯 **Task 2:** Create Basic Load Test (60 min)

```javascript
// tests/load/smoke-test.js
import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate } from 'k6/metrics';

// Custom metrics
const errorRate = new Rate('errors');

export const options = {
  vus: 10, // 10 virtual users
  duration: '30s', // Run for 30 seconds
  thresholds: {
    http_req_duration: ['p(95)<500'], // 95% of requests must complete below 500ms
    http_req_failed: ['rate<0.01'], // Error rate must be below 1%
    errors: ['rate<0.1'], // Custom error rate below 10%
  },
};

const BASE_URL = __ENV.BASE_URL || 'http://localhost:8000';

export default function () {
  // Test 1: Health check
  let res = http.get(`${BASE_URL}/health`);
  check(res, {
    'health check status is 200': (r) => r.status === 200,
    'health check response time < 200ms': (r) => r.timings.duration < 200,
  }) || errorRate.add(1);

  sleep(1);

  // Test 2: Get user
  res = http.get(`${BASE_URL}/api/users/1`, {
    headers: {
      'Authorization': 'Bearer test-token',
    },
  });
  check(res, {
    'get user status is 200': (r) => r.status === 200,
    'get user has data': (r) => r.json('id') !== undefined,
  }) || errorRate.add(1);

  sleep(1);

  // Test 3: List products
  res = http.get(`${BASE_URL}/api/products?page=1&limit=10`);
  check(res, {
    'list products status is 200': (r) => r.status === 200,
    'list products returns array': (r) => Array.isArray(r.json('data')),
  }) || errorRate.add(1);

  sleep(1);
}

export function handleSummary(data) {
  return {
    'summary.json': JSON.stringify(data, null, 2),
    stdout: textSummary(data, { indent: ' ', enableColors: true }),
  };
}
```

```javascript
// tests/load/load-test.js
import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate, Trend } from 'k6/metrics';

const errorRate = new Rate('errors');
const orderDuration = new Trend('order_creation_duration');

export const options = {
  stages: [
    { duration: '2m', target: 50 }, // Ramp up to 50 users
    { duration: '5m', target: 50 }, // Stay at 50 users
    { duration: '2m', target: 100 }, // Ramp up to 100 users
    { duration: '5m', target: 100 }, // Stay at 100 users
    { duration: '2m', target: 0 }, // Ramp down to 0 users
  ],
  thresholds: {
    http_req_duration: ['p(95)<1000', 'p(99)<2000'],
    http_req_failed: ['rate<0.05'],
    errors: ['rate<0.1'],
    order_creation_duration: ['p(95)<2000'],
  },
};

const BASE_URL = __ENV.BASE_URL || 'http://localhost:8000';

export default function () {
  // Scenario 1: Browse products (70% of traffic)
  if (Math.random() < 0.7) {
    browseProducts();
  }
  // Scenario 2: Create order (20% of traffic)
  else if (Math.random() < 0.9) {
    createOrder();
  }
  // Scenario 3: Check order status (10% of traffic)
  else {
    checkOrderStatus();
  }

  sleep(Math.random() * 3 + 1); // Random sleep between 1-4 seconds
}

function browseProducts() {
  const res = http.get(`${BASE_URL}/api/products?page=1&limit=20`);
  check(res, {
    'browse products status is 200': (r) => r.status === 200,
  }) || errorRate.add(1);
}

function createOrder() {
  const payload = JSON.stringify({
    userId: Math.floor(Math.random() * 1000) + 1,
    items: [
      {
        productId: Math.floor(Math.random() * 100) + 1,
        quantity: Math.floor(Math.random() * 5) + 1,
      },
    ],
  });

  const params = {
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer test-token',
    },
  };

  const res = http.post(`${BASE_URL}/api/orders`, payload, params);
  
  orderDuration.add(res.timings.duration);
  
  check(res, {
    'create order status is 201': (r) => r.status === 201,
    'create order returns order id': (r) => r.json('id') !== undefined,
  }) || errorRate.add(1);
}

function checkOrderStatus() {
  const orderId = Math.floor(Math.random() * 10000) + 1;
  const res = http.get(`${BASE_URL}/api/orders/${orderId}`, {
    headers: {
      'Authorization': 'Bearer test-token',
    },
  });
  
  check(res, {
    'check order status code is valid': (r) => [200, 404].includes(r.status),
  }) || errorRate.add(1);
}
```

🎯 **Task 3:** Run Load Tests (60 min)

```bash
# Run smoke test
k6 run tests/load/smoke-test.js

# Run load test
k6 run tests/load/load-test.js

# Run with custom environment variables
k6 run -e BASE_URL=http://staging.example.com tests/load/load-test.js

# Run and output results to InfluxDB (if configured)
k6 run --out influxdb=http://localhost:8086/k6 tests/load/load-test.js

# Run with specific number of VUs and duration
k6 run --vus 50 --duration 30s tests/load/smoke-test.js
```

**Analyze results:**
```markdown
# Load Test Results Analysis

## Smoke Test Results
- **Total Requests:** 300
- **Failed Requests:** 0 (0%)
- **Average Response Time:** 125ms
- **P95 Response Time:** 245ms
- **P99 Response Time:** 389ms
- **Requests/Second:** 10 RPS

## Load Test Results
- **Total Requests:** 18,450
- **Failed Requests:** 92 (0.5%)
- **Average Response Time:** 567ms
- **P95 Response Time:** 1,245ms
- **P99 Response Time:** 2,103ms
- **Requests/Second:** 102 RPS

## Observations
- System handles 50 concurrent users well
- Performance degrades at 100 concurrent users
- Order creation is the slowest operation (P95: 1.8s)
- Database queries need optimization
```

🎯 **Task 4:** Create Load Test Scripts (45 min)

```bash
#!/bin/bash
# scripts/run-load-tests.sh

set -e

ENVIRONMENT=${1:-staging}
BASE_URL=""

case $ENVIRONMENT in
  local)
    BASE_URL="http://localhost:8000"
    ;;
  staging)
    BASE_URL="https://staging.example.com"
    ;;
  production)
    BASE_URL="https://api.example.com"
    ;;
  *)
    echo "Invalid environment: $ENVIRONMENT"
    echo "Usage: ./run-load-tests.sh [local|staging|production]"
    exit 1
    ;;
esac

echo "🚀 Running load tests against: $BASE_URL"
echo "============================================"

# Create results directory
mkdir -p results

# Run smoke test
echo "1. Running smoke test..."
k6 run -e BASE_URL=$BASE_URL \
  --out json=results/smoke-test-$(date +%Y%m%d-%H%M%S).json \
  tests/load/smoke-test.js

# Run load test
echo "2. Running load test..."
k6 run -e BASE_URL=$BASE_URL \
  --out json=results/load-test-$(date +%Y%m%d-%H%M%S).json \
  tests/load/load-test.js

# Run stress test
echo "3. Running stress test..."
k6 run -e BASE_URL=$BASE_URL \
  --out json=results/stress-test-$(date +%Y%m%d-%H%M%S).json \
  tests/load/stress-test.js

echo "✅ Load tests completed!"
echo "Results saved to results/ directory"
```

---

## 📦 Week 11 Deliverables

```
week-11-performance/
├── tests/
│   └── load/
│       ├── smoke-test.js
│       ├── load-test.js
│       ├── stress-test.js
│       └── spike-test.js
├── scripts/
│   ├── run-load-tests.sh
│   ├── profile-cpu.sh
│   └── profile-memory.sh
├── results/
│   ├── load-test-results.json
│   ├── cpu-profile.cpuprofile
│   └── heap-snapshot.heapsnapshot
└── docs/
    ├── performance-report.md
    ├── optimization-guide.md
    └── caching-strategy.md
```

### Required Deliverables:

✅ **Load Testing**
- k6 test scripts
- Load test results
- Performance baseline
- Test automation scripts

✅ **Performance Profiling**
- CPU profiles
- Memory snapshots
- Bottleneck identification
- Optimization implementation

✅ **Database Optimization**
- Index additions
- Query optimization
- N+1 fixes
- EXPLAIN analysis

✅ **Caching**
- Redis integration
- Cache-aside pattern
- Cache invalidation
- Multi-level caching

✅ **Rate Limiting**
- Redis rate limiter
- Tiered limits
- Rate limit headers
- Abuse prevention

✅ **Documentation**
- Performance report
- Optimization guide
- Before/after comparisons
- Recommendations

---

**🎉 Congratulations on completing Week 11!**

Your microservices are now optimized for performance!

👉 **[Continue to Week 12: Capstone Project](./week12.md)**

**Last Updated:** November 2025
