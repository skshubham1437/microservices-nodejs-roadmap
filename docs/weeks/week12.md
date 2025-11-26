# Week 12 – Capstone Project: E-Commerce Microservices Platform

**🎯 Goal:** Build and deploy a complete, production-ready microservices application

**⏱️ Time:** 30-40 hours (2.5-3.5 hours/day over 12 days)  
**📊 Difficulty:** ⭐⭐⭐⭐⭐ (Comprehensive integration of all concepts)

---

## 📚 Overview

This capstone project integrates **everything** you've learned into a production-ready e-commerce platform:

### What You'll Build
- **8 Microservices:** API Gateway, Auth, User, Product, Inventory, Order, Payment, Notification
- **Communication:** REST (external), gRPC (internal), Kafka (events)
- **Data:** PostgreSQL, MongoDB, Redis cache
- **Resilience:** Circuit breakers, retries, timeouts, bulkheads
- **Observability:** ELK logging, Prometheus metrics, Jaeger tracing, Grafana dashboards
- **Infrastructure:** Docker containers, Kubernetes orchestration, Helm charts
- **CI/CD:** GitHub Actions pipelines, automated testing, deployment
- **Security:** JWT authentication, RBAC, rate limiting, API keys

### Key Features
✅ User registration and authentication  
✅ Product catalog with search  
✅ Shopping cart management  
✅ Order processing with Saga pattern  
✅ Payment processing (mock gateway)  
✅ Email/SMS notifications  
✅ Real-time order tracking  
✅ Admin dashboard APIs  

---

## 🏗️ Architecture Overview

```
                        ┌─────────────────┐
                        │   API Gateway   │
                        │    (Port 8000)  │
                        └────────┬────────┘
                                 │
            ┌────────────────────┼────────────────────┐
            │                    │                    │
    ┌───────▼────────┐  ┌───────▼────────┐  ┌───────▼────────┐
    │  Auth Service  │  │  User Service  │  │ Product Service│
    │   (Port 3000)  │  │   (Port 3001)  │  │   (Port 3002)  │
    └────────────────┘  └────────────────┘  └────────────────┘
            │                    │                    │
            └────────────────────┼────────────────────┘
                                 │
                    ┌────────────▼────────────┐
                    │    Kafka Event Bus      │
                    └────────────┬────────────┘
                                 │
            ┌────────────────────┼────────────────────┐
            │                    │                    │
    ┌───────▼────────┐  ┌───────▼────────┐  ┌───────▼────────┐
    │ Order Service  │  │ Payment Service│  │Notification Svc│
    │   (Port 3003)  │  │   (Port 3004)  │  │   (Port 3005)  │
    └────────────────┘  └────────────────┘  └────────────────┘
```

---

## 📅 Day-by-Day Breakdown

### Day 1 – Project Setup & Architecture (2.5-3 hours)

**🎯 Goals:**
- Set up project structure
- Design system architecture
- Create service contracts
- Initialize repositories

**Activities:**

**Task 1: Repository Structure (45 min)**
```bash
# Create monorepo structure
mkdir ecommerce-microservices
cd ecommerce-microservices

# Initialize git
git init
git branch -M main

# Create directory structure
mkdir -p services/{api-gateway,auth-service,user-service,product-service,order-service,payment-service,notification-service}
mkdir -p infrastructure/{docker,kubernetes,helm}
mkdir -p docs/{architecture,api,deployment}
mkdir -p scripts

# Create root package.json
npm init -y
```

**Task 2: Architecture Documentation (60 min)**

Create `docs/architecture/ARCHITECTURE.md`:
- System context diagram
- Service responsibilities
- Communication patterns
- Data flow diagrams
- Technology stack decisions

**Task 3: API Contract Design (45 min)**

For each service, create OpenAPI specs:
```bash
# Use the API template
cp ../../templates/api-spec-template.yaml docs/api/user-service-api.yaml
# Customize for each service
```

**Deliverables:**
- [ ] Repository structure created
- [ ] Architecture document
- [ ] API specifications for all services
- [ ] Technology stack documented

---

### Day 2 – Core Services Setup (3-4 hours)

