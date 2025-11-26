# Week 3 – REST, gRPC & Message Brokers

**🎯 Goal:** Master synchronous and asynchronous communication patterns

**⏱️ Time:** 12-18 hours (2-3 hours/day)  
**📊 Difficulty:** ⭐⭐⭐⭐ (Complex, multiple technologies)

---

## 📚 Overview

This week explores how microservices communicate with each other:
- **Synchronous:** REST and gRPC (request/response)
- **Asynchronous:** RabbitMQ and Kafka (event-driven)
- Understanding when to use each pattern
- Implementing resilience (retry, timeout, circuit breaker basics)

**Key Concepts:**
- Service-to-service communication
- Sync vs async trade-offs
- Message brokers and event streaming
- Communication patterns and best practices

---

## 📅 Daily Breakdown

### Day 1 – REST Service-to-Service Communication (2-3 hours)

**Learning Objectives:**
- Implement REST calls between microservices
- Add retry logic with exponential backoff
- Implement request timeouts
- Handle connection failures gracefully

**Activities:**

📖 **Read:** (30 min)
- [Service-to-Service Communication](https://microservices.io/patterns/communication-style/messaging.html)
- [HTTP Client Best Practices](https://nodejs.org/api/http.html)
- [Axios Documentation](https://axios-http.com/docs/intro)

🎯 **Task 1:** Create Order Service (45 min)

```bash
mkdir order-service
cd order-service
npm init -y
npm install express axios cors helmet morgan
npm install --save-dev typescript @types/express @types/node ts-node nodemon
```

**Basic structure:**
```typescript
// src/services/user.client.ts
import axios, { AxiosInstance } from 'axios';

export class UserClient {
  private client: AxiosInstance;

  constructor(baseURL: string) {
    this.client = axios.create({
      baseURL,
      timeout: 5000, // 5 second timeout
      headers: {
        'Content-Type': 'application/json',
      },
    });
  }

  async getUserById(userId: string) {
    try {
      const response = await this.client.get(`/api/v1/users/${userId}`);
      return response.data;
    } catch (error) {
      if (axios.isAxiosError(error)) {
        if (error.code === 'ECONNABORTED') {
          throw new Error('User service timeout');
        }
        if (error.response?.status === 404) {
          throw new Error('User not found');
        }
      }
      throw new Error('Failed to fetch user');
    }
  }
}
```

🎯 **Task 2:** Implement Retry Logic (60 min)

Install retry library:
```bash
npm install axios-retry
```

**Enhanced client with retry:**
```typescript
import axiosRetry from 'axios-retry';

export class UserClient {
  private client: AxiosInstance;

  constructor(baseURL: string) {
    this.client = axios.create({
      baseURL,
      timeout: 5000,
    });

    // Configure retry strategy
    axiosRetry(this.client, {
      retries: 3,
      retryDelay: axiosRetry.exponentialDelay,
      retryCondition: (error) => {
        // Retry on network errors or 5xx errors
        return axiosRetry.isNetworkOrIdempotentRequestError(error)
          || (error.response?.status ?? 0) >= 500;
      },
      onRetry: (retryCount, error, requestConfig) => {
        console.log(`Retry attempt ${retryCount} for ${requestConfig.url}`);
      },
    });
  }

  // ... rest of implementation
}
```

🎯 **Task 3:** Create Order Endpoint (30 min)

```typescript
// src/controllers/order.controller.ts
import { Request, Response } from 'express';
import { UserClient } from '../services/user.client';

const userClient = new UserClient(process.env.USER_SERVICE_URL || 'http://localhost:3000');

export const createOrder = async (req: Request, res: Response) => {
  try {
    const { userId, items } = req.body;

    // Validate user exists
    const user = await userClient.getUserById(userId);
    
    // Create order logic
    const order = {
      id: generateId(),
      userId: user.id,
      items,
      status: 'PENDING',
      createdAt: new Date(),
    };

    // Save order (in-memory for now)
    orders.push(order);

    res.status(201).json(order);
  } catch (error) {
    if (error instanceof Error) {
      if (error.message === 'User service timeout') {
        return res.status(503).json({ error: 'User service unavailable' });
      }
      if (error.message === 'User not found') {
        return res.status(404).json({ error: 'User not found' });
      }
    }
    res.status(500).json({ error: 'Failed to create order' });
  }
};
```

✍️ **Exercise:**
- Start User Service on port 3000
- Start Order Service on port 3001
- Create an order and verify user lookup
- Stop User Service and observe retry behavior

---

### Day 2 – gRPC Introduction (3-4 hours)

**Learning Objectives:**
- Understand gRPC and Protocol Buffers
- Define service contracts with .proto files
- Generate TypeScript code from proto files
- Implement gRPC server and client

**Activities:**

📖 **Read:** (45 min)
- [gRPC Introduction](https://grpc.io/docs/what-is-grpc/introduction/)
- [Protocol Buffers Guide](https://protobuf.dev/programming-guides/proto3/)
- [gRPC vs REST](https://blog.dreamfactory.com/grpc-vs-rest-how-does-grpc-compare-with-traditional-rest-apis/)

🎯 **Task 1:** Setup gRPC (30 min)

```bash
mkdir product-service-grpc
cd product-service-grpc
npm init -y
npm install @grpc/grpc-js @grpc/proto-loader
npm install --save-dev typescript @types/node ts-node
```

🎯 **Task 2:** Define Proto File (45 min)

Create `proto/product.proto`:
```protobuf
syntax = "proto3";

package product;

service ProductService {
  rpc GetProduct (GetProductRequest) returns (ProductResponse);
  rpc ListProducts (ListProductsRequest) returns (ListProductsResponse);
  rpc CreateProduct (CreateProductRequest) returns (ProductResponse);
  rpc UpdateProduct (UpdateProductRequest) returns (ProductResponse);
  rpc DeleteProduct (DeleteProductRequest) returns (DeleteProductResponse);
}

message Product {
  string id = 1;
  string name = 2;
  string description = 3;
  double price = 4;
  int32 stock = 5;
  string category = 6;
  int64 created_at = 7;
  int64 updated_at = 8;
}

message GetProductRequest {
  string id = 1;
}

message ListProductsRequest {
  int32 page = 1;
  int32 limit = 2;
  string category = 3;
}

message ListProductsResponse {
  repeated Product products = 1;
  int32 total = 2;
}

message CreateProductRequest {
  string name = 1;
  string description = 2;
  double price = 3;
  int32 stock = 4;
  string category = 5;
}

message UpdateProductRequest {
  string id = 1;
  string name = 2;
  string description = 3;
  double price = 4;
  int32 stock = 5;
  string category = 6;
}

message DeleteProductRequest {
  string id = 1;
}

message ProductResponse {
  Product product = 1;
}

message DeleteProductResponse {
  bool success = 1;
  string message = 2;
}
```

🎯 **Task 3:** Implement gRPC Server (60 min)

```typescript
// src/server.ts
import * as grpc from '@grpc/grpc-js';
import * as protoLoader from '@grpc/proto-loader';
import path from 'path';

const PROTO_PATH = path.join(__dirname, '../proto/product.proto');

const packageDefinition = protoLoader.loadSync(PROTO_PATH, {
  keepCase: true,
  longs: String,
  enums: String,
  defaults: true,
  oneofs: true,
});

const productProto = grpc.loadPackageDefinition(packageDefinition).product as any;

// In-memory storage
const products = new Map();

const productService = {
  GetProduct: (call: any, callback: any) => {
    const product = products.get(call.request.id);
    if (product) {
      callback(null, { product });
    } else {
      callback({
        code: grpc.status.NOT_FOUND,
        message: 'Product not found',
      });
    }
  },

  ListProducts: (call: any, callback: any) => {
    const allProducts = Array.from(products.values());
    const { page = 1, limit = 10, category } = call.request;
    
    let filtered = allProducts;
    if (category) {
      filtered = allProducts.filter(p => p.category === category);
    }

    const start = (page - 1) * limit;
    const end = start + limit;
    const paginatedProducts = filtered.slice(start, end);

    callback(null, {
      products: paginatedProducts,
      total: filtered.length,
    });
  },

  CreateProduct: (call: any, callback: any) => {
    const id = Date.now().toString();
    const product = {
      id,
      ...call.request,
      created_at: Date.now(),
      updated_at: Date.now(),
    };
    products.set(id, product);
    callback(null, { product });
  },

  UpdateProduct: (call: any, callback: any) => {
    const existing = products.get(call.request.id);
    if (existing) {
      const updated = {
        ...existing,
        ...call.request,
        updated_at: Date.now(),
      };
      products.set(call.request.id, updated);
      callback(null, { product: updated });
    } else {
      callback({
        code: grpc.status.NOT_FOUND,
        message: 'Product not found',
      });
    }
  },

  DeleteProduct: (call: any, callback: any) => {
    const deleted = products.delete(call.request.id);
    callback(null, {
      success: deleted,
      message: deleted ? 'Product deleted' : 'Product not found',
    });
  },
};

const server = new grpc.Server();
server.addService(productProto.ProductService.service, productService);

const PORT = process.env.PORT || 50051;
server.bindAsync(
  `0.0.0.0:${PORT}`,
  grpc.ServerCredentials.createInsecure(),
  (error, port) => {
    if (error) {
      console.error('Failed to start gRPC server:', error);
      return;
    }
    console.log(`gRPC server running on port ${port}`);
    server.start();
  }
);
```

🎯 **Task 4:** Create gRPC Client (30 min)

```typescript
// src/client.ts
import * as grpc from '@grpc/grpc-js';
import * as protoLoader from '@grpc/proto-loader';
import path from 'path';

const PROTO_PATH = path.join(__dirname, '../proto/product.proto');

const packageDefinition = protoLoader.loadSync(PROTO_PATH, {
  keepCase: true,
  longs: String,
  enums: String,
  defaults: true,
  oneofs: true,
});

const productProto = grpc.loadPackageDefinition(packageDefinition).product as any;

const client = new productProto.ProductService(
  'localhost:50051',
  grpc.credentials.createInsecure()
);

// Example usage
client.CreateProduct(
  {
    name: 'Laptop',
    description: 'High-performance laptop',
    price: 1299.99,
    stock: 50,
    category: 'Electronics',
  },
  (error: any, response: any) => {
    if (error) {
      console.error('Error:', error);
      return;
    }
    console.log('Product created:', response.product);
    
    // Get the product
    client.GetProduct(
      { id: response.product.id },
      (error: any, response: any) => {
        if (error) {
          console.error('Error:', error);
          return;
        }
        console.log('Product retrieved:', response.product);
      }
    );
  }
);
```

💡 **Key Insight:** gRPC is faster and more efficient than REST for service-to-service communication, but REST is better for external APIs.

---

### Day 3 – RabbitMQ Message Broker (2-3 hours)

**Learning Objectives:**
- Understand message broker patterns
- Set up RabbitMQ locally
- Implement publish/subscribe pattern
- Work with exchanges, queues, and routing keys

**Activities:**

📖 **Read:** (30 min)
- [RabbitMQ Tutorial](https://www.rabbitmq.com/tutorials/tutorial-one-javascript.html)
- [AMQP Concepts](https://www.rabbitmq.com/tutorials/amqp-concepts.html)
- [Message Patterns](https://www.enterpriseintegrationpatterns.com/patterns/messaging/)

🎯 **Task 1:** Start RabbitMQ (15 min)

```bash
# Docker Compose (create docker-compose.yml)
docker-compose up -d rabbitmq

# Or run directly
docker run -d --name rabbitmq \
  -p 5672:5672 \
  -p 15672:15672 \
  rabbitmq:3-management

# Access management UI: http://localhost:15672
# Default credentials: guest/guest
```

**docker-compose.yml:**
```yaml
version: '3.8'
services:
  rabbitmq:
    image: rabbitmq:3-management-alpine
    container_name: rabbitmq
    ports:
      - "5672:5672"   # AMQP port
      - "15672:15672" # Management UI
    environment:
      RABBITMQ_DEFAULT_USER: admin
      RABBITMQ_DEFAULT_PASS: admin123
    volumes:
      - rabbitmq_data:/var/lib/rabbitmq

volumes:
  rabbitmq_data:
```

🎯 **Task 2:** Implement Publisher (45 min)

```bash
mkdir notification-service
cd notification-service
npm init -y
npm install amqplib
npm install --save-dev typescript @types/node @types/amqplib ts-node
```

```typescript
// src/publisher.ts
import amqp from 'amqplib';

export class EventPublisher {
  private connection!: amqp.Connection;
  private channel!: amqp.Channel;
  private exchange = 'events';

  async connect() {
    try {
      this.connection = await amqp.connect(
        process.env.RABBITMQ_URL || 'amqp://admin:admin123@localhost:5672'
      );
      
      this.channel = await this.connection.createChannel();
      
      // Declare topic exchange
      await this.channel.assertExchange(this.exchange, 'topic', {
        durable: true,
      });

      console.log('Connected to RabbitMQ');
    } catch (error) {
      console.error('Failed to connect to RabbitMQ:', error);
      throw error;
    }
  }

  async publishEvent(routingKey: string, event: any) {
    try {
      const message = JSON.stringify(event);
      
      this.channel.publish(
        this.exchange,
        routingKey,
        Buffer.from(message),
        {
          persistent: true,
          contentType: 'application/json',
          timestamp: Date.now(),
        }
      );

      console.log(`Published event: ${routingKey}`, event);
    } catch (error) {
      console.error('Failed to publish event:', error);
      throw error;
    }
  }

  async close() {
    await this.channel?.close();
    await this.connection?.close();
  }
}

// Usage example
const publisher = new EventPublisher();

(async () => {
  await publisher.connect();

  // Publish user created event
  await publisher.publishEvent('user.created', {
    userId: '123',
    email: 'user@example.com',
    timestamp: new Date().toISOString(),
  });

  // Publish order placed event
  await publisher.publishEvent('order.placed', {
    orderId: '456',
    userId: '123',
    total: 99.99,
    timestamp: new Date().toISOString(),
  });
})();
```

🎯 **Task 3:** Implement Consumer (45 min)

```typescript
// src/consumer.ts
import amqp from 'amqplib';

export class EventConsumer {
  private connection!: amqp.Connection;
  private channel!: amqp.Channel;
  private exchange = 'events';
  private queue: string;

  constructor(queueName: string) {
    this.queue = queueName;
  }

  async connect() {
    try {
      this.connection = await amqp.connect(
        process.env.RABBITMQ_URL || 'amqp://admin:admin123@localhost:5672'
      );
      
      this.channel = await this.connection.createChannel();
      
      // Declare exchange
      await this.channel.assertExchange(this.exchange, 'topic', {
        durable: true,
      });

      // Declare queue
      await this.channel.assertQueue(this.queue, {
        durable: true,
      });

      console.log(`Consumer connected, queue: ${this.queue}`);
    } catch (error) {
      console.error('Failed to connect consumer:', error);
      throw error;
    }
  }

  async subscribe(routingKeys: string[], handler: (event: any) => Promise<void>) {
    // Bind queue to routing keys
    for (const key of routingKeys) {
      await this.channel.bindQueue(this.queue, this.exchange, key);
      console.log(`Bound queue to: ${key}`);
    }

    // Consume messages
    this.channel.consume(
      this.queue,
      async (msg) => {
        if (msg) {
          try {
            const event = JSON.parse(msg.content.toString());
            console.log(`Received event: ${msg.fields.routingKey}`, event);
            
            await handler(event);
            
            // Acknowledge message
            this.channel.ack(msg);
          } catch (error) {
            console.error('Error processing message:', error);
            // Reject and requeue
            this.channel.nack(msg, false, true);
          }
        }
      },
      { noAck: false }
    );
  }

  async close() {
    await this.channel?.close();
    await this.connection?.close();
  }
}

// Email notification consumer
const emailConsumer = new EventConsumer('email-notifications');

(async () => {
  await emailConsumer.connect();

  await emailConsumer.subscribe(
    ['user.created', 'order.placed'],
    async (event) => {
      // Send email notification
      console.log('Sending email for event:', event);
      // Simulate email sending
      await new Promise(resolve => setTimeout(resolve, 1000));
      console.log('Email sent!');
    }
  );
})();
```

✍️ **Exercise:**
- Create multiple consumers with different routing patterns
- Test: `user.*`, `order.*`, `*.created`, `#` (all events)
- Verify message routing in RabbitMQ management UI

---

### Day 4 – Apache Kafka Event Streaming (3-4 hours)

**Learning Objectives:**
- Understand Kafka concepts (topics, partitions, consumer groups)
- Set up Kafka locally
- Implement producers and consumers
- Compare Kafka vs RabbitMQ use cases

**Activities:**

📖 **Read:** (45 min)
- [Kafka Introduction](https://kafka.apache.org/intro)
- [Kafka vs RabbitMQ](https://www.cloudkarafka.com/blog/part1-kafka-for-beginners-what-is-apache-kafka.html)
- [Event Streaming Concepts](https://kafka.apache.org/documentation/#intro_concepts)

🎯 **Task 1:** Start Kafka with Docker (20 min)

**docker-compose.yml (add to existing):**
```yaml
services:
  zookeeper:
    image: confluentinc/cp-zookeeper:latest
    environment:
      ZOOKEEPER_CLIENT_PORT: 2181
      ZOOKEEPER_TICK_TIME: 2000
    ports:
      - "2181:2181"

  kafka:
    image: confluentinc/cp-kafka:latest
    depends_on:
      - zookeeper
    ports:
      - "9092:9092"
      - "9093:9093"
    environment:
      KAFKA_BROKER_ID: 1
      KAFKA_ZOOKEEPER_CONNECT: zookeeper:2181
      KAFKA_ADVERTISED_LISTENERS: PLAINTEXT://localhost:9092,PLAINTEXT_INTERNAL://kafka:9093
      KAFKA_LISTENER_SECURITY_PROTOCOL_MAP: PLAINTEXT:PLAINTEXT,PLAINTEXT_INTERNAL:PLAINTEXT
      KAFKA_INTER_BROKER_LISTENER_NAME: PLAINTEXT_INTERNAL
      KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR: 1
      KAFKA_AUTO_CREATE_TOPICS_ENABLE: "true"

  kafka-ui:
    image: provectuslabs/kafka-ui:latest
    depends_on:
      - kafka
    ports:
      - "8080:8080"
    environment:
      KAFKA_CLUSTERS_0_NAME: local
      KAFKA_CLUSTERS_0_BOOTSTRAPSERVERS: kafka:9093
```

```bash
docker-compose up -d
# Access Kafka UI: http://localhost:8080
```

🎯 **Task 2:** Implement Kafka Producer (60 min)

```bash
npm install kafkajs
```

```typescript
// src/kafka/producer.ts
import { Kafka, Producer, ProducerRecord } from 'kafkajs';

export class KafkaProducer {
  private kafka: Kafka;
  private producer: Producer;

  constructor(clientId: string, brokers: string[]) {
    this.kafka = new Kafka({
      clientId,
      brokers,
    });
    this.producer = this.kafka.producer();
  }

  async connect() {
    await this.producer.connect();
    console.log('Kafka producer connected');
  }

  async sendEvent(topic: string, event: any, key?: string) {
    try {
      const result = await this.producer.send({
        topic,
        messages: [
          {
            key: key || null,
            value: JSON.stringify(event),
            timestamp: Date.now().toString(),
            headers: {
              'content-type': 'application/json',
            },
          },
        ],
      });

      console.log(`Event sent to ${topic}:`, result);
      return result;
    } catch (error) {
      console.error('Failed to send event:', error);
      throw error;
    }
  }

  async sendBatch(topic: string, events: any[]) {
    const messages = events.map(event => ({
      key: event.id || null,
      value: JSON.stringify(event),
      timestamp: Date.now().toString(),
    }));

    await this.producer.send({
      topic,
      messages,
    });
  }

  async disconnect() {
    await this.producer.disconnect();
  }
}

// Usage
const producer = new KafkaProducer('order-service', ['localhost:9092']);

(async () => {
  await producer.connect();

  // Send order events
  await producer.sendEvent('orders', {
    orderId: '789',
    userId: '123',
    status: 'PENDING',
    items: [{ productId: '456', quantity: 2 }],
    total: 199.99,
    timestamp: new Date().toISOString(),
  }, '789'); // Key for partitioning

  await producer.disconnect();
})();
```

🎯 **Task 3:** Implement Kafka Consumer (60 min)

```typescript
// src/kafka/consumer.ts
import { Kafka, Consumer, EachMessagePayload } from 'kafkajs';

export class KafkaConsumer {
  private kafka: Kafka;
  private consumer: Consumer;

  constructor(clientId: string, groupId: string, brokers: string[]) {
    this.kafka = new Kafka({
      clientId,
      brokers,
    });
    this.consumer = this.kafka.consumer({ groupId });
  }

  async connect() {
    await this.consumer.connect();
    console.log('Kafka consumer connected');
  }

  async subscribe(topics: string[], handler: (payload: EachMessagePayload) => Promise<void>) {
    // Subscribe to topics
    for (const topic of topics) {
      await this.consumer.subscribe({
        topic,
        fromBeginning: false, // Only new messages
      });
    }

    // Process messages
    await this.consumer.run({
      eachMessage: async (payload) => {
        const { topic, partition, message } = payload;
        
        try {
          console.log({
            topic,
            partition,
            offset: message.offset,
            key: message.key?.toString(),
            value: message.value?.toString(),
          });

          await handler(payload);
        } catch (error) {
          console.error('Error processing message:', error);
          // Implement retry logic or dead letter queue
        }
      },
    });
  }

  async disconnect() {
    await this.consumer.disconnect();
  }
}

// Inventory consumer
const inventoryConsumer = new KafkaConsumer(
  'inventory-service',
  'inventory-group',
  ['localhost:9092']
);

(async () => {
  await inventoryConsumer.connect();

  await inventoryConsumer.subscribe(['orders'], async (payload) => {
    const event = JSON.parse(payload.message.value!.toString());
    
    console.log('Processing order for inventory:', event);
    
    // Update inventory
    // ...
    
    console.log('Inventory updated for order:', event.orderId);
  });
})();
```

🎯 **Task 4:** Consumer Groups Demo (30 min)

Create multiple consumers in the same group to see load balancing:

```typescript
// consumer1.ts, consumer2.ts (same code, different instances)
const consumer = new KafkaConsumer(
  'payment-service',
  'payment-group', // Same group = load balancing
  ['localhost:9092']
);

await consumer.connect();
await consumer.subscribe(['orders'], async (payload) => {
  console.log(`Consumer ${process.env.INSTANCE || '1'} processing:`, payload);
});
```

Run both:
```bash
INSTANCE=1 ts-node consumer1.ts &
INSTANCE=2 ts-node consumer2.ts &
```

---

### Day 5 – Communication Patterns Comparison (2-3 hours)

**Learning Objectives:**
- Implement same workflow using different patterns
- Document pros and cons of each approach
- Understand when to use sync vs async
- Create decision framework

**Activities:**

🎯 **Task 1:** Implement Order Workflow 3 Ways (90 min)

**Scenario:** User places order → Validate user → Reserve inventory → Process payment

**Implementation 1: REST (Synchronous)**
```typescript
// Synchronous workflow
async function placeOrderREST(userId: string, items: any[]) {
  // 1. Validate user (REST call)
  const user = await userClient.get(`/users/${userId}`);
  
  // 2. Reserve inventory (REST call)
  const reservation = await inventoryClient.post('/reservations', {
    items,
  });
  
  // 3. Process payment (REST call)
  const payment = await paymentClient.post('/payments', {
    userId,
    amount: calculateTotal(items),
  });
  
  // 4. Create order
  return createOrder(userId, items, payment.id);
}

// Pros: Simple, immediate response, easy debugging
// Cons: Slow (sequential calls), coupling, failure cascade
```

**Implementation 2: gRPC (Synchronous, faster)**
```typescript
// gRPC workflow (parallel calls possible)
async function placeOrderGRPC(userId: string, items: any[]) {
  // Parallel calls with gRPC
  const [user, reservation] = await Promise.all([
    userGrpcClient.getUser({ userId }),
    inventoryGrpcClient.reserveItems({ items }),
  ]);
  
  const payment = await paymentGrpcClient.processPayment({
    userId,
    amount: calculateTotal(items),
  });
  
  return createOrder(userId, items, payment.id);
}

// Pros: Faster than REST, type-safe, efficient
// Cons: Still synchronous, coupling exists
```

**Implementation 3: Event-Driven (Asynchronous)**
```typescript
// Event-driven workflow
async function placeOrderEvents(userId: string, items: any[]) {
  // 1. Create pending order immediately
  const order = await createOrder(userId, items, 'PENDING');
  
  // 2. Publish event (non-blocking)
  await kafkaProducer.send('orders', {
    type: 'ORDER_PLACED',
    orderId: order.id,
    userId,
    items,
  });
  
  // 3. Return immediately
  return order;
}

// Consumers handle the rest asynchronously:
// - UserValidator listens and validates
// - InventoryService reserves items
// - PaymentService processes payment
// - OrderService updates order status

// Pros: Fast response, decoupled, resilient
// Cons: Eventual consistency, complex debugging, saga needed
```

🎯 **Task 2:** Create Comparison Document (60 min)

Create `docs/communication-comparison.md`:

```markdown
# Communication Patterns Comparison

## Pattern Comparison Matrix

| Criteria | REST | gRPC | RabbitMQ | Kafka |
|----------|------|------|----------|-------|
| **Type** | Sync | Sync | Async | Async |
| **Latency** | Medium | Low | Medium | Low |
| **Throughput** | Medium | High | Medium | Very High |
| **Complexity** | Low | Medium | Medium | High |
| **Coupling** | High | High | Low | Low |
| **Use Case** | External APIs | Internal calls | Events & Tasks | Event Streaming |
| **Best For** | CRUD operations | RPC calls | Work queues | Event logs |
| **Message Order** | N/A | N/A | Optional | Guaranteed (per partition) |
| **Replay** | No | No | Limited | Yes |
| **Scalability** | Vertical | Vertical | Horizontal | Highly horizontal |

## When to Use Each

### REST
✅ External/public APIs
✅ Simple CRUD operations
✅ Browser clients
✅ Quick prototyping
❌ High-performance internal communication
❌ Event-driven architectures

### gRPC
✅ Service-to-service communication
✅ High-performance needs
✅ Polyglot environments (type-safe)
✅ Streaming data
❌ Browser clients (limited support)
❌ External public APIs

### RabbitMQ
✅ Task queues (background jobs)
✅ Work distribution
✅ Request-reply patterns
✅ Traditional messaging
❌ High-throughput event streaming
❌ Event replay requirements

### Kafka
✅ Event streaming
✅ Event sourcing
✅ High-throughput pipelines
✅ Real-time analytics
✅ Event replay needed
❌ Simple request-reply
❌ Small scale (overhead)

## Decision Tree

```
Need immediate response?
├─ Yes
│  └─ Internal or external?
│     ├─ Internal → gRPC
│     └─ External → REST
└─ No
   └─ Need message ordering & replay?
      ├─ Yes → Kafka
      └─ No → RabbitMQ
```

## Real-World Examples

### E-commerce Order Flow

**REST:**
```
Client → API Gateway (REST)
API Gateway → Order Service (gRPC)
Order Service → User Service (gRPC)
Order Service → Inventory (gRPC)
Order Service → Payment (gRPC)
```

**Event-Driven:**
```
Order Service → [Order.Placed] → Kafka
├─ Inventory Service (subscribe)
├─ Payment Service (subscribe)
├─ Notification Service (subscribe)
└─ Analytics Service (subscribe)
```

### Recommendation
- **External APIs:** REST
- **Internal synchronous:** gRPC
- **Events & notifications:** RabbitMQ
- **Event sourcing & analytics:** Kafka
```

🎯 **Task 3:** Performance Test (30 min)

Create simple benchmark:
```typescript
// benchmark.ts
import axios from 'axios';

async function benchmarkREST(iterations: number) {
  const start = Date.now();
  
  for (let i = 0; i < iterations; i++) {
    await axios.get('http://localhost:3000/api/v1/users/123');
  }
  
  const duration = Date.now() - start;
  console.log(`REST: ${iterations} requests in ${duration}ms`);
  console.log(`Average: ${duration / iterations}ms per request`);
}

async function benchmarkGRPC(iterations: number) {
  // Similar for gRPC
}

// Run benchmarks
await benchmarkREST(100);
await benchmarkGRPC(100);
```

---

## ⚠️ Common Pitfalls

**❌ Using REST for Everything**
- Internal services benefit from gRPC
- Events should use message brokers

**❌ Using Kafka for Everything**
- Overkill for simple request-reply
- Adds unnecessary complexity

**❌ No Timeout Configuration**
- Always set timeouts on HTTP/gRPC calls
- Prevent hanging connections

**❌ Ignoring Retry Logic**
- Network failures happen
- Implement exponential backoff

**❌ Synchronous Chains**
- Avoid A → B → C → D chains
- Use events for long workflows

**❌ Not Handling Message Failures**
- Implement dead letter queues
- Log failed messages

---

## 📦 Week 3 Deliverables

```
week-03-communication/
├── order-service/          # REST client with retry
├── product-service-grpc/   # gRPC server & client
│   └── proto/
│       └── product.proto
├── notification-service/   # RabbitMQ pub/sub
├── kafka-examples/         # Kafka producer/consumer
├── docker-compose.yml      # RabbitMQ + Kafka
└── docs/
    └── communication-comparison.md
```

### Required Deliverables:

✅ **REST Service Integration**
- Order service calling User service
- Retry logic with exponential backoff
- Timeout configuration
- Error handling

✅ **gRPC Implementation**
- Proto file for Product service
- gRPC server running
- gRPC client working
- Type-safe communication

✅ **RabbitMQ Messaging**
- Publisher and consumer
- Topic exchange with routing
- Multiple consumers with different patterns
- Message acknowledgment

✅ **Kafka Streaming**
- Producer sending events
- Consumer processing events
- Consumer group demo
- Docker Compose setup

✅ **Comparison Documentation**
- Communication patterns matrix
- When to use each pattern
- Decision framework
- Performance benchmarks

---

## 📚 Additional Resources

**REST:**
- [REST API Tutorial](https://restfulapi.net/)
- [Axios Documentation](https://axios-http.com/)

**gRPC:**
- [gRPC Official Docs](https://grpc.io/docs/)
- [Protocol Buffers](https://protobuf.dev/)
- [Awesome gRPC](https://github.com/grpc-ecosystem/awesome-grpc)

**RabbitMQ:**
- [RabbitMQ Tutorials](https://www.rabbitmq.com/getstarted.html)
- [AMQP Concepts](https://www.rabbitmq.com/tutorials/amqp-concepts.html)

**Kafka:**
- [Kafka Documentation](https://kafka.apache.org/documentation/)
- [KafkaJS](https://kafka.js.org/)
- [Confluent Kafka Guide](https://docs.confluent.io/platform/current/tutorials/examples/clients/docs/nodejs.html)

**Comparisons:**
- [gRPC vs REST Performance](https://medium.com/@bimeshde/grpc-vs-rest-performance-simplified-fd35d01bbd4)
- [Kafka vs RabbitMQ](https://www.cloudkarafka.com/blog/when-to-use-rabbitmq-or-apache-kafka.html)

---

## ✅ Self-Assessment

Before Week 4:

- [ ] Can implement REST service-to-service calls with retry
- [ ] Understand gRPC and Protocol Buffers
- [ ] Can create gRPC server and client
- [ ] Know how to use RabbitMQ exchanges and queues
- [ ] Can implement Kafka producer and consumer
- [ ] Understand consumer groups and partitioning
- [ ] Can decide when to use sync vs async patterns
- [ ] Have working examples of all communication types
- [ ] Can explain trade-offs of each pattern

---

## 🎯 Next Week Preview

**Week 4: Databases & Distributed Transactions**
- Database per service pattern
- Saga pattern (orchestration & choreography)
- Event Sourcing
- CQRS pattern

**Preparation:**
- Review database fundamentals
- Understand ACID vs BASE
- Read about distributed transactions
- Familiarize with event sourcing concepts

---

## 💬 Discussion Questions

1. When would you choose gRPC over REST?
2. How do you handle message failures in Kafka?
3. What's the difference between RabbitMQ and Kafka use cases?
4. How do you ensure message ordering?
5. What are the trade-offs of async communication?

---

👉 **[Continue to Week 4: Databases & Distributed Transactions](./week04.md)**

**Last Updated:** November 2025

