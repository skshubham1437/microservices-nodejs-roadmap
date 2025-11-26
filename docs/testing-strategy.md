# 🧪 Testing Strategy for Microservices

> **Goal:** Build confidence in your system through comprehensive, automated testing at multiple levels.

---

## 📋 Table of Contents

- [Testing Pyramid](#-testing-pyramid)
- [Unit Testing](#-unit-testing)
- [Integration Testing](#-integration-testing)
- [Contract Testing](#-contract-testing)
- [End-to-End Testing](#-end-to-end-testing)
- [Performance Testing](#-performance-testing)
- [Chaos Engineering](#-chaos-engineering)
- [Security Testing](#-security-testing)
- [Test Organization](#-test-organization)
- [CI/CD Integration](#-cicd-integration)
- [Mocking Strategies](#-mocking-strategies)
- [Code Coverage](#-code-coverage)
- [Testing Best Practices](#-testing-best-practices)
- [Testing Checklist](#-testing-checklist)

---

## 🔺 Testing Pyramid

```
         /\
        /  \       E2E (Few)
       /____\      
      /      \     Integration (Some)
     /________\    
    /          \   Unit (Many)
   /____________\  
```

### Why This Shape?

- **Unit Tests (Many):** Fast, cheap, catch most bugs
- **Integration Tests (Some):** Test service boundaries, moderate speed
- **E2E Tests (Few):** Expensive, slow, fragile but test real user scenarios

### Anti-Pattern: Ice Cream Cone 🍦
```
    ___
   /   \      Too many E2E tests (slow, brittle)
  |     |     Few integration tests
  |     |     Almost no unit tests
   \___/      
```

---

## 🔬 Unit Testing

### What to Test

Unit tests verify individual functions, classes, or modules in isolation.

**Test:**
- Pure functions
- Business logic
- Utility functions
- Validation logic
- Error handling
- Edge cases

**Don't Test:**
- External dependencies (mock them)
- Framework code
- Third-party libraries

### Setup with Jest

**package.json:**
```json
{
  "scripts": {
    "test": "jest",
    "test:watch": "jest --watch",
    "test:coverage": "jest --coverage",
    "test:unit": "jest --testPathPattern=unit"
  },
  "jest": {
    "preset": "ts-jest",
    "testEnvironment": "node",
    "collectCoverageFrom": [
      "src/**/*.ts",
      "!src/**/*.spec.ts",
      "!src/**/*.test.ts",
      "!src/index.ts"
    ],
    "coverageThresholds": {
      "global": {
        "branches": 70,
        "functions": 70,
        "lines": 70,
        "statements": 70
      }
    },
    "testMatch": [
      "**/__tests__/**/*.test.ts",
      "**/?(*.)+(spec|test).ts"
    ]
  }
}
```

### Example: Testing Business Logic

**src/services/order.service.ts:**
```typescript
export class OrderService {
  calculateTotal(items: OrderItem[], discountCode?: string): number {
    const subtotal = items.reduce((sum, item) => sum + item.price * item.quantity, 0);
    
    if (discountCode) {
      const discount = this.getDiscount(discountCode);
      return subtotal * (1 - discount);
    }
    
    return subtotal;
  }
  
  private getDiscount(code: string): number {
    const discounts: Record<string, number> = {
      'SAVE10': 0.10,
      'SAVE20': 0.20,
      'SAVE50': 0.50
    };
    return discounts[code] || 0;
  }
  
  validateOrder(order: Order): ValidationResult {
    const errors: string[] = [];
    
    if (!order.items || order.items.length === 0) {
      errors.push('Order must have at least one item');
    }
    
    if (order.items.some(item => item.quantity <= 0)) {
      errors.push('Item quantity must be positive');
    }
    
    if (order.items.some(item => item.price < 0)) {
      errors.push('Item price cannot be negative');
    }
    
    return {
      valid: errors.length === 0,
      errors
    };
  }
}
```

**tests/unit/order.service.test.ts:**
```typescript
import { OrderService } from '../../src/services/order.service';

describe('OrderService', () => {
  let orderService: OrderService;
  
  beforeEach(() => {
    orderService = new OrderService();
  });
  
  describe('calculateTotal', () => {
    it('should calculate total for single item', () => {
      const items = [{ id: '1', price: 10, quantity: 2 }];
      const total = orderService.calculateTotal(items);
      expect(total).toBe(20);
    });
    
    it('should calculate total for multiple items', () => {
      const items = [
        { id: '1', price: 10, quantity: 2 },
        { id: '2', price: 5, quantity: 3 }
      ];
      const total = orderService.calculateTotal(items);
      expect(total).toBe(35);
    });
    
    it('should apply valid discount code', () => {
      const items = [{ id: '1', price: 100, quantity: 1 }];
      const total = orderService.calculateTotal(items, 'SAVE10');
      expect(total).toBe(90);
    });
    
    it('should ignore invalid discount code', () => {
      const items = [{ id: '1', price: 100, quantity: 1 }];
      const total = orderService.calculateTotal(items, 'INVALID');
      expect(total).toBe(100);
    });
    
    it('should handle empty items array', () => {
      const total = orderService.calculateTotal([]);
      expect(total).toBe(0);
    });
  });
  
  describe('validateOrder', () => {
    it('should validate correct order', () => {
      const order = {
        items: [{ id: '1', price: 10, quantity: 1 }]
      };
      const result = orderService.validateOrder(order);
      expect(result.valid).toBe(true);
      expect(result.errors).toHaveLength(0);
    });
    
    it('should reject order with no items', () => {
      const order = { items: [] };
      const result = orderService.validateOrder(order);
      expect(result.valid).toBe(false);
      expect(result.errors).toContain('Order must have at least one item');
    });
    
    it('should reject order with negative quantity', () => {
      const order = {
        items: [{ id: '1', price: 10, quantity: -1 }]
      };
      const result = orderService.validateOrder(order);
      expect(result.valid).toBe(false);
      expect(result.errors).toContain('Item quantity must be positive');
    });
    
    it('should reject order with negative price', () => {
      const order = {
        items: [{ id: '1', price: -10, quantity: 1 }]
      };
      const result = orderService.validateOrder(order);
      expect(result.valid).toBe(false);
      expect(result.errors).toContain('Item price cannot be negative');
    });
    
    it('should collect multiple errors', () => {
      const order = {
        items: [
          { id: '1', price: -10, quantity: -1 }
        ]
      };
      const result = orderService.validateOrder(order);
      expect(result.valid).toBe(false);
      expect(result.errors.length).toBeGreaterThan(1);
    });
  });
});
```

### Mocking Dependencies

**Using Jest Mocks:**
```typescript
import { UserService } from '../../src/services/user.service';
import { DatabaseClient } from '../../src/db/client';

jest.mock('../../src/db/client');

describe('UserService', () => {
  let userService: UserService;
  let mockDbClient: jest.Mocked<DatabaseClient>;
  
  beforeEach(() => {
    mockDbClient = new DatabaseClient() as jest.Mocked<DatabaseClient>;
    userService = new UserService(mockDbClient);
  });
  
  it('should create user', async () => {
    const userData = { email: 'test@example.com', name: 'Test User' };
    mockDbClient.insert.mockResolvedValue({ id: '123', ...userData });
    
    const user = await userService.createUser(userData);
    
    expect(user.id).toBe('123');
    expect(mockDbClient.insert).toHaveBeenCalledWith('users', userData);
  });
  
  it('should handle database errors', async () => {
    mockDbClient.insert.mockRejectedValue(new Error('DB Error'));
    
    await expect(
      userService.createUser({ email: 'test@example.com', name: 'Test' })
    ).rejects.toThrow('DB Error');
  });
});
```

---

## 🔗 Integration Testing

### What to Test

Integration tests verify that components work together correctly.

**Test:**
- API endpoints with real database
- Service interactions
- Database queries
- Message queue integration
- External API integration (with test doubles)

### Setup with Supertest

**tests/integration/user.api.test.ts:**
```typescript
import request from 'supertest';
import { app } from '../../src/app';
import { setupTestDb, teardownTestDb, clearTestDb } from '../helpers/db';

describe('User API', () => {
  beforeAll(async () => {
    await setupTestDb();
  });
  
  afterAll(async () => {
    await teardownTestDb();
  });
  
  beforeEach(async () => {
    await clearTestDb();
  });
  
  describe('POST /api/users', () => {
    it('should create a new user', async () => {
      const userData = {
        email: 'test@example.com',
        name: 'Test User',
        password: 'SecurePass123!'
      };
      
      const response = await request(app)
        .post('/api/users')
        .send(userData)
        .expect(201);
      
      expect(response.body).toHaveProperty('id');
      expect(response.body.email).toBe(userData.email);
      expect(response.body).not.toHaveProperty('password');
    });
    
    it('should reject invalid email', async () => {
      const userData = {
        email: 'invalid-email',
        name: 'Test User',
        password: 'SecurePass123!'
      };
      
      const response = await request(app)
        .post('/api/users')
        .send(userData)
        .expect(400);
      
      expect(response.body.error).toContain('email');
    });
    
    it('should reject duplicate email', async () => {
      const userData = {
        email: 'test@example.com',
        name: 'Test User',
        password: 'SecurePass123!'
      };
      
      // Create first user
      await request(app)
        .post('/api/users')
        .send(userData)
        .expect(201);
      
      // Try to create duplicate
      const response = await request(app)
        .post('/api/users')
        .send(userData)
        .expect(409);
      
      expect(response.body.error).toContain('already exists');
    });
  });
  
  describe('GET /api/users/:id', () => {
    it('should get user by id', async () => {
      // Create user
      const createResponse = await request(app)
        .post('/api/users')
        .send({
          email: 'test@example.com',
          name: 'Test User',
          password: 'SecurePass123!'
        });
      
      const userId = createResponse.body.id;
      
      // Get user
      const response = await request(app)
        .get(`/api/users/${userId}`)
        .expect(200);
      
      expect(response.body.id).toBe(userId);
      expect(response.body.email).toBe('test@example.com');
    });
    
    it('should return 404 for non-existent user', async () => {
      await request(app)
        .get('/api/users/non-existent-id')
        .expect(404);
    });
  });
  
  describe('Authentication', () => {
    it('should require authentication for protected routes', async () => {
      await request(app)
        .get('/api/users/me')
        .expect(401);
    });
    
    it('should allow access with valid token', async () => {
      // Create user and get token
      const response = await request(app)
        .post('/auth/login')
        .send({
          email: 'test@example.com',
          password: 'SecurePass123!'
        });
      
      const token = response.body.token;
      
      // Access protected route
      await request(app)
        .get('/api/users/me')
        .set('Authorization', `Bearer ${token}`)
        .expect(200);
    });
  });
});
```

### Test Database Setup

**tests/helpers/db.ts:**
```typescript
import { Client } from 'pg';

let testClient: Client;

export async function setupTestDb() {
  testClient = new Client({
    host: process.env.TEST_DB_HOST || 'localhost',
    port: parseInt(process.env.TEST_DB_PORT || '5432'),
    database: process.env.TEST_DB_NAME || 'test_db',
    user: process.env.TEST_DB_USER || 'test_user',
    password: process.env.TEST_DB_PASSWORD || 'test_pass'
  });
  
  await testClient.connect();
  await runMigrations(testClient);
}

export async function teardownTestDb() {
  await testClient.end();
}

export async function clearTestDb() {
  await testClient.query('TRUNCATE TABLE users, orders, products CASCADE');
}

async function runMigrations(client: Client) {
  // Run your database migrations here
}
```

### Testing with Test Containers

**Using Testcontainers for real database:**
```typescript
import { GenericContainer, StartedTestContainer } from 'testcontainers';

let container: StartedTestContainer;

beforeAll(async () => {
  container = await new GenericContainer('postgres:15')
    .withEnvironment({
      POSTGRES_USER: 'test',
      POSTGRES_PASSWORD: 'test',
      POSTGRES_DB: 'testdb'
    })
    .withExposedPorts(5432)
    .start();
  
  process.env.DATABASE_URL = `postgresql://test:test@${container.getHost()}:${container.getMappedPort(5432)}/testdb`;
}, 60000);

afterAll(async () => {
  await container.stop();
});
```

---

## 🤝 Contract Testing

### What is Contract Testing?

Contract testing ensures that services can communicate correctly by testing the contracts (API agreements) between them.

**Benefits:**
- Catch integration issues early
- Independent service deployment
- Consumer-driven API design
- No need for full E2E environment

### Pact Setup

**Consumer Side (Order Service):**

```typescript
import { pactWith } from 'jest-pact';
import { Matchers } from '@pact-foundation/pact';
import { InventoryClient } from '../../src/clients/inventory.client';

pactWith(
  {
    consumer: 'OrderService',
    provider: 'InventoryService',
    port: 8080
  },
  (interaction) => {
    describe('Inventory API', () => {
      let client: InventoryClient;
      
      beforeEach(() => {
        client = new InventoryClient('http://localhost:8080');
      });
      
      describe('checking inventory', () => {
        beforeEach(() => {
          interaction.uponReceiving('a request to check inventory')
            .withRequest({
              method: 'GET',
              path: '/api/inventory/product-123',
              headers: {
                'Content-Type': 'application/json'
              }
            })
            .willRespondWith({
              status: 200,
              headers: {
                'Content-Type': 'application/json'
              },
              body: {
                productId: 'product-123',
                available: Matchers.integer(50),
                reserved: Matchers.integer(10)
              }
            });
        });
        
        it('should return inventory status', async () => {
          const result = await client.checkInventory('product-123');
          
          expect(result.productId).toBe('product-123');
          expect(result.available).toBeGreaterThanOrEqual(0);
        });
      });
      
      describe('reserving inventory', () => {
        beforeEach(() => {
          interaction.uponReceiving('a request to reserve inventory')
            .withRequest({
              method: 'POST',
              path: '/api/inventory/reserve',
              headers: {
                'Content-Type': 'application/json'
              },
              body: {
                productId: 'product-123',
                quantity: 5
              }
            })
            .willRespondWith({
              status: 200,
              body: {
                reservationId: Matchers.uuid(),
                success: true
              }
            });
        });
        
        it('should reserve inventory', async () => {
          const result = await client.reserveInventory('product-123', 5);
          
          expect(result.success).toBe(true);
          expect(result.reservationId).toBeDefined();
        });
      });
    });
  }
);
```

**Provider Side (Inventory Service):**

```typescript
import { Verifier } from '@pact-foundation/pact';
import { app } from '../../src/app';
import { setupTestDb, teardownTestDb } from '../helpers/db';

describe('Pact Verification', () => {
  let server: any;
  
  beforeAll(async () => {
    await setupTestDb();
    server = app.listen(8080);
  });
  
  afterAll(async () => {
    await teardownTestDb();
    server.close();
  });
  
  it('should validate the expectations of OrderService', async () => {
    const verifier = new Verifier({
      provider: 'InventoryService',
      providerBaseUrl: 'http://localhost:8080',
      pactUrls: [
        './pacts/orderservice-inventoryservice.json'
      ],
      stateHandlers: {
        'product exists with available inventory': async () => {
          // Set up test data
          await setupProductWithInventory('product-123', 50);
        },
        'product is out of stock': async () => {
          await setupProductWithInventory('product-123', 0);
        }
      }
    });
    
    await verifier.verifyProvider();
  });
});
```

### Pact Broker

**Publish contracts:**
```bash
# In CI/CD pipeline
npm run test:pact
npx pact-broker publish ./pacts \
  --consumer-app-version=$GIT_COMMIT \
  --broker-base-url=$PACT_BROKER_URL \
  --broker-token=$PACT_BROKER_TOKEN
```

---

## 🌍 End-to-End Testing

### What to Test

E2E tests verify complete user workflows through the entire system.

**Test:**
- Critical business flows
- Happy paths
- Key error scenarios

**Don't Test:**
- Every edge case (use unit/integration tests)
- UI details (unless needed)
- Every permutation

### Example: Order Flow

**tests/e2e/order-flow.test.ts:**
```typescript
import request from 'supertest';

describe('Complete Order Flow', () => {
  let authToken: string;
  let userId: string;
  let productId: string;
  let orderId: string;
  
  beforeAll(async () => {
    // Setup: Create test user
    const userResponse = await request('http://localhost:3000')
      .post('/api/users')
      .send({
        email: 'test@example.com',
        name: 'Test User',
        password: 'SecurePass123!'
      });
    
    userId = userResponse.body.id;
    
    // Login
    const loginResponse = await request('http://localhost:3000')
      .post('/auth/login')
      .send({
        email: 'test@example.com',
        password: 'SecurePass123!'
      });
    
    authToken = loginResponse.body.token;
    
    // Create test product
    const productResponse = await request('http://localhost:3000')
      .post('/api/products')
      .set('Authorization', `Bearer ${authToken}`)
      .send({
        name: 'Test Product',
        price: 99.99,
        stock: 100
      });
    
    productId = productResponse.body.id;
  });
  
  it('should complete full order workflow', async () => {
    // Step 1: Add to cart
    const cartResponse = await request('http://localhost:3000')
      .post('/api/cart/items')
      .set('Authorization', `Bearer ${authToken}`)
      .send({
        productId,
        quantity: 2
      })
      .expect(200);
    
    expect(cartResponse.body.items).toHaveLength(1);
    
    // Step 2: Create order
    const orderResponse = await request('http://localhost:3000')
      .post('/api/orders')
      .set('Authorization', `Bearer ${authToken}`)
      .send({
        cartId: cartResponse.body.id,
        shippingAddress: {
          street: '123 Test St',
          city: 'Test City',
          zip: '12345'
        }
      })
      .expect(201);
    
    orderId = orderResponse.body.id;
    expect(orderResponse.body.status).toBe('pending');
    expect(orderResponse.body.total).toBe(199.98);
    
    // Step 3: Process payment
    const paymentResponse = await request('http://localhost:3000')
      .post('/api/payments')
      .set('Authorization', `Bearer ${authToken}`)
      .send({
        orderId,
        paymentMethod: 'credit_card',
        cardToken: 'tok_visa'
      })
      .expect(200);
    
    expect(paymentResponse.body.status).toBe('succeeded');
    
    // Step 4: Verify order status updated
    await new Promise(resolve => setTimeout(resolve, 2000)); // Wait for async processing
    
    const updatedOrderResponse = await request('http://localhost:3000')
      .get(`/api/orders/${orderId}`)
      .set('Authorization', `Bearer ${authToken}`)
      .expect(200);
    
    expect(updatedOrderResponse.body.status).toBe('confirmed');
    
    // Step 5: Verify inventory updated
    const inventoryResponse = await request('http://localhost:3000')
      .get(`/api/inventory/${productId}`)
      .set('Authorization', `Bearer ${authToken}`)
      .expect(200);
    
    expect(inventoryResponse.body.available).toBe(98); // 100 - 2
    
    // Step 6: Verify notification sent (check logs or notification service)
    const notificationsResponse = await request('http://localhost:3000')
      .get('/api/notifications')
      .set('Authorization', `Bearer ${authToken}`)
      .expect(200);
    
    const orderNotification = notificationsResponse.body.find(
      (n: any) => n.type === 'order_confirmation' && n.orderId === orderId
    );
    expect(orderNotification).toBeDefined();
  });
  
  it('should handle payment failure gracefully', async () => {
    // Create order
    const orderResponse = await request('http://localhost:3000')
      .post('/api/orders')
      .set('Authorization', `Bearer ${authToken}`)
      .send({
        items: [{ productId, quantity: 1 }],
        shippingAddress: {
          street: '123 Test St',
          city: 'Test City',
          zip: '12345'
        }
      });
    
    const failedOrderId = orderResponse.body.id;
    
    // Attempt payment with invalid card
    await request('http://localhost:3000')
      .post('/api/payments')
      .set('Authorization', `Bearer ${authToken}`)
      .send({
        orderId: failedOrderId,
        paymentMethod: 'credit_card',
        cardToken: 'tok_chargeDeclined'
      })
      .expect(402); // Payment Required
    
    // Verify order status is failed
    const orderCheck = await request('http://localhost:3000')
      .get(`/api/orders/${failedOrderId}`)
      .set('Authorization', `Bearer ${authToken}`)
      .expect(200);
    
    expect(orderCheck.body.status).toBe('payment_failed');
    
    // Verify inventory was released
    const inventoryCheck = await request('http://localhost:3000')
      .get(`/api/inventory/${productId}`)
      .set('Authorization', `Bearer ${authToken}`)
      .expect(200);
    
    expect(inventoryCheck.body.reserved).toBe(0);
  });
});
```

---

## ⚡ Performance Testing

### Load Testing with k6

**Install k6:**
```bash
brew install k6  # macOS
# or download from https://k6.io
```

**tests/perf/order-load.js:**
```javascript
import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate, Trend } from 'k6/metrics';

// Custom metrics
const errorRate = new Rate('errors');
const orderDuration = new Trend('order_duration');

// Test configuration
export const options = {
  stages: [
    { duration: '2m', target: 50 },  // Ramp up to 50 users
    { duration: '5m', target: 50 },  // Stay at 50 users
    { duration: '2m', target: 100 }, // Ramp to 100 users
    { duration: '5m', target: 100 }, // Stay at 100 users
    { duration: '2m', target: 0 },   // Ramp down
  ],
  thresholds: {
    'http_req_duration': ['p(95)<500'], // 95% of requests should be below 500ms
    'errors': ['rate<0.05'],             // Error rate should be below 5%
    'http_req_failed': ['rate<0.01'],   // Failed requests should be below 1%
  },
};

const BASE_URL = __ENV.API_URL || 'http://localhost:3000';
let authToken;

export function setup() {
  // Login and get token
  const loginRes = http.post(`${BASE_URL}/auth/login`, JSON.stringify({
    email: 'loadtest@example.com',
    password: 'LoadTest123!'
  }), {
    headers: { 'Content-Type': 'application/json' }
  });
  
  return { token: loginRes.json('token') };
}

export default function (data) {
  const headers = {
    'Content-Type': 'application/json',
    'Authorization': `Bearer ${data.token}`
  };
  
  // Scenario: Browse products
  let res = http.get(`${BASE_URL}/api/products`, { headers });
  check(res, {
    'products loaded': (r) => r.status === 200,
    'products response time OK': (r) => r.timings.duration < 200,
  });
  
  sleep(1);
  
  // Scenario: Create order
  const orderPayload = JSON.stringify({
    items: [
      { productId: 'product-1', quantity: 2 },
      { productId: 'product-2', quantity: 1 }
    ],
    shippingAddress: {
      street: '123 Load Test St',
      city: 'Test City',
      zip: '12345'
    }
  });
  
  const startTime = new Date();
  res = http.post(`${BASE_URL}/api/orders`, orderPayload, { headers });
  const duration = new Date() - startTime;
  
  const success = check(res, {
    'order created': (r) => r.status === 201,
    'order has id': (r) => r.json('id') !== undefined,
  });
  
  errorRate.add(!success);
  orderDuration.add(duration);
  
  sleep(2);
}

export function teardown(data) {
  // Cleanup if needed
}
```

**Run test:**
```bash
k6 run tests/perf/order-load.js
k6 run --vus 100 --duration 30s tests/perf/order-load.js
```

### Performance Baselines

Establish baselines and track over time:

```bash
# Run and save results
k6 run tests/perf/order-load.js --out json=baseline-$(date +%Y%m%d).json

# Compare with previous baseline
k6 run tests/perf/order-load.js --out json=current.json
# Then analyze difference
```

---

## 🌪️ Chaos Engineering

### What is Chaos Engineering?

Intentionally inject failures to test system resilience.

**Test:**
- Service crashes
- Network latency/failures
- Resource exhaustion
- Data corruption

### Chaos Scenarios

**1. Kill Service Pod:**
```bash
#!/bin/bash
# tests/chaos/kill-service.sh

echo "Starting chaos test: Killing order-service pod"

# Get random pod
POD=$(kubectl get pods -l app=order-service -o jsonpath='{.items[0].metadata.name}')

echo "Killing pod: $POD"
kubectl delete pod $POD

echo "Waiting 30 seconds for system to recover..."
sleep 30

echo "Running health checks..."
curl http://api-gateway/health
```

**2. Network Latency Injection:**
```bash
# Add 200ms latency to payment-service
kubectl exec -it payment-service-pod -- tc qdisc add dev eth0 root netem delay 200ms

# Remove latency
kubectl exec -it payment-service-pod -- tc qdisc del dev eth0 root
```

**3. Database Connection Pool Exhaustion:**
```typescript
// tests/chaos/db-pool-exhaustion.test.ts
describe('Database Pool Exhaustion', () => {
  it('should handle pool exhaustion gracefully', async () => {
    const promises = [];
    
    // Create more connections than pool size
    for (let i = 0; i < 100; i++) {
      promises.push(
        request(app)
          .get('/api/users')
          .timeout(5000)
      );
    }
    
    const results = await Promise.allSettled(promises);
    
    // Some should succeed, even under stress
    const successful = results.filter(r => r.status === 'fulfilled');
    expect(successful.length).toBeGreaterThan(0);
    
    // Should not crash the service
    const healthCheck = await request(app).get('/health');
    expect(healthCheck.status).toBe(200);
  });
});
```

**4. Message Queue Failure:**
```typescript
describe('Message Queue Failure', () => {
  it('should queue messages locally when Kafka is down', async () => {
    // Stop Kafka
    await stopKafka();
    
    // Try to create order
    const response = await request(app)
      .post('/api/orders')
      .send(orderData)
      .expect(201);
    
    expect(response.body.status).toBe('pending');
    
    // Restart Kafka
    await startKafka();
    await sleep(5000);
    
    // Verify message was eventually published
    const messages = await consumeKafkaMessages('orders');
    expect(messages.some(m => m.orderId === response.body.id)).toBe(true);
  });
});
```

### Chaos Testing Tools

- **Chaos Mesh** - Kubernetes chaos engineering platform
- **Litmus** - Cloud-native chaos engineering framework
- **Gremlin** - Commercial chaos engineering platform
- **Pumba** - Docker chaos testing tool

---

## 🔐 Security Testing

### 1. Dependency Scanning

```bash
# npm audit
npm audit
npm audit fix

# Snyk
npx snyk test
npx snyk monitor

# OWASP Dependency Check
dependency-check --project MyProject --scan ./
```

### 2. Container Scanning

```bash
# Trivy
trivy image user-service:v1

# Grype
grype user-service:v1

# Docker Scout
docker scout cves user-service:v1
```

### 3. Security Test Cases

**tests/security/auth.security.test.ts:**
```typescript
describe('Authentication Security', () => {
  it('should reject SQL injection in login', async () => {
    const response = await request(app)
      .post('/auth/login')
      .send({
        email: "admin' OR '1'='1",
        password: "anything"
      })
      .expect(401);
  });
  
  it('should reject XSS in user input', async () => {
    const response = await request(app)
      .post('/api/users')
      .send({
        name: '<script>alert("XSS")</script>',
        email: 'test@example.com'
      });
    
    expect(response.body.name).not.toContain('<script>');
  });
  
  it('should enforce rate limiting', async () => {
    const requests = [];
    for (let i = 0; i < 20; i++) {
      requests.push(
        request(app).post('/auth/login').send({
          email: 'test@example.com',
          password: 'wrong'
        })
      );
    }
    
    const responses = await Promise.all(requests);
    const rateLimited = responses.some(r => r.status === 429);
    expect(rateLimited).toBe(true);
  });
});
```

---

## 📁 Test Organization

### Folder Structure

```
project/
├── src/
│   ├── services/
│   ├── controllers/
│   └── utils/
├── tests/
│   ├── unit/
│   │   ├── services/
│   │   │   ├── order.service.test.ts
│   │   │   └── user.service.test.ts
│   │   └── utils/
│   │       └── validation.test.ts
│   ├── integration/
│   │   ├── api/
│   │   │   ├── order.api.test.ts
│   │   │   └── user.api.test.ts
│   │   └── db/
│   │       └── repository.test.ts
│   ├── contracts/
│   │   ├── consumer/
│   │   │   └── inventory.pact.test.ts
│   │   └── provider/
│   │       └── verify.test.ts
│   ├── e2e/
│   │   ├── order-flow.test.ts
│   │   └── user-registration.test.ts
│   ├── perf/
│   │   ├── order-load.js
│   │   └── product-browse.js
│   ├── chaos/
│   │   ├── kill-service.sh
│   │   └── network-partition.test.ts
│   ├── security/
│   │   ├── auth.security.test.ts
│   │   └── injection.test.ts
│   └── helpers/
│       ├── db.ts
│       ├── fixtures.ts
│       └── test-server.ts
└── jest.config.js
```

---

## 🔄 CI/CD Integration

### GitHub Actions Workflow

**.github/workflows/test.yml:**
```yaml
name: Test Suite

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]

jobs:
  unit-tests:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup Node.js
        uses: actions/setup-node@v3
        with:
          node-version: '18'
          cache: 'npm'
      
      - name: Install dependencies
        run: npm ci
      
      - name: Run unit tests
        run: npm run test:unit
      
      - name: Upload coverage
        uses: codecov/codecov-action@v3
        with:
          files: ./coverage/lcov.info

  integration-tests:
    runs-on: ubuntu-latest
    services:
      postgres:
        image: postgres:15
        env:
          POSTGRES_USER: test
          POSTGRES_PASSWORD: test
          POSTGRES_DB: testdb
        options: >-
          --health-cmd pg_isready
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5
        ports:
          - 5432:5432
      
      redis:
        image: redis:7
        options: >-
          --health-cmd "redis-cli ping"
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5
        ports:
          - 6379:6379
    
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup Node.js
        uses: actions/setup-node@v3
        with:
          node-version: '18'
          cache: 'npm'
      
      - name: Install dependencies
        run: npm ci
      
      - name: Run integration tests
        run: npm run test:integration
        env:
          DATABASE_URL: postgresql://test:test@localhost:5432/testdb
          REDIS_URL: redis://localhost:6379

  e2e-tests:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup Node.js
        uses: actions/setup-node@v3
        with:
          node-version: '18'
      
      - name: Start services with Docker Compose
        run: docker-compose -f docker-compose.test.yml up -d
      
      - name: Wait for services
        run: |
          timeout 60 bash -c 'until curl -f http://localhost:3000/health; do sleep 2; done'
      
      - name: Run E2E tests
        run: npm run test:e2e
      
      - name: Collect logs on failure
        if: failure()
        run: docker-compose -f docker-compose.test.yml logs

  contract-tests:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup Node.js
        uses: actions/setup-node@v3
        with:
          node-version: '18'
      
      - name: Install dependencies
        run: npm ci
      
      - name: Run contract tests
        run: npm run test:pact
      
      - name: Publish contracts
        if: github.ref == 'refs/heads/main'
        run: |
          npx pact-broker publish ./pacts \
            --consumer-app-version=${{ github.sha }} \
            --broker-base-url=${{ secrets.PACT_BROKER_URL }} \
            --broker-token=${{ secrets.PACT_BROKER_TOKEN }}

  security-tests:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Run npm audit
        run: npm audit --audit-level=moderate
      
      - name: Run Trivy scan
        uses: aquasecurity/trivy-action@master
        with:
          scan-type: 'fs'
          scan-ref: '.'
          format: 'sarif'
          output: 'trivy-results.sarif'
      
      - name: Upload Trivy results
        uses: github/codeql-action/upload-sarif@v2
        with:
          sarif_file: 'trivy-results.sarif'
```

---

## 🎭 Mocking Strategies

### Mock External APIs

```typescript
import nock from 'nock';

describe('Payment Service Integration', () => {
  beforeEach(() => {
    // Mock Stripe API
    nock('https://api.stripe.com')
      .post('/v1/payment_intents')
      .reply(200, {
        id: 'pi_test_123',
        status: 'succeeded',
        amount: 10000
      });
  });
  
  afterEach(() => {
    nock.cleanAll();
  });
  
  it('should process payment via Stripe', async () => {
    const result = await paymentService.processPayment({
      amount: 100,
      currency: 'usd',
      paymentMethod: 'pm_card_visa'
    });
    
    expect(result.success).toBe(true);
    expect(result.transactionId).toBe('pi_test_123');
  });
});
```

### Mock Message Queue

```typescript
class MockKafkaProducer {
  private messages: any[] = [];
  
  async send(message: any) {
    this.messages.push(message);
  }
  
  getMessages() {
    return this.messages;
  }
  
  clear() {
    this.messages = [];
  }
}

// In tests
let mockProducer: MockKafkaProducer;

beforeEach(() => {
  mockProducer = new MockKafkaProducer();
  // Inject mock
});

it('should publish order event', async () => {
  await orderService.createOrder(orderData);
  
  const messages = mockProducer.getMessages();
  expect(messages).toHaveLength(1);
  expect(messages[0].topic).toBe('orders');
});
```

---

## 📊 Code Coverage

### Coverage Goals

| Type | Target | Minimum |
|------|--------|---------|
| **Statements** | 80% | 70% |
| **Branches** | 75% | 65% |
| **Functions** | 80% | 70% |
| **Lines** | 80% | 70% |

### Generate Coverage Reports

```bash
# Run tests with coverage
npm run test:coverage

# View HTML report
open coverage/lcov-report/index.html

# Check coverage thresholds
npm run test:coverage -- --coverageThreshold='{"global":{"lines":70}}'
```

### Coverage Configuration

**jest.config.js:**
```javascript
module.exports = {
  collectCoverage: true,
  collectCoverageFrom: [
    'src/**/*.ts',
    '!src/**/*.test.ts',
    '!src/**/*.spec.ts',
    '!src/index.ts',
    '!src/types/**'
  ],
  coverageThreshold: {
    global: {
      branches: 70,
      functions: 70,
      lines: 70,
      statements: 70
    },
    // Per-file thresholds for critical files
    './src/services/payment.service.ts': {
      branches: 90,
      functions: 90,
      lines: 90,
      statements: 90
    }
  },
  coverageReporters: ['text', 'lcov', 'html', 'json-summary']
};
```

---

## ✅ Testing Best Practices

### DO:
- ✅ Write tests as you code (TDD)
- ✅ Test behavior, not implementation
- ✅ Use descriptive test names
- ✅ Follow AAA pattern (Arrange, Act, Assert)
- ✅ Keep tests independent and isolated
- ✅ Use test data builders/factories
- ✅ Test edge cases and error paths
- ✅ Run tests in CI/CD
- ✅ Keep tests fast
- ✅ Review test coverage regularly

### DON'T:
- ❌ Test implementation details
- ❌ Create test interdependencies
- ❌ Use production data
- ❌ Ignore flaky tests
- ❌ Skip testing error scenarios
- ❌ Over-mock (mock only external dependencies)
- ❌ Write tests just for coverage
- ❌ Test framework code
- ❌ Commit commented-out tests
- ❌ Use magic numbers without explanation

### Test Naming

```typescript
// ❌ Bad
it('test1', () => {});
it('works', () => {});

// ✅ Good
it('should create order when valid data provided', () => {});
it('should reject order when inventory insufficient', () => {});
it('should return 404 when user not found', () => {});
```

### AAA Pattern

```typescript
it('should calculate order total with discount', () => {
  // Arrange
  const items = [
    { price: 10, quantity: 2 },
    { price: 5, quantity: 3 }
  ];
  const discountCode = 'SAVE10';
  
  // Act
  const total = calculateTotal(items, discountCode);
  
  // Assert
  expect(total).toBe(31.50); // (20 + 15) * 0.9
});
```

---

## 📋 Testing Checklist

### Per Service
- [ ] Unit tests for business logic (≥70% coverage)
- [ ] Integration tests for API endpoints
- [ ] Integration tests for database operations
- [ ] Contract tests for service dependencies
- [ ] Error handling tests
- [ ] Edge case tests
- [ ] Validation tests
- [ ] Authentication/Authorization tests
- [ ] Test data cleanup after each test

### E2E
- [ ] Critical user flow tests
- [ ] Happy path scenarios
- [ ] Error recovery scenarios
- [ ] Payment flow tests
- [ ] Order lifecycle tests

### Performance
- [ ] Load tests with k6
- [ ] Performance baselines established
- [ ] Stress tests for critical endpoints
- [ ] Database query performance tests

### Chaos
- [ ] Service failure scenarios
- [ ] Network failure scenarios
- [ ] Database connection failures
- [ ] Message queue failures
- [ ] Resource exhaustion tests

### Security
- [ ] npm audit in CI
- [ ] Container scanning in CI
- [ ] SQL injection tests
- [ ] XSS prevention tests
- [ ] Rate limiting tests
- [ ] Authentication tests
- [ ] Authorization tests

### CI/CD
- [ ] Tests run on every commit
- [ ] Coverage reported
- [ ] Tests run in isolated environments
- [ ] Test failures block deployment
- [ ] Performance tests in staging

---

## 📚 Additional Resources

### Tools
- [Jest](https://jestjs.io/) - JavaScript testing framework
- [Supertest](https://github.com/visionmedia/supertest) - HTTP assertion library
- [Pact](https://pact.io/) - Contract testing framework
- [k6](https://k6.io/) - Performance testing tool
- [Testcontainers](https://www.testcontainers.org/) - Docker containers for testing
- [nock](https://github.com/nock/nock) - HTTP mocking library

### Learning Resources
- [Testing JavaScript](https://testingjavascript.com/) - Kent C. Dodds course
- [Growing Object-Oriented Software, Guided by Tests](http://www.growing-object-oriented-software.com/) - Book
- [The Practical Test Pyramid](https://martinfowler.com/articles/practical-test-pyramid.html) - Martin Fowler article

---

**Remember:** Tests are not just about catching bugs—they're documentation, design feedback, and confidence builders. Invest in good tests!