**🎯 Goals:**
- Create Auth Service
- Create User Service
- Set up shared infrastructure

**Activities:**

**Task 1: Generate Services from Templates (60 min)**
```bash
cd services

# Auth Service
../../templates/setup-service.sh auth-service "Authentication and authorization"

# User Service
../../templates/setup-service.sh user-service "User management and profiles"

# Configure services
cd auth-service
npm install jsonwebtoken bcrypt
cd ../user-service
npm install sequelize pg
```

**Task 2: Implement Auth Service (90 min)**

Key features:
- User login endpoint
- JWT token generation
- Token validation middleware
- Refresh token logic

```typescript
// services/auth-service/src/routes/authRoutes.ts
import { Router } from 'express';
import { login, register, refreshToken, validateToken } from '../controllers/authController';

const router = Router();

router.post('/register', register);
router.post('/login', login);
router.post('/refresh', refreshToken);
router.post('/validate', validateToken);

export default router;
```

**Task 3: Implement User Service (90 min)**

Key features:
- User CRUD operations
- Profile management
- Address management
- User search

**Deliverables:**
- [ ] Auth Service running with JWT
- [ ] User Service with database
- [ ] Integration tested locally

---

### Day 3 – Product & Inventory Services (3-4 hours)

**🎯 Goals:**
- Create Product Service
- Create Inventory Service
- Implement search functionality

**Activities:**

**Task 1: Product Service (120 min)**
```bash
../../templates/setup-service.sh product-service "Product catalog management"
cd product-service
npm install mongoose elasticsearch
```

Features:
- Product CRUD
- Category management
- Image upload
- Search with Elasticsearch

**Task 2: Inventory Service (90 min)**

Features:
- Stock management
- Reserve/release stock
- Low stock alerts
- Stock history

**Task 3: Integration (30 min)**

- Connect Product to Inventory
- Test stock reservation flow

**Deliverables:**
- [ ] Product Service with MongoDB
- [ ] Inventory Service with PostgreSQL
- [ ] Search functionality working
- [ ] Stock management implemented

---

### Day 4 – Order & Saga Orchestration (3-4 hours)

**🎯 Goals:**
- Create Order Service
- Implement Saga pattern
- Set up Kafka messaging

**Activities:**

**Task 1: Order Service Setup (90 min)**
```bash
../../templates/setup-service.sh order-service "Order processing and management"
cd order-service
npm install sequelize pg kafkajs
```

**Task 2: Saga Implementation (120 min)**

Create Order Saga:
```typescript
// services/order-service/src/sagas/createOrderSaga.ts
export class CreateOrderSaga {
  async execute(orderData) {
    try {
      // 1. Create order (PENDING)
      const order = await this.createOrder(orderData);
      
      // 2. Reserve inventory
      await this.reserveInventory(order.items);
      
      // 3. Process payment
      await this.processPayment(order.total);
      
      // 4. Confirm order
      await this.confirmOrder(order.id);
      
      // 5. Send notification
      await this.sendNotification(order);
      
      return order;
    } catch (error) {
      // Compensation logic
      await this.compensate(order);
      throw error;
    }
  }
  
  async compensate(order) {
    // Rollback inventory
    // Refund payment
    // Cancel order
    // Notify user
  }
}
```

**Task 3: Kafka Setup (30 min)**
```bash
# docker-compose.yml
kafka:
  image: confluentinc/cp-kafka:latest
  ports:
    - "9092:9092"
```

**Deliverables:**
- [ ] Order Service implemented
- [ ] Saga pattern working
- [ ] Kafka event bus running
- [ ] Compensation logic tested

---

### Day 5 – Payment & Notification Services (2.5-3 hours)

**🎯 Goals:**
- Create Payment Service
- Create Notification Service
- Integrate with Order Saga

**Activities:**

**Task 1: Payment Service (90 min)**

Mock payment gateway:
```typescript
// services/payment-service/src/services/paymentService.ts
export class PaymentService {
  async processPayment(amount: number, method: string) {
    // Mock payment processing
    const success = Math.random() > 0.1; // 90% success rate
    
    if (success) {
      return {
        transactionId: generateId(),
        status: 'SUCCESS',
        amount,
        timestamp: new Date()
      };
    }
    
    throw new Error('Payment failed');
  }
}
```

