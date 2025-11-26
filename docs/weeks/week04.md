# Week 4 – Databases & Distributed Transactions

**🎯 Goal:** Master distributed data management patterns

**⏱️ Time:** 12-18 hours (2-4 hours/day)  
**📊 Difficulty:** ⭐⭐⭐⭐⭐ (Most challenging week - take your time!)

---

## 📚 Overview

This is arguably the **most complex week** in the roadmap. You'll learn:
- Database per service pattern
- Managing distributed transactions with Sagas
- Transactional Outbox pattern
- CQRS (Command Query Responsibility Segregation)
- Event Sourcing fundamentals
- Eventual consistency trade-offs

**⚠️ Important:** These patterns solve real distributed systems problems. Don't skip the theory!

---

## 📅 Daily Breakdown

### Day 1 – Database Per Service & Polyglot Persistence (2-3 hours)

**Learning Objectives:**
- Understand why each service needs its own database
- Choose appropriate databases for different use cases
- Implement database isolation
- Understand trade-offs

**Activities:**

📖 **Read:** (60 min)
- [Database per Service](https://microservices.io/patterns/data/database-per-service.html)
- [Polyglot Persistence](https://martinfowler.com/bliki/PolyglotPersistence.html)
- [CAP Theorem Explained](https://www.ibm.com/topics/cap-theorem)

🎯 **Task 1:** Database Selection Exercise (45 min)

For each service, choose the right database:

**User Service:**
- **Need:** ACID transactions, relationships
- **Choice:** PostgreSQL
- **Why:** Relational data (users, profiles, addresses)

**Product Service:**
- **Need:** Fast reads, flexible schema
- **Choice:** MongoDB
- **Why:** Product catalogs with varying attributes

**Inventory Service:**
- **Need:** High-write throughput, simple key-value
- **Choice:** PostgreSQL with optimistic locking
- **Why:** Need ACID for inventory counts

**Session Service:**
- **Need:** TTL, fast read/write, caching
- **Choice:** Redis
- **Why:** Session data, temporary, needs expiration

**Search Service:**
- **Need:** Full-text search, aggregations
- **Choice:** Elasticsearch
- **Why:** Product search and filtering

**Analytics Service:**
- **Need:** Time-series data, aggregations
- **Choice:** TimescaleDB or InfluxDB
- **Why:** Event tracking and metrics

🎯 **Task 2:** Setup Databases (45 min)

**docker-compose.yml:**
```yaml
version: '3.8'

services:
  postgres-user:
    image: postgres:15-alpine
    container_name: user-db
    environment:
      POSTGRES_DB: userdb
      POSTGRES_USER: userservice
      POSTGRES_PASSWORD: password123
    ports:
      - "5432:5432"
    volumes:
      - user-db-data:/var/lib/postgresql/data

  postgres-order:
    image: postgres:15-alpine
    container_name: order-db
    environment:
      POSTGRES_DB: orderdb
      POSTGRES_USER: orderservice
      POSTGRES_PASSWORD: password123
    ports:
      - "5433:5432"
    volumes:
      - order-db-data:/var/lib/postgresql/data

  mongodb:
    image: mongo:7-jammy
    container_name: product-db
    environment:
      MONGO_INITDB_ROOT_USERNAME: admin
      MONGO_INITDB_ROOT_PASSWORD: password123
    ports:
      - "27017:27017"
    volumes:
      - mongo-data:/data/db

  redis:
    image: redis:7-alpine
    container_name: session-cache
    ports:
      - "6379:6379"
    volumes:
      - redis-data:/data

volumes:
  user-db-data:
  order-db-data:
  mongo-data:
  redis-data:
```

```bash
docker-compose up -d
```

🎯 **Task 3:** Document Database Choices (30 min)

Create `docs/database-decisions.md`:
```markdown
# Database Architecture Decisions

## Per-Service Database Strategy

### User Service - PostgreSQL
**Access Patterns:**
- User CRUD operations
- Authentication queries
- Profile lookups

**Why PostgreSQL:**
- Need ACID transactions
- Relational data (users, addresses, roles)
- Strong consistency required

### Product Service - MongoDB
**Access Patterns:**
- Product catalog browsing
- Search and filters
- Flexible attributes

**Why MongoDB:**
- Schema flexibility (products vary)
- Fast reads
- JSON-like documents match domain

[... continue for all services]

## Anti-Patterns Avoided
❌ Shared database across services
❌ Direct database access between services
❌ Database integration pattern
```

💡 **Key Insight:** Each service owns its data. Never access another service's database directly!

---

### Day 2 – Transactional Outbox Pattern (3-4 hours)

**Learning Objectives:**
- Solve dual-write problem
- Implement transactional outbox
- Create reliable message publishing
- Handle failure scenarios

**Activities:**

📖 **Read:** (45 min)
- [Transactional Outbox Pattern](https://microservices.io/patterns/data/transactional-outbox.html)
- [Dual Write Problem](https://thorben-janssen.com/dual-writes/)
- [Event-Driven Architecture](https://martinfowler.com/articles/201701-event-driven.html)

🎯 **Task 1:** Understand the Problem (30 min)

**Dual Write Problem:**
```typescript
// ❌ WRONG: Two separate writes (can fail between them)
async function createOrder(order: Order) {
  // Write 1: Save to database
  await db.orders.insert(order);
  
  // Write 2: Publish event
  // What if this fails? Or app crashes?
  await kafka.publish('OrderCreated', order);
}

// If Kafka publish fails, we have:
// - Order in database
// - No event published
// - Other services don't know about the order!
```

**Solution: Transactional Outbox**
```typescript
// ✅ CORRECT: Single transaction with outbox
async function createOrder(order: Order) {
  await db.transaction(async (tx) => {
    // Write 1: Save order
    await tx.orders.insert(order);
    
    // Write 2: Save event to outbox (same transaction)
    await tx.outbox.insert({
      aggregateId: order.id,
      eventType: 'OrderCreated',
      payload: JSON.stringify(order),
      createdAt: new Date(),
    });
  });
  // Separate process publishes from outbox to Kafka
}
```

🎯 **Task 2:** Implement Outbox Pattern (120 min)

**Database Schema:**
```sql
-- orders table
CREATE TABLE orders (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL,
  status VARCHAR(50) NOT NULL,
  total DECIMAL(10,2) NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- outbox table
CREATE TABLE outbox (
  id SERIAL PRIMARY KEY,
  aggregate_type VARCHAR(100) NOT NULL,
  aggregate_id VARCHAR(255) NOT NULL,
  event_type VARCHAR(100) NOT NULL,
  payload JSONB NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  processed_at TIMESTAMP NULL,
  published BOOLEAN DEFAULT FALSE
);

CREATE INDEX idx_outbox_processed ON outbox(processed_at, published);
```

**Order Service with Outbox:**
```typescript
// src/services/order.service.ts
import { Pool } from 'pg';

export class OrderService {
  constructor(private db: Pool) {}

  async createOrder(userId: string, items: any[]) {
    const client = await this.db.connect();
    
    try {
      await client.query('BEGIN');

      // Create order
      const orderResult = await client.query(
        `INSERT INTO orders (id, user_id, status, total, created_at)
         VALUES ($1, $2, $3, $4, NOW())
         RETURNING *`,
        [generateId(), userId, 'PENDING', calculateTotal(items)]
      );
      
      const order = orderResult.rows[0];

      // Insert event into outbox
      await client.query(
        `INSERT INTO outbox (aggregate_type, aggregate_id, event_type, payload)
         VALUES ($1, $2, $3, $4)`,
        [
          'Order',
          order.id,
          'OrderCreated',
          JSON.stringify({
            orderId: order.id,
            userId: order.user_id,
            items,
            total: order.total,
            timestamp: new Date().toISOString(),
          }),
        ]
      );

      await client.query('COMMIT');
      
      return order;
    } catch (error) {
      await client.query('ROLLBACK');
      throw error;
    } finally {
      client.release();
    }
  }
}
```

**Outbox Publisher (Separate Process):**
```typescript
// src/workers/outbox-publisher.ts
import { Pool } from 'pg';
import { KafkaProducer } from '../kafka/producer';

export class OutboxPublisher {
  private isRunning = false;
  private pollInterval = 1000; // 1 second

  constructor(
    private db: Pool,
    private kafka: KafkaProducer
  ) {}

  async start() {
    this.isRunning = true;
    console.log('Outbox publisher started');

    while (this.isRunning) {
      try {
        await this.publishPendingEvents();
        await this.sleep(this.pollInterval);
      } catch (error) {
        console.error('Error publishing outbox events:', error);
        await this.sleep(this.pollInterval);
      }
    }
  }

  async publishPendingEvents() {
    const client = await this.db.connect();

    try {
      // Get unpublished events (with row locking)
      const result = await client.query(
        `SELECT * FROM outbox
         WHERE published = FALSE
         ORDER BY created_at
         LIMIT 100
         FOR UPDATE SKIP LOCKED`
      );

      for (const event of result.rows) {
        try {
          // Publish to Kafka
          await this.kafka.send(
            this.getTopicName(event.aggregate_type),
            {
              type: event.event_type,
              data: JSON.parse(event.payload),
            },
            event.aggregate_id
          );

          // Mark as published
          await client.query(
            `UPDATE outbox
             SET published = TRUE, processed_at = NOW()
             WHERE id = $1`,
            [event.id]
          );

          console.log(`Published event ${event.id}: ${event.event_type}`);
        } catch (error) {
          console.error(`Failed to publish event ${event.id}:`, error);
          // Event stays unpublished, will retry on next poll
        }
      }
    } finally {
      client.release();
    }
  }

  private getTopicName(aggregateType: string): string {
    return `${aggregateType.toLowerCase()}s`;
  }

  private sleep(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms));
  }

  stop() {
    this.isRunning = false;
    console.log('Outbox publisher stopped');
  }
}

// Usage
const publisher = new OutboxPublisher(db, kafka);
await publisher.start();
```

🎯 **Task 3:** Test Failure Scenarios (30 min)

```typescript
// test-outbox.ts
import { OrderService } from './services/order.service';

async function testOutboxReliability() {
  const orderService = new OrderService(db);

  // Test 1: Normal case
  console.log('Test 1: Create order normally');
  const order1 = await orderService.createOrder('user-123', [
    { productId: 'prod-1', quantity: 2 },
  ]);
  console.log('Order created:', order1.id);
  
  // Wait for outbox publisher
  await new Promise(resolve => setTimeout(resolve, 2000));
  
  // Verify event was published
  const outbox1 = await db.query(
    'SELECT * FROM outbox WHERE aggregate_id = $1',
    [order1.id]
  );
  console.log('Published:', outbox1.rows[0].published); // Should be true

  // Test 2: Kill Kafka mid-process
  console.log('\nTest 2: Simulate Kafka failure');
  // Stop Kafka: docker-compose stop kafka
  const order2 = await orderService.createOrder('user-456', [
    { productId: 'prod-2', quantity: 1 },
  ]);
  console.log('Order created:', order2.id);
  
  // Event should be in outbox but not published
  const outbox2 = await db.query(
    'SELECT * FROM outbox WHERE aggregate_id = $1',
    [order2.id]
  );
  console.log('Published:', outbox2.rows[0].published); // Should be false
  
  // Start Kafka: docker-compose start kafka
  // Wait for publisher to retry
  await new Promise(resolve => setTimeout(resolve, 5000));
  
  // Check again
  const outbox2Updated = await db.query(
    'SELECT * FROM outbox WHERE aggregate_id = $1',
    [order2.id]
  );
  console.log('Published (after retry):', outbox2Updated.rows[0].published); // Should be true
}
```

📝 **Create Sequence Diagram:**
```markdown
# Outbox Pattern Sequence

```
Client          Order Service       Database        Outbox Publisher    Kafka
  |                   |                  |                  |              |
  |-- Create Order -->|                  |                  |              |
  |                   |--- BEGIN TX ---->|                  |              |
  |                   |--- Insert Order->|                  |              |
  |                   |--- Insert Outbox>|                  |              |
  |                   |--- COMMIT ------>|                  |              |
  |<-- 201 Created ---|                  |                  |              |
  |                   |                  |                  |              |
  |                   |                  |<-- Poll Outbox --|              |
  |                   |                  |--- Events ------>|              |
  |                   |                  |                  |-- Publish -->|
  |                   |                  |<-- Mark Published|              |
```
```

💡 **Key Insight:** Outbox pattern guarantees at-least-once delivery. Services must be idempotent!

---

### Day 3 – Saga Pattern (3-4 hours)

**Learning Objectives:**
- Implement Saga choreography
- Design compensation logic
- Handle distributed transaction failures
- Understand Saga orchestration vs choreography

**Activities:**

📖 **Read:** (60 min)
- [Saga Pattern](https://microservices.io/patterns/data/saga.html)
- [Saga Orchestration vs Choreography](https://developers.redhat.com/articles/2021/09/21/distributed-transaction-patterns-microservices-compared)
- [Compensating Transactions](https://docs.microsoft.com/en-us/azure/architecture/patterns/compensating-transaction)

🎯 **Task 1:** Design Order Saga (45 min)

**Scenario:** User places order
1. Create order (PENDING)
2. Reserve inventory
3. Process payment
4. Update order (CONFIRMED) / Trigger shipping

**Failure Scenarios:**
- Inventory not available → Cancel order
- Payment fails → Release inventory, Cancel order
- Shipping unavailable → Refund payment, Release inventory, Cancel order

**Saga Flow Diagram:**
```markdown
Happy Path:
[Order Created (PENDING)] 
  → [Inventory Reserved] 
  → [Payment Processed] 
  → [Order Confirmed] 
  → [Shipping Initiated]

Failure Path (Payment Fails):
[Order Created (PENDING)] 
  → [Inventory Reserved] 
  → [Payment FAILED]
  → [Inventory Released] (compensation)
  → [Order Cancelled] (compensation)
```

🎯 **Task 2:** Implement Saga Choreography (120 min)

**Order Service:**
```typescript
// src/services/order-saga.service.ts
export class OrderSagaService {
  constructor(
    private db: Pool,
    private kafka: KafkaProducer
  ) {}

  async createOrder(userId: string, items: any[]) {
    const client = await this.db.connect();

    try {
      await client.query('BEGIN');

      // Step 1: Create order in PENDING state
      const order = await client.query(
        `INSERT INTO orders (id, user_id, status, total)
         VALUES ($1, $2, $3, $4)
         RETURNING *`,
        [generateId(), userId, 'PENDING', calculateTotal(items)]
      );

      // Publish OrderCreated event (via outbox)
      await client.query(
        `INSERT INTO outbox (aggregate_type, aggregate_id, event_type, payload)
         VALUES ($1, $2, $3, $4)`,
        [
          'Order',
          order.rows[0].id,
          'OrderCreated',
          JSON.stringify({
            orderId: order.rows[0].id,
            userId,
            items,
            total: order.rows[0].total,
          }),
        ]
      );

      await client.query('COMMIT');
      return order.rows[0];
    } catch (error) {
      await client.query('ROLLBACK');
      throw error;
    } finally {
      client.release();
    }
  }

  // Handle saga events
  async handleInventoryReserved(event: any) {
    console.log('Inventory reserved:', event);
    // Order stays PENDING, waiting for payment
  }

  async handleInventoryReservationFailed(event: any) {
    console.log('Inventory reservation failed:', event);
    // Compensate: Cancel order
    await this.cancelOrder(event.orderId, 'INVENTORY_UNAVAILABLE');
  }

  async handlePaymentProcessed(event: any) {
    console.log('Payment processed:', event);
    // Confirm order
    await this.confirmOrder(event.orderId);
  }

  async handlePaymentFailed(event: any) {
    console.log('Payment failed:', event);
    // Compensate: Release inventory, cancel order
    await this.publishCompensation('ReleaseInventory', {
      orderId: event.orderId,
      items: event.items,
    });
    await this.cancelOrder(event.orderId, 'PAYMENT_FAILED');
  }

  private async confirmOrder(orderId: string) {
    await this.db.query(
      `UPDATE orders SET status = $1, updated_at = NOW()
       WHERE id = $2`,
      ['CONFIRMED', orderId]
    );

    // Publish OrderConfirmed event
    await this.publishEvent('OrderConfirmed', { orderId });
  }

  private async cancelOrder(orderId: string, reason: string) {
    await this.db.query(
      `UPDATE orders SET status = $1, cancellation_reason = $2, updated_at = NOW()
       WHERE id = $3`,
      ['CANCELLED', reason, orderId]
    );

    // Publish OrderCancelled event
    await this.publishEvent('OrderCancelled', { orderId, reason });
  }

  private async publishEvent(eventType: string, data: any) {
    await this.db.query(
      `INSERT INTO outbox (aggregate_type, aggregate_id, event_type, payload)
       VALUES ($1, $2, $3, $4)`,
      ['Order', data.orderId, eventType, JSON.stringify(data)]
    );
  }

  private async publishCompensation(eventType: string, data: any) {
    await this.publishEvent(eventType, data);
  }
}
```

**Inventory Service:**
```typescript
// Inventory Service - Saga Participant
export class InventorySagaService {
  async handleOrderCreated(event: any) {
    const { orderId, items } = event;

    try {
      // Check inventory availability
      const available = await this.checkAvailability(items);

      if (available) {
        // Reserve inventory
        await this.reserveItems(orderId, items);
        
        // Publish success event
        await this.publishEvent('InventoryReserved', {
          orderId,
          items,
          reservationId: generateId(),
        });
      } else {
        // Publish failure event
        await this.publishEvent('InventoryReservationFailed', {
          orderId,
          reason: 'INSUFFICIENT_STOCK',
        });
      }
    } catch (error) {
      await this.publishEvent('InventoryReservationFailed', {
        orderId,
        reason: error.message,
      });
    }
  }

  async handleReleaseInventory(event: any) {
    // Compensation: Release reserved inventory
    const { orderId, items } = event;
    await this.releaseReservation(orderId);
    console.log(`Inventory released for order ${orderId}`);
  }

  private async reserveItems(orderId: string, items: any[]) {
    for (const item of items) {
      await this.db.query(
        `UPDATE inventory
         SET reserved = reserved + $1
         WHERE product_id = $2`,
        [item.quantity, item.productId]
      );

      // Create reservation record
      await this.db.query(
        `INSERT INTO reservations (order_id, product_id, quantity, created_at)
         VALUES ($1, $2, $3, NOW())`,
        [orderId, item.productId, item.quantity]
      );
    }
  }

  private async releaseReservation(orderId: string) {
    // Get reservation
    const result = await this.db.query(
      'SELECT * FROM reservations WHERE order_id = $1',
      [orderId]
    );

    for (const reservation of result.rows) {
      await this.db.query(
        `UPDATE inventory
         SET reserved = reserved - $1
         WHERE product_id = $2`,
        [reservation.quantity, reservation.product_id]
      );
    }

    // Delete reservation
    await this.db.query(
      'DELETE FROM reservations WHERE order_id = $1',
      [orderId]
    );
  }
}
```

**Payment Service:**
```typescript
// Payment Service - Saga Participant
export class PaymentSagaService {
  async handleInventoryReserved(event: any) {
    const { orderId, total } = event;

    try {
      // Process payment (call external payment gateway)
      const payment = await this.processPayment({
        orderId,
        amount: total,
      });

      // Publish success event
      await this.publishEvent('PaymentProcessed', {
        orderId,
        paymentId: payment.id,
        amount: total,
      });
    } catch (error) {
      // Publish failure event
      await this.publishEvent('PaymentFailed', {
        orderId,
        reason: error.message,
      });
    }
  }

  async handleOrderCancelled(event: any) {
    // Compensation: Refund payment if exists
    const payment = await this.findPayment(event.orderId);
    
    if (payment && payment.status === 'COMPLETED') {
      await this.refundPayment(payment.id);
      console.log(`Payment refunded for order ${event.orderId}`);
    }
  }
}
```

🎯 **Task 3:** Create Saga Flow Documentation (30 min)

```markdown
# Order Saga Flow

## Happy Path

1. **Order Service** → Publishes `OrderCreated`
2. **Inventory Service** → Reserves items → Publishes `InventoryReserved`
3. **Payment Service** → Processes payment → Publishes `PaymentProcessed`
4. **Order Service** → Confirms order → Publishes `OrderConfirmed`
5. **Shipping Service** → Initiates shipping

## Failure Scenarios

### Scenario 1: Insufficient Inventory

1. Order Service → `OrderCreated`
2. Inventory Service → Check fails → `InventoryReservationFailed`
3. Order Service → Compensation → `OrderCancelled`

### Scenario 2: Payment Failure

1. Order Service → `OrderCreated`
2. Inventory Service → `InventoryReserved`
3. Payment Service → Payment fails → `PaymentFailed`
4. Inventory Service → Compensation → Release inventory
5. Order Service → Compensation → `OrderCancelled`

### Scenario 3: Shipping Unavailable

1. Order Service → `OrderCreated`
2. Inventory Service → `InventoryReserved`
3. Payment Service → `PaymentProcessed`
4. Shipping Service → No capacity → `ShippingUnavailable`
5. Payment Service → Compensation → Refund
6. Inventory Service → Compensation → Release
7. Order Service → Compensation → `OrderCancelled`

## Compensation Order

When failure occurs at step N:
- Compensate steps N-1, N-2, ..., 1 in reverse order
- Each service handles its own compensation
- Idempotency is critical!

## State Transitions

```
Order States:
PENDING → CONFIRMED → SHIPPED → DELIVERED
        ↓
     CANCELLED
```

## Idempotency Strategy

- Use idempotency keys
- Check if operation already performed
- Return previous result if duplicate
```

---

### Day 4 – CQRS Pattern (2-3 hours)

**Learning Objectives:**
- Separate read and write models
- Implement command and query handlers
- Understand eventual consistency in reads
- Optimize queries independently

**Activities:**

📖 **Read:** (45 min)
- [CQRS Pattern](https://martinfowler.com/bliki/CQRS.html)
- [CQRS by Microsoft](https://docs.microsoft.com/en-us/azure/architecture/patterns/cqrs)
- [When to Use CQRS](https://www.eventstore.com/blog/when-to-use-cqrs)

🎯 **Task 1:** Implement CQRS for Product Service (90 min)

**Command Side (Write Model):**
```typescript
// src/commands/product.commands.ts
export interface CreateProductCommand {
  name: string;
  description: string;
  price: number;
  category: string;
}

export class ProductCommandHandler {
  constructor(
    private db: Pool,
    private eventBus: EventBus
  ) {}

  async handleCreateProduct(command: CreateProductCommand) {
    const productId = generateId();

    // Write to main database
    await this.db.query(
      `INSERT INTO products (id, name, description, price, category, created_at)
       VALUES ($1, $2, $3, $4, $5, NOW())`,
      [productId, command.name, command.description, command.price, command.category]
    );

    // Publish event
    await this.eventBus.publish('ProductCreated', {
      productId,
      ...command,
      timestamp: new Date().toISOString(),
    });

    return { productId };
  }

  async handleUpdateProduct(productId: string, command: Partial<CreateProductCommand>) {
    await this.db.query(
      `UPDATE products
       SET name = COALESCE($2, name),
           description = COALESCE($3, description),
           price = COALESCE($4, price),
           category = COALESCE($5, category),
           updated_at = NOW()
       WHERE id = $1`,
      [productId, command.name, command.description, command.price, command.category]
    );

    await this.eventBus.publish('ProductUpdated', {
      productId,
      changes: command,
      timestamp: new Date().toISOString(),
    });
  }
}
```

**Query Side (Read Model):**
```typescript
// src/queries/product.queries.ts
export interface ProductQuery {
  page?: number;
  limit?: number;
  category?: string;
  minPrice?: number;
  maxPrice?: number;
  searchTerm?: string;
}

export class ProductQueryHandler {
  constructor(private readDb: any) {} // Could be different DB!

  async getProductById(id: string) {
    // Read from optimized read model
    const product = await this.readDb.products.findOne({ _id: id });
    return product;
  }

  async searchProducts(query: ProductQuery) {
    const filter: any = {};

    if (query.category) {
      filter.category = query.category;
    }

    if (query.minPrice || query.maxPrice) {
      filter.price = {};
      if (query.minPrice) filter.price.$gte = query.minPrice;
      if (query.maxPrice) filter.price.$lte = query.maxPrice;
    }

    if (query.searchTerm) {
      filter.$text = { $search: query.searchTerm };
    }

    const products = await this.readDb.products
      .find(filter)
      .skip((query.page || 0) * (query.limit || 10))
      .limit(query.limit || 10)
      .toArray();

    return products;
  }

  async getProductsByCategory(category: string) {
    // Optimized query on read model
    return await this.readDb.products
      .find({ category })
      .sort({ popularity: -1 })
      .toArray();
  }

  async getPopularProducts(limit: number = 10) {
    // Pre-computed popularity in read model
    return await this.readDb.products
      .find({})
      .sort({ viewCount: -1, salesCount: -1 })
      .limit(limit)
      .toArray();
  }
}
```

**Read Model Projector:**
```typescript
// src/projections/product.projector.ts
export class ProductReadModelProjector {
  constructor(private readDb: any) {}

  async handleProductCreated(event: any) {
    // Project to read model (MongoDB for fast queries)
    await this.readDb.products.insertOne({
      _id: event.productId,
      name: event.name,
      description: event.description,
      price: event.price,
      category: event.category,
      viewCount: 0,
      salesCount: 0,
      rating: 0,
      reviewCount: 0,
      createdAt: event.timestamp,
      updatedAt: event.timestamp,
    });
  }

  async handleProductUpdated(event: any) {
    await this.readDb.products.updateOne(
      { _id: event.productId },
      {
        $set: {
          ...event.changes,
          updatedAt: event.timestamp,
        },
      }
    );
  }

  async handleProductViewed(event: any) {
    // Increment view count in read model
    await this.readDb.products.updateOne(
      { _id: event.productId },
      { $inc: { viewCount: 1 } }
    );
  }

  async handleProductPurchased(event: any) {
    // Increment sales count
    await this.readDb.products.updateOne(
      { _id: event.productId },
      { $inc: { salesCount: event.quantity } }
    );
  }
}
```

**API Routes:**
```typescript
// src/routes/product.routes.ts
const commandHandler = new ProductCommandHandler(writeDb, eventBus);
const queryHandler = new ProductQueryHandler(readDb);

// Commands (write operations)
router.post('/products', async (req, res) => {
  const result = await commandHandler.handleCreateProduct(req.body);
  res.status(201).json(result);
});

router.put('/products/:id', async (req, res) => {
  await commandHandler.handleUpdateProduct(req.params.id, req.body);
  res.status(204).send();
});

// Queries (read operations)
router.get('/products/search', async (req, res) => {
  const products = await queryHandler.searchProducts(req.query);
  res.json(products);
});

router.get('/products/popular', async (req, res) => {
  const products = await queryHandler.getPopularProducts(10);
  res.json(products);
});

router.get('/products/:id', async (req, res) => {
  const product = await queryHandler.getProductById(req.params.id);
  res.json(product);
});
```

💡 **Key Insight:** CQRS allows you to optimize reads and writes independently. Read model can be in a different database!

---

### Day 5 – Event Sourcing Basics (2-3 hours)

**Learning Objectives:**
- Understand event sourcing concepts
- Implement simple event store
- Rebuild state from events
- Understand benefits and trade-offs

**Activities:**

📖 **Read:** (45 min)
- [Event Sourcing](https://martinfowler.com/eaaDev/EventSourcing.html)
- [Event Store Introduction](https://www.eventstore.com/event-sourcing)
- [CQRS + Event Sourcing](https://docs.microsoft.com/en-us/azure/architecture/patterns/event-sourcing)

🎯 **Task 1:** Implement Simple Event Store (90 min)

**Event Store Schema:**
```sql
CREATE TABLE event_store (
  id SERIAL PRIMARY KEY,
  aggregate_type VARCHAR(100) NOT NULL,
  aggregate_id VARCHAR(255) NOT NULL,
  event_type VARCHAR(100) NOT NULL,
  event_data JSONB NOT NULL,
  event_version INT NOT NULL,
  occurred_at TIMESTAMP DEFAULT NOW(),
  metadata JSONB
);

CREATE INDEX idx_event_store_aggregate ON event_store(aggregate_type, aggregate_id);
CREATE UNIQUE INDEX idx_event_store_version ON event_store(aggregate_type, aggregate_id, event_version);
```

**Event Store Implementation:**
```typescript
// src/event-store/event-store.ts
export interface Event {
  aggregateType: string;
  aggregateId: string;
  eventType: string;
  eventData: any;
  eventVersion: number;
  occurredAt?: Date;
  metadata?: any;
}

export class EventStore {
  constructor(private db: Pool) {}

  async appendEvent(event: Event): Promise<void> {
    await this.db.query(
      `INSERT INTO event_store 
       (aggregate_type, aggregate_id, event_type, event_data, event_version, metadata)
       VALUES ($1, $2, $3, $4, $5, $6)`,
      [
        event.aggregateType,
        event.aggregateId,
        event.eventType,
        JSON.stringify(event.eventData),
        event.eventVersion,
        JSON.stringify(event.metadata || {}),
      ]
    );
  }

  async getEvents(
    aggregateType: string,
    aggregateId: string,
    fromVersion: number = 0
  ): Promise<Event[]> {
    const result = await this.db.query(
      `SELECT * FROM event_store
       WHERE aggregate_type = $1
         AND aggregate_id = $2
         AND event_version >= $3
       ORDER BY event_version ASC`,
      [aggregateType, aggregateId, fromVersion]
    );

    return result.rows.map(row => ({
      aggregateType: row.aggregate_type,
      aggregateId: row.aggregate_id,
      eventType: row.event_type,
      eventData: row.event_data,
      eventVersion: row.event_version,
      occurredAt: row.occurred_at,
      metadata: row.metadata,
    }));
  }

  async getAllEvents(
    aggregateType?: string,
    fromVersion: number = 0
  ): Promise<Event[]> {
    let query = `SELECT * FROM event_store WHERE event_version >= $1`;
    const params: any[] = [fromVersion];

    if (aggregateType) {
      query += ` AND aggregate_type = $2`;
      params.push(aggregateType);
    }

    query += ` ORDER BY id ASC`;

    const result = await this.db.query(query, params);

    return result.rows.map(row => ({
      aggregateType: row.aggregate_type,
      aggregateId: row.aggregate_id,
      eventType: row.event_type,
      eventData: row.event_data,
      eventVersion: row.event_version,
      occurredAt: row.occurred_at,
      metadata: row.metadata,
    }));
  }
}
```

**Bank Account Example (Classic Event Sourcing Demo):**
```typescript
// src/aggregates/bank-account.ts
export class BankAccount {
  private id: string;
  private balance: number = 0;
  private version: number = 0;
  private isOpened: boolean = false;

  constructor(id: string) {
    this.id = id;
  }

  // Commands
  open(initialDeposit: number): Event[] {
    if (this.isOpened) {
      throw new Error('Account already opened');
    }

    return [
      {
        aggregateType: 'BankAccount',
        aggregateId: this.id,
        eventType: 'AccountOpened',
        eventData: { initialDeposit },
        eventVersion: ++this.version,
      },
    ];
  }

  deposit(amount: number): Event[] {
    if (!this.isOpened) {
      throw new Error('Account not opened');
    }

    if (amount <= 0) {
      throw new Error('Amount must be positive');
    }

    return [
      {
        aggregateType: 'BankAccount',
        aggregateId: this.id,
        eventType: 'MoneyDeposited',
        eventData: { amount },
        eventVersion: ++this.version,
      },
    ];
  }

  withdraw(amount: number): Event[] {
    if (!this.isOpened) {
      throw new Error('Account not opened');
    }

    if (amount <= 0) {
      throw new Error('Amount must be positive');
    }

    if (amount > this.balance) {
      throw new Error('Insufficient funds');
    }

    return [
      {
        aggregateType: 'BankAccount',
        aggregateId: this.id,
        eventType: 'MoneyWithdrawn',
        eventData: { amount },
        eventVersion: ++this.version,
      },
    ];
  }

  // Apply events (rebuild state)
  applyEvent(event: Event): void {
    switch (event.eventType) {
      case 'AccountOpened':
        this.isOpened = true;
        this.balance = event.eventData.initialDeposit;
        break;

      case 'MoneyDeposited':
        this.balance += event.eventData.amount;
        break;

      case 'MoneyWithdrawn':
        this.balance -= event.eventData.amount;
        break;

      default:
        throw new Error(`Unknown event type: ${event.eventType}`);
    }

    this.version = event.eventVersion;
  }

  // Getters
  getBalance(): number {
    return this.balance;
  }

  getVersion(): number {
    return this.version;
  }

  isAccountOpened(): boolean {
    return this.isOpened;
  }
}
```

**Repository with Event Sourcing:**
```typescript
// src/repositories/bank-account.repository.ts
export class BankAccountRepository {
  constructor(private eventStore: EventStore) {}

  async save(account: BankAccount, events: Event[]): Promise<void> {
    for (const event of events) {
      await this.eventStore.appendEvent(event);
    }
  }

  async getById(accountId: string): Promise<BankAccount> {
    const events = await this.eventStore.getEvents('BankAccount', accountId);

    if (events.length === 0) {
      throw new Error('Account not found');
    }

    const account = new BankAccount(accountId);

    // Rebuild state from events
    for (const event of events) {
      account.applyEvent(event);
    }

    return account;
  }
}
```

**Usage Example:**
```typescript
// src/services/bank-account.service.ts
export class BankAccountService {
  constructor(private repository: BankAccountRepository) {}

  async openAccount(accountId: string, initialDeposit: number) {
    const account = new BankAccount(accountId);
    const events = account.open(initialDeposit);

    // Apply events to aggregate
    for (const event of events) {
      account.applyEvent(event);
    }

    // Save events
    await this.repository.save(account, events);

    return { accountId, balance: account.getBalance() };
  }

  async deposit(accountId: string, amount: number) {
    // Load from events
    const account = await this.repository.getById(accountId);

    // Execute command
    const events = account.deposit(amount);

    // Apply and save
    for (const event of events) {
      account.applyEvent(event);
    }

    await this.repository.save(account, events);

    return { accountId, balance: account.getBalance() };
  }

  async withdraw(accountId: string, amount: number) {
    const account = await this.repository.getById(accountId);
    const events = account.withdraw(amount);

    for (const event of events) {
      account.applyEvent(event);
    }

    await this.repository.save(account, events);

    return { accountId, balance: account.getBalance() };
  }

  async getBalance(accountId: string) {
    const account = await this.repository.getById(accountId);
    return { accountId, balance: account.getBalance() };
  }

  async getAccountHistory(accountId: string) {
    const events = await this.eventStore.getEvents('BankAccount', accountId);
    
    return events.map(event => ({
      type: event.eventType,
      data: event.eventData,
      version: event.eventVersion,
      occurredAt: event.occurredAt,
    }));
  }
}
```

🎯 **Task 2:** Test Event Sourcing (30 min)

```typescript
// test-event-sourcing.ts
const eventStore = new EventStore(db);
const repository = new BankAccountRepository(eventStore);
const service = new BankAccountService(repository);

async function testEventSourcing() {
  const accountId = 'account-123';

  // Open account
  console.log('1. Opening account with $1000');
  await service.openAccount(accountId, 1000);

  // Deposit
  console.log('2. Depositing $500');
  await service.deposit(accountId, 500);

  // Withdraw
  console.log('3. Withdrawing $200');
  await service.withdraw(accountId, 200);

  // Check balance
  const balance = await service.getBalance(accountId);
  console.log('4. Current balance:', balance); // Should be 1300

  // Get history
  const history = await service.getAccountHistory(accountId);
  console.log('5. Account history:', history);
  
  // Rebuild from events
  console.log('6. Rebuilding state from events...');
  const account = await repository.getById(accountId);
  console.log('   Rebuilt balance:', account.getBalance()); // Should be 1300
}
```

💡 **Key Insight:** With event sourcing, you never lose information. You can rebuild any state at any point in time!

---

## 📝 Week 4 Checkpoint Quiz

Test your understanding:

### Questions

1. **What is the dual-write problem?**
   <details>
   <summary>Answer</summary>
   Writing to two systems (database + message broker) where one might fail, leading to inconsistency.
   </details>

2. **How does the Outbox pattern solve it?**
   <details>
   <summary>Answer</summary>
   By writing both the business data and event to the same database in a single transaction, then publishing events separately.
   </details>

3. **What's the difference between Saga orchestration and choreography?**
   <details>
   <summary>Answer</summary>
   - Orchestration: Central coordinator controls the workflow
   - Choreography: Services react to events independently
   </details>

4. **When should you use CQRS?**
   <details>
   <summary>Answer</summary>
   When read and write patterns differ significantly, or when you need to optimize them independently.
   </details>

5. **What's the main benefit of Event Sourcing?**
   <details>
   <summary>Answer</summary>
   Complete audit trail, ability to rebuild state, time travel, and replaying events.
   </details>

6. **How do you handle Saga compensation?**
   <details>
   <summary>Answer</summary>
   Execute compensating transactions in reverse order of the original operations.
   </details>

7. **What is eventual consistency?**
   <details>
   <summary>Answer</summary>
   System will become consistent over time, but may be temporarily inconsistent after writes.
   </details>

8. **Why can't we use distributed transactions (2PC)?**
   <details>
   <summary>Answer</summary>
   They don't scale well, have high latency, and can cause blocking/locking issues.
   </details>

---

## ⚠️ Common Pitfalls

**❌ Shared Database**
- Never share databases between services
- Each service owns its data

**❌ Ignoring Idempotency**
- Events may be delivered multiple times
- Handle duplicate events gracefully

**❌ Not Planning Compensations**
- Always design compensation logic upfront
- Test failure scenarios

**❌ Overly Complex Sagas**
- Keep sagas simple
- Long sagas are hard to debug

**❌ Not Using Outbox**
- Direct publishing is unreliable
- Always use outbox for critical events

**❌ Forgetting Event Versioning**
- Events are immutable
- Plan for schema evolution

**❌ CQRS Everywhere**
- Don't use CQRS unless needed
- Adds complexity

**❌ Event Sourcing Without CQRS**
- Event sourcing generates lots of events
- Need optimized read models

---

## 📦 Week 4 Deliverables

```
week-04-distributed-data/
├── order-service/
│   ├── src/
│   │   ├── saga/
│   │   │   ├── order-saga.service.ts
│   │   │   └── saga-handlers.ts
│   │   └── outbox/
│   │       ├── outbox.schema.sql
│   │       └── outbox-publisher.ts
├── inventory-service/
│   └── src/saga/
│       └── inventory-saga.service.ts
├── payment-service/
│   └── src/saga/
│       └── payment-saga.service.ts
├── product-service-cqrs/
│   ├── commands/
│   ├── queries/
│   └── projections/
├── bank-account-es/
│   ├── aggregates/
│   ├── event-store/
│   └── repositories/
└── docs/
    ├── outbox-sequence-diagram.md
    ├── saga-flow-diagram.md
    ├── cqrs-architecture.md
    └── event-sourcing-guide.md
```

### Required Deliverables:

✅ **Database Architecture**
- Database per service setup
- Docker Compose with multiple databases
- Database selection documentation

✅ **Transactional Outbox**
- Outbox table schema
- Outbox publisher worker
- Sequence diagram
- Failure tests

✅ **Saga Implementation**
- Order Saga choreography
- Compensation logic
- Event handlers
- Saga flow diagram

✅ **CQRS Pattern**
- Command handlers
- Query handlers
- Read model projections
- Architecture documentation

✅ **Event Sourcing**
- Event store implementation
- Aggregate with event replay
- Bank account example
- Event history queries

✅ **Checkpoint Quiz**
- All questions answered correctly
- Understanding demonstrated

---

## 📚 Additional Resources

**Outbox Pattern:**
- [Transactional Outbox](https://microservices.io/patterns/data/transactional-outbox.html)
- [Debezium Outbox Pattern](https://debezium.io/documentation/reference/stable/transformations/outbox-event-router.html)

**Saga Pattern:**
- [Saga Pattern Paper](https://www.cs.cornell.edu/andru/cs711/2002fa/reading/sagas.pdf)
- [Choreography vs Orchestration](https://camunda.com/blog/2023/02/orchestration-vs-choreography/)

**CQRS:**
- [CQRS Journey by Microsoft](https://docs.microsoft.com/en-us/previous-versions/msp-n-p/jj554200(v=pandp.10))
- [Greg Young - CQRS](https://cqrs.files.wordpress.com/2010/11/cqrs_documents.pdf)

**Event Sourcing:**
- [Event Store Documentation](https://www.eventstore.com/event-sourcing)
- [Implementing Event Sourcing](https://docs.microsoft.com/en-us/azure/architecture/patterns/event-sourcing)
- [Greg Young Videos](https://www.youtube.com/watch?v=8JKjvY4etTY)

**Books:**
- "Designing Data-Intensive Applications" - Martin Kleppmann (Chapter 11)
- "Microservices Patterns" - Chris Richardson (Chapters 4-5)

---

## ✅ Self-Assessment

Before Week 5:

- [ ] Understand database per service pattern
- [ ] Can implement transactional outbox
- [ ] Know how to design Saga workflows
- [ ] Can implement compensation logic
- [ ] Understand CQRS and when to use it
- [ ] Can implement event sourcing basics
- [ ] Know how to rebuild state from events
- [ ] Understand eventual consistency trade-offs
- [ ] Passed checkpoint quiz
- [ ] Can explain all patterns to someone else

---

## 🎯 Next Week Preview

**Week 5: Authentication, Authorization & API Gateway**
- OAuth2 and OpenID Connect
- Keycloak setup
- JWT tokens
- API Gateway patterns
- Service-to-service security

**Preparation:**
- Review OAuth2 basics
- Understand JWT structure
- Read about API Gateway pattern
- Familiarize with Keycloak

---

## 💬 Discussion Questions

1. Why is database per service so important?
2. When would you choose orchestration over choreography for Sagas?
3. What are the downsides of CQRS?
4. Is Event Sourcing worth the complexity?
5. How do you test Saga compensations?
6. What happens if outbox publisher fails?

---

**🎉 Congratulations on completing the hardest week!**

You've mastered distributed data patterns. These concepts are crucial for building production microservices!

👉 **[Continue to Week 5: Authentication & Authorization](./week05.md)**

**Last Updated:** November 2025