**Task 2: Notification Service (90 min)**

Email and SMS notifications:
```typescript
// services/notification-service/src/services/notificationService.ts
export class NotificationService {
  async sendOrderConfirmation(order) {
    // Send email via SendGrid/SES
    await this.sendEmail({
      to: order.user.email,
      subject: 'Order Confirmation',
      template: 'order-confirmation',
      data: order
    });
  }
}
```

**Deliverables:**
- [ ] Payment Service with mock gateway
- [ ] Notification Service sending emails
- [ ] Integration with Order Saga
- [ ] End-to-end order flow working

---

### Day 6 – API Gateway & Service Communication (3-4 hours)

**🎯 Goals:**
- Create API Gateway
- Implement gRPC for internal calls
- Add rate limiting and authentication

**Activities:**

**Task 1: API Gateway Setup (120 min)**
```bash
../../templates/setup-service.sh api-gateway "API Gateway and routing"
cd api-gateway
npm install http-proxy-middleware express-rate-limit
```

Features:
- Route to services
- JWT validation
- Rate limiting
- Request/response transformation

**Task 2: gRPC Implementation (90 min)**

Add gRPC for internal service calls:
```bash
npm install @grpc/grpc-js @grpc/proto-loader
```

```proto
// proto/user.proto
syntax = "proto3";

service UserService {
  rpc GetUser (GetUserRequest) returns (UserResponse);
  rpc CreateUser (CreateUserRequest) returns (UserResponse);
}
```

**Deliverables:**
- [ ] API Gateway routing all services
- [ ] gRPC internal communication
- [ ] Rate limiting per endpoint
- [ ] Authentication enforced

---

### Day 7 – Resilience Patterns (3-4 hours)

**🎯 Goals:**
- Add circuit breakers
- Implement retry logic
- Add timeout handling
- Implement bulkhead pattern

**Activities:**

**Task 1: Circuit Breakers (90 min)**
```bash
npm install opossum
```

```typescript
// src/utils/circuitBreaker.ts
import CircuitBreaker from 'opossum';

const options = {
  timeout: 3000,
  errorThresholdPercentage: 50,
  resetTimeout: 30000
};

export const createCircuitBreaker = (fn) => {
  return new CircuitBreaker(fn, options);
};
```

**Task 2: Retry Logic (60 min)**
```typescript
// src/utils/retry.ts
import retry from 'async-retry';

export const withRetry = async (fn, options = {}) => {
  return retry(fn, {
    retries: 3,
    minTimeout: 1000,
    maxTimeout: 5000,
    ...options
  });
};
```

**Task 3: Integration (90 min)**

Apply patterns to all external calls.

**Deliverables:**
- [ ] Circuit breakers on all external calls
- [ ] Retry logic with exponential backoff
- [ ] Timeout handling
- [ ] Bulkhead for database connections

---

### Day 8 – Observability Stack (3-4 hours)

**🎯 Goals:**
- Set up Prometheus metrics
- Configure Grafana dashboards
- Add Jaeger tracing
- Implement structured logging

**Activities:**

**Task 1: Prometheus & Grafana (90 min)**
```bash
# docker-compose.yml
prometheus:
  image: prom/prometheus
  volumes:
    - ./prometheus.yml:/etc/prometheus/prometheus.yml

grafana:
  image: grafana/grafana
  ports:
    - "3001:3000"
```

Add metrics to services:
```typescript
import { register, Counter, Histogram } from 'prom-client';

const httpRequestDuration = new Histogram({
  name: 'http_request_duration_seconds',
  help: 'Duration of HTTP requests in seconds',
  labelNames: ['method', 'route', 'status_code']
});
```

**Task 2: Jaeger Tracing (90 min)**
```bash
npm install jaeger-client
```

**Task 3: ELK Stack (60 min)**

Configure centralized logging.

**Deliverables:**
- [ ] Prometheus collecting metrics
- [ ] Grafana dashboards created
- [ ] Jaeger tracing requests
- [ ] Centralized logging with ELK

---

### Day 9 – Containerization & Docker Compose (3-4 hours)

**🎯 Goals:**
- Create Dockerfiles for all services
- Create docker-compose.yml
- Test local deployment
- Optimize images

**Activities:**

**Task 1: Dockerfiles (120 min)**

Each service needs:
```dockerfile
FROM node:18-alpine AS dependencies
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production

FROM node:18-alpine AS release
WORKDIR /app
COPY --from=dependencies /app/node_modules ./node_modules
COPY . .
EXPOSE 3000
CMD ["node", "src/index.js"]
```

**Task 2: Docker Compose (90 min)**
```yaml
version: '3.8'
services:
  api-gateway:
    build: ./services/api-gateway
    ports:
      - "8000:8000"
    depends_on:
      - auth-service
      - user-service
  
  auth-service:
    build: ./services/auth-service
    environment:
      - DB_HOST=postgres
  
  # ... other services
```

**Task 3: Testing (30 min)**
```bash
docker-compose up --build
```

**Deliverables:**
- [ ] All services containerized
- [ ] docker-compose.yml working
- [ ] Environment variables configured
- [ ] Health checks passing

---

### Day 10 – Kubernetes Deployment (3-4 hours)

**🎯 Goals:**
- Create K8s manifests
- Deploy to Minikube
- Configure HPA
- Set up Helm charts

**Activities:**

**Task 1: Kubernetes Manifests (120 min)**

For each service:
```yaml
# k8s/auth-service/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: auth-service
spec:
  replicas: 3
  selector:
    matchLabels:
      app: auth-service
  template:
    metadata:
      labels:
        app: auth-service
    spec:
      containers:
      - name: auth-service
        image: auth-service:latest
        ports:
        - containerPort: 3000
        env:
        - name: DB_HOST
          value: postgres
        resources:
          requests:
            memory: "128Mi"
            cpu: "100m"
          limits:
            memory: "512Mi"
            cpu: "500m"
```

**Task 2: Helm Charts (90 min)**
```bash
helm create ecommerce-platform
# Customize values.yaml
```

**Task 3: Deployment (30 min)**
```bash
# Deploy to Minikube
eval $(minikube docker-env)
docker-compose build
kubectl apply -f k8s/
```

**Deliverables:**
- [ ] K8s manifests for all services
- [ ] Helm charts created
- [ ] Deployed to Minikube
- [ ] HPA configured
- [ ] Services accessible

---

### Day 11 – CI/CD Pipeline (3-4 hours)

**🎯 Goals:**
- Create GitHub Actions workflows
- Implement automated testing
- Add Docker image building
- Configure K8s deployment

**Activities:**

**Task 1: Test Pipeline (90 min)**
```yaml
# .github/workflows/test.yml
name: Test

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-node@v3
        with:
          node-version: '18'
      - run: npm ci
      - run: npm test
      - run: npm run lint
```

**Task 2: Build & Push (90 min)**
```yaml
# .github/workflows/build.yml
name: Build and Push

on:
  push:
    branches: [main]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: docker/build-push-action@v4
        with:
          push: true
          tags: ${{ secrets.DOCKER_REGISTRY }}/auth-service:${{ github.sha }}
```

**Task 3: Deploy Pipeline (60 min)**
```yaml
# .github/workflows/deploy.yml
name: Deploy to K8s

on:
  workflow_run:
    workflows: ["Build and Push"]
    types: [completed]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - name: Deploy to Kubernetes
        run: |
          kubectl set image deployment/auth-service auth-service=${{ secrets.DOCKER_REGISTRY }}/auth-service:${{ github.sha }}
```

**Deliverables:**
- [ ] Test pipeline running
- [ ] Build pipeline creating images
- [ ] Deploy pipeline updating K8s
- [ ] All pipelines passing

---

### Day 12 – Documentation & Demo (2.5-3 hours)

**🎯 Goals:**
- Complete documentation
- Create demo video/script
- Write comprehensive README
- Create presentation

**Activities:**

**Task 1: Documentation (90 min)**

Complete:
- README.md with setup instructions
- ARCHITECTURE.md with diagrams
- API documentation (Swagger/Postman)
- Deployment guide
- Troubleshooting guide

**Task 2: Demo Preparation (60 min)**

Create demo script:
1. User registration
2. Browse products
3. Add to cart
4. Place order
5. Payment processing
6. Order confirmation
7. Show monitoring dashboards
8. Demonstrate resilience (kill service)

**Task 3: Video/Presentation (30 min)**

Record screen or create slides showing:
- Architecture overview
- Key features
- Running system
- Monitoring dashboards
- Code highlights

**Deliverables:**
- [ ] Complete README.md
- [ ] Architecture documentation
- [ ] API documentation
- [ ] Demo video/script
- [ ] Presentation slides

---

## ✅ Final Project Checklist

### Core Functionality
- [ ] All 8 services running
- [ ] API Gateway routing working
- [ ] User authentication functional
- [ ] Product catalog searchable
- [ ] Order Saga working (happy path)
- [ ] Order Saga compensation working (failure path)
- [ ] Payment processing (mock)
- [ ] Notifications sending

### Technical Requirements
- [ ] Docker containers for all services
- [ ] docker-compose.yml working
- [ ] Kubernetes manifests complete
- [ ] Helm charts (optional)
- [ ] CI/CD pipelines functional

### Observability
- [ ] Structured logging implemented
- [ ] Prometheus metrics collecting
- [ ] Grafana dashboards created
- [ ] Jaeger tracing working
- [ ] Health checks on all services

### Resilience
- [ ] Circuit breakers implemented
- [ ] Retry logic with backoff
- [ ] Timeout handling
- [ ] Rate limiting on API Gateway
- [ ] Graceful shutdown

### Security
- [ ] JWT authentication
- [ ] API key for service-to-service
- [ ] HTTPS/TLS (optional)
- [ ] Input validation
- [ ] SQL injection prevention
- [ ] CORS configured

### Testing
- [ ] Unit tests (>60% coverage)
- [ ] Integration tests
- [ ] E2E test for order flow
- [ ] Load testing results documented

### Documentation
- [ ] README.md complete
- [ ] Architecture diagrams
- [ ] API documentation
- [ ] Setup instructions
- [ ] Troubleshooting guide
- [ ] Demo video/script

---

## 🎓 Learning Outcomes

After completing this capstone, you will have:

✅ Built a production-grade microservices system  
✅ Implemented all major architectural patterns  
✅ Mastered Docker and Kubernetes  
✅ Set up complete CI/CD pipelines  
✅ Implemented comprehensive observability  
✅ Applied resilience patterns  
✅ Secured microservices with JWT  
✅ Managed distributed transactions with Saga  
✅ Created portfolio-worthy project  

---

## 📚 Additional Resources

**Code Examples:**
- [Solution Repository](https://github.com/your-org/ecommerce-microservices-solution)
- [Video Walkthrough](https://youtube.com/...)

**Reference Implementations:**
- Netflix OSS Microservices
- Uber's Microservices Architecture
- Amazon Prime Video Architecture

**Further Reading:**
- [Microservices Patterns](https://microservices.io/patterns/)
- [12-Factor App](https://12factor.net/)
- [Cloud Native Patterns](https://www.cnpatterns.org/)

---

## 🎉 Congratulations!

You've completed the 12-week microservices roadmap and built a production-grade application!

### Next Steps

1. **Deploy to Cloud** - AWS, GCP, or Azure
2. **Add More Features** - Reviews, recommendations, analytics
3. **Contribute to Open Source** - Apply your skills
4. **Share Your Project** - LinkedIn, GitHub, blog posts
5. **Keep Learning** - Service mesh, advanced patterns

### Share Your Success

- Star this repository ⭐
- Share on LinkedIn with #MicroservicesJourney
- Tweet your completion with @mention
- Join our Discord community
- Contribute improvements back

---

**🏆 You're now a Microservices Expert!**

**[← Back to Week 11](./week11.md)** | **[↑ Roadmap Overview](../roadmap-overview.md)**

---

*Last Updated: November 26, 2025*
- **Responsibilities:**
  - Email notifications
  - SMS notifications (optional)
  - Push notifications (optional)
- **Technology:** Node.js, TypeScript, SendGrid

## Infrastructure

### Messaging
- **Kafka:** Event streaming
- **Topics:**
  - `user.registered`
  - `order.created`
  - `order.confirmed`
  - `payment.processed`
  - `payment.failed`
  - `notification.sent`

### Caching
- **Redis:** Session storage, cache

### Observability
- **Prometheus:** Metrics collection
- **Grafana:** Visualization
- **Jaeger:** Distributed tracing
- **ELK/Loki:** Log aggregation

### Container Orchestration
- **Kubernetes:** Production deployment
- **Docker Compose:** Local development

## Communication Patterns

### Synchronous (REST)
- API Gateway → Services
- User queries
- Product catalog

### Asynchronous (Events)
- Order creation flow
- Payment processing
- Notifications

## Data Flow: Order Creation

```
1. User → API Gateway → Order Service
   POST /api/orders

2. Order Service → Kafka
   Publish: order.created

3. Payment Service ← Kafka
   Subscribe: order.created
   Process payment

4. Payment Service → Kafka
   Publish: payment.processed OR payment.failed

5. Order Service ← Kafka
   Subscribe: payment.processed
   Update order status

6. Notification Service ← Kafka
   Subscribe: order.confirmed
   Send confirmation email
```

## Security

- **Authentication:** JWT with Keycloak
- **Authorization:** RBAC (Role-Based Access Control)
- **API Gateway:** Rate limiting, CORS
- **Services:** mTLS for internal communication
- **Secrets:** Kubernetes Secrets

## Resilience

- **Circuit Breakers:** Opossum for external calls
- **Retries:** Exponential backoff
- **Timeouts:** Connection, request, total
- **Bulkhead:** Separate connection pools
```

🎯 **Task 2:** Define Data Models (90 min)

```typescript
// shared/types/models.ts

// User Service Models
export interface User {
  id: string;
  email: string;
  password: string; // hashed
  firstName: string;
  lastName: string;
  role: 'user' | 'admin';
  isActive: boolean;
  createdAt: Date;
  updatedAt: Date;
}

export interface UserProfile {
  userId: string;
  phone?: string;
  address?: Address;
  preferences: UserPreferences;
}

export interface Address {
  street: string;
  city: string;
  state: string;
  country: string;
  zipCode: string;
}

export interface UserPreferences {
  emailNotifications: boolean;
  smsNotifications: boolean;
}

// Product Service Models
export interface Product {
  id: string;
  name: string;
  description: string;
  price: number;
  category: string;
  stock: number;
  images: string[];
  attributes: Record<string, any>;
  isActive: boolean;
  createdAt: Date;
  updatedAt: Date;
}

export interface Category {
  id: string;
  name: string;
  slug: string;
  parentId?: string;
}

// Order Service Models
export interface Order {
  id: string;
  userId: string;
  items: OrderItem[];
  totalAmount: number;
  status: OrderStatus;
  shippingAddress: Address;
  billingAddress: Address;
  paymentId?: string;
  createdAt: Date;
  updatedAt: Date;
}

export interface OrderItem {
  productId: string;
  productName: string;
  quantity: number;
  price: number;
  subtotal: number;
}

export enum OrderStatus {
  PENDING = 'PENDING',
  PAYMENT_PROCESSING = 'PAYMENT_PROCESSING',
  CONFIRMED = 'CONFIRMED',
  PROCESSING = 'PROCESSING',
  SHIPPED = 'SHIPPED',
  DELIVERED = 'DELIVERED',
  CANCELLED = 'CANCELLED',
  FAILED = 'FAILED',
}

// Payment Service Models
export interface Payment {
  id: string;
  orderId: string;
  userId: string;
  amount: number;
  currency: string;
  method: PaymentMethod;
  status: PaymentStatus;
  transactionId?: string;
  errorMessage?: string;
  createdAt: Date;
  updatedAt: Date;
}

export enum PaymentMethod {
  CREDIT_CARD = 'CREDIT_CARD',
  DEBIT_CARD = 'DEBIT_CARD',
  PAYPAL = 'PAYPAL',
  BANK_TRANSFER = 'BANK_TRANSFER',
}

export enum PaymentStatus {
  PENDING = 'PENDING',
  PROCESSING = 'PROCESSING',
  COMPLETED = 'COMPLETED',
  FAILED = 'FAILED',
  REFUNDED = 'REFUNDED',
}

// Event Models
export interface UserRegisteredEvent {
  eventType: 'user.registered';
  timestamp: Date;
  data: {
    userId: string;
    email: string;
    firstName: string;
  };
}

export interface OrderCreatedEvent {
  eventType: 'order.created';
  timestamp: Date;
  data: {
    orderId: string;
    userId: string;
    totalAmount: number;
    items: OrderItem[];
  };
}

export interface PaymentProcessedEvent {
  eventType: 'payment.processed';
  timestamp: Date;
  data: {
    paymentId: string;
    orderId: string;
    amount: number;
    status: PaymentStatus;
  };
}
```

🎯 **Task 3:** Create API Contracts (90 min)

```yaml
# docs/api-contracts/openapi.yaml
openapi: 3.0.3
info:
  title: E-Commerce Microservices API
  version: 1.0.0
  description: Complete API documentation for the e-commerce platform

servers:
  - url: http://localhost:8000
    description: Local development
  - url: https://staging-api.example.com
    description: Staging environment
  - url: https://api.example.com
    description: Production

paths:
  # User Service
  /api/users/register:
    post:
      summary: Register new user
      tags: [Users]
      requestBody:
        required: true
        content:
          application/json:
            schema:
              type: object
              required: [email, password, firstName, lastName]
              properties:
                email:
                  type: string
                  format: email
                password:
                  type: string
                  minLength: 8
                firstName:
                  type: string
                lastName:
                  type: string
      responses:
        '201':
          description: User created successfully
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/User'
        '400':
          $ref: '#/components/responses/BadRequest'
        '409':
          description: Email already exists

  /api/users/login:
    post:
      summary: User login
      tags: [Users]
      requestBody:
        required: true
        content:
          application/json:
            schema:
              type: object
              required: [email, password]
              properties:
                email:
                  type: string
                password:
                  type: string
      responses:
        '200':
          description: Login successful
          content:
            application/json:
              schema:
                type: object
                properties:
                  accessToken:
                    type: string
                  refreshToken:
                    type: string
                  user:
                    $ref: '#/components/schemas/User'
        '401':
          description: Invalid credentials

  # Product Service
  /api/products:
    get:
      summary: List products
      tags: [Products]
      parameters:
        - name: page
          in: query
          schema:
            type: integer
            default: 1
        - name: limit
          in: query
          schema:
            type: integer
            default: 20
        - name: category
          in: query
          schema:
            type: string
        - name: search
          in: query
          schema:
            type: string
      responses:
        '200':
          description: Products list
          content:
            application/json:
              schema:
                type: object
                properties:
                  data:
                    type: array
                    items:
                      $ref: '#/components/schemas/Product'
                  pagination:
                    $ref: '#/components/schemas/Pagination'

  /api/products/{id}:
    get:
      summary: Get product by ID
      tags: [Products]
      parameters:
        - name: id
          in: path
          required: true
          schema:
            type: string
      responses:
        '200':
          description: Product details
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/Product'
        '404':
          $ref: '#/components/responses/NotFound'

  # Order Service
  /api/orders:
    post:
      summary: Create order
      tags: [Orders]
      security:
        - BearerAuth: []
      requestBody:
        required: true
        content:
          application/json:
            schema:
              $ref: '#/components/schemas/CreateOrderRequest'
      responses:
        '201':
          description: Order created
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/Order'
        '400':
          $ref: '#/components/responses/BadRequest'
        '401':
          $ref: '#/components/responses/Unauthorized'

    get:
      summary: List user orders
      tags: [Orders]
      security:
        - BearerAuth: []
      parameters:
        - name: status
          in: query
          schema:
            type: string
            enum: [PENDING, CONFIRMED, PROCESSING, SHIPPED, DELIVERED, CANCELLED]
      responses:
        '200':
          description: Orders list
          content:
            application/json:
              schema:
                type: array
                items:
                  $ref: '#/components/schemas/Order'

  /api/orders/{id}:
    get:
      summary: Get order by ID
      tags: [Orders]
      security:
        - BearerAuth: []
      parameters:
        - name: id
          in: path
          required: true
          schema:
            type: string
      responses:
        '200':
          description: Order details
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/Order'
        '404':
          $ref: '#/components/responses/NotFound'

components:
  securitySchemes:
    BearerAuth:
      type: http
      scheme: bearer
      bearerFormat: JWT

  schemas:
    User:
      type: object
      properties:
        id:
          type: string
        email:
          type: string
        firstName:
          type: string
        lastName:
          type: string
        role:
          type: string
          enum: [user, admin]
        createdAt:
          type: string
          format: date-time

    Product:
      type: object
      properties:
        id:
          type: string
        name:
          type: string
        description:
          type: string
        price:
          type: number
        category:
          type: string
        stock:
          type: integer
        images:
          type: array
          items:
            type: string

    Order:
      type: object
      properties:
        id:
          type: string
        userId:
          type: string
        items:
          type: array
          items:
            $ref: '#/components/schemas/OrderItem'
        totalAmount:
          type: number
        status:
          type: string
        createdAt:
          type: string
          format: date-time

    OrderItem:
      type: object
      properties:
        productId:
          type: string
        productName:
          type: string
        quantity:
          type: integer
        price:
          type: number
        subtotal:
          type: number

    CreateOrderRequest:
      type: object
      required: [items, shippingAddress]
      properties:
        items:
          type: array
          items:
            type: object
            properties:
              productId:
                type: string
              quantity:
                type: integer
        shippingAddress:
          $ref: '#/components/schemas/Address'
        billingAddress:
          $ref: '#/components/schemas/Address'

    Address:
      type: object
      properties:
        street:
          type: string
        city:
          type: string
        state:
          type: string
        country:
          type: string
        zipCode:
          type: string

    Pagination:
      type: object
      properties:
        page:
          type: integer
        limit:
          type: integer
        total:
          type: integer
        totalPages:
          type: integer

  responses:
    BadRequest:
      description: Bad request
      content:
        application/json:
          schema:
            type: object
            properties:
              error:
                type: string
              message:
                type: string
              details:
                type: array
                items:
                  type: object

    Unauthorized:
      description: Unauthorized
      content:
        application/json:
          schema:
            type: object
            properties:
              error:
                type: string
              message:
                type: string

    NotFound:
      description: Resource not found
      content:
        application/json:
          schema:
            type: object
            properties:
              error:
                type: string
              message:
                type: string
```

---

## 📝 Week 12 Final Assessment

### Deliverables Checklist

✅ **Complete Implementation**
- [ ] 6 microservices implemented
- [ ] RESTful APIs with proper error handling
- [ ] Database schemas and migrations
- [ ] Event-driven architecture with Kafka
- [ ] Saga pattern for distributed transactions

✅ **Infrastructure**
- [ ] Docker containerization
- [ ] Kubernetes deployment
- [ ] CI/CD pipeline with GitHub Actions
- [ ] Infrastructure as Code

✅ **Observability**
- [ ] Structured logging with correlation IDs
- [ ] Prometheus metrics
- [ ] Grafana dashboards
- [ ] Jaeger distributed tracing

✅ **Quality Assurance**
- [ ] Unit tests (>80% coverage)
- [ ] Integration tests
- [ ] Load tests with k6
- [ ] Performance benchmarks

✅ **Security**
- [ ] JWT authentication
- [ ] Role-based authorization
- [ ] Rate limiting
- [ ] Secrets management

✅ **Documentation**
- [ ] Architecture documentation
- [ ] API documentation (OpenAPI)
- [ ] Deployment guide
- [ ] README with setup instructions
- [ ] Lessons learned document

✅ **Demo**
- [ ] Working demo video
- [ ] Presentation slides
- [ ] GitHub repository
