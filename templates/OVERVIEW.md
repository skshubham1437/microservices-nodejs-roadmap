# 🎨 Templates Overview

A visual guide to understanding and using the microservices starter templates.

## 📊 Template Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                  MICROSERVICES TEMPLATES                    │
└─────────────────────────────────────────────────────────────┘

┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐
│  SERVICE LAYER   │  │  API LAYER       │  │  INFRA LAYER     │
└──────────────────┘  └──────────────────┘  └──────────────────┘
        │                     │                      │
        ▼                     ▼                      ▼
┌──────────────┐     ┌──────────────┐      ┌──────────────┐
│ Microservice │     │ API Spec     │      │ Docker       │
│ Template     │     │ (OpenAPI)    │      │ Compose      │
└──────────────┘     └──────────────┘      └──────────────┘
        │                     │                      │
        ▼                     ▼                      ▼
┌──────────────┐     ┌──────────────┐      ┌──────────────┐
│ Kubernetes   │     │ CI/CD        │      │ Monitoring   │
│ Deployment   │     │ Pipeline     │      │ Stack        │
└──────────────┘     └──────────────┘      └──────────────┘
```

## 🏗️ Microservice Template Structure

```
microservice/
│
├── src/                          # Source code
│   ├── index.js                  # 🚀 Entry point with Express setup
│   ├── config/
│   │   └── database.js           # 🗄️ Database configuration
│   ├── middleware/
│   │   ├── errorHandler.js       # ❌ Global error handling
│   │   ├── validator.js          # ✅ Request validation (Joi)
│   │   └── metrics.js            # 📊 Prometheus metrics
│   ├── routes/
│   │   └── index.js              # 🛣️ API route definitions
│   ├── controllers/              # 🎮 Request handlers (create these)
│   ├── services/                 # 💼 Business logic (create these)
│   ├── models/                   # 📋 Data models (create these)
│   └── utils/
│       └── logger.js             # 📝 Winston logger
│
├── tests/                        # Test files
│   └── example.test.js           # 🧪 Jest test example
│
├── .env.example                  # 🔑 Environment variables template
├── .gitignore                    # 🚫 Git ignore rules
├── .eslintrc.js                  # 📏 ESLint configuration
├── Dockerfile                    # 🐳 Docker image definition
├── docker-compose.yml            # 🐳 Local development setup
├── healthcheck.js                # ❤️ Health check script
├── jest.config.js                # 🧪 Jest configuration
├── package.json                  # 📦 Dependencies and scripts
└── README.md                     # 📖 Service documentation
```

## 🔄 Development Workflow

```
┌─────────────────────────────────────────────────────────────┐
│                    DEVELOPMENT FLOW                          │
└─────────────────────────────────────────────────────────────┘

1️⃣  CREATE SERVICE
    │
    ├── ./setup-service.sh my-service "Description"
    │   └── Generates complete service structure
    │
2️⃣  DEVELOP LOCALLY
    │
    ├── npm run dev (with nodemon)
    │   └── Auto-reload on file changes
    │
3️⃣  TEST
    │
    ├── npm test (Jest)
    │   └── Unit & integration tests
    │
4️⃣  CONTAINERIZE
    │
    ├── docker build -t my-service .
    │   └── Creates Docker image
    │
5️⃣  DEPLOY
    │
    ├── kubectl apply -f k8s/
    │   └── Deploy to Kubernetes
    │
6️⃣  MONITOR
    │
    └── View metrics in Grafana
        └── http://localhost:3001
```

## 📋 Template Selection Guide

### Choose Your Template Based on Week:

```
Week 1-2: Foundation
┌─────────────────────────┐
│ ✅ Microservice Template│
│ ✅ API Spec Template    │
│ ⬜ Docker Compose       │
│ ⬜ Kubernetes           │
│ ⬜ CI/CD                │
└─────────────────────────┘

Week 3-4: Communication & Data
┌─────────────────────────┐
│ ✅ Microservice Template│
│ ✅ API Spec Template    │
│ ✅ Docker Compose       │
│ ✅ Infrastructure Stack │
│ ⬜ Kubernetes           │
│ ⬜ CI/CD                │
└─────────────────────────┘

Week 5-8: Security & Orchestration
┌─────────────────────────┐
│ ✅ Microservice Template│
│ ✅ API Spec Template    │
│ ✅ Docker Compose       │
│ ✅ Infrastructure Stack │
│ ✅ Kubernetes           │
│ ⬜ CI/CD                │
└─────────────────────────┘

Week 9-12: Production Ready
┌─────────────────────────┐
│ ✅ Microservice Template│
│ ✅ API Spec Template    │
│ ✅ Docker Compose       │
│ ✅ Infrastructure Stack │
│ ✅ Kubernetes           │
│ ✅ CI/CD                │
│ ✅ Monitoring Stack     │
└─────────────────────────┘
```

## 🎯 Use Case Examples

### Example 1: Simple REST API (Week 2)

```bash
# 1. Create service
./templates/setup-service.sh user-service "Manages users"

# 2. Add routes
cat > services/user-service/src/routes/userRoutes.js << 'EOF'
const express = require('express');
const router = express.Router();

router.get('/', (req, res) => {
  res.json({ message: 'Get all users' });
});

router.post('/', (req, res) => {
  res.status(201).json({ message: 'User created' });
});

module.exports = router;
EOF

# 3. Register routes
# Edit src/routes/index.js to include userRoutes

# 4. Run
cd services/user-service
npm run dev
```

### Example 2: Service with Database (Week 4)

```bash
# 1. Start infrastructure
docker-compose -f templates/docker-compose-infrastructure.yml up -d postgres

# 2. Create service
./templates/setup-service.sh order-service "Manages orders"

# 3. Install database packages
cd services/order-service
npm install sequelize pg pg-hstore

# 4. Configure database
# Update .env with DB credentials

# 5. Create models
mkdir src/models
# Add Sequelize models

# 6. Run
npm run dev
```

### Example 3: Full Production Setup (Week 10+)

```bash
# 1. Start all infrastructure
docker-compose -f templates/docker-compose-infrastructure.yml up -d

# 2. Create services
./templates/setup-service.sh auth-service "Authentication"
./templates/setup-service.sh product-service "Products"

# 3. Add Kubernetes deployments
cp templates/kubernetes-deployment.yaml services/auth-service/k8s/
cp templates/kubernetes-deployment.yaml services/product-service/k8s/

# 4. Setup CI/CD
cp templates/github-actions-ci.yaml services/auth-service/.github/workflows/ci.yml

# 5. Deploy
kubectl apply -f services/auth-service/k8s/
kubectl apply -f services/product-service/k8s/

# 6. Monitor
open http://localhost:3001  # Grafana
open http://localhost:16686 # Jaeger
```

## 🔌 Infrastructure Ports Reference

```
┌───────────────┬──────────┬─────────────────────────────┐
│ Service       │ Port     │ Purpose                     │
├───────────────┼──────────┼─────────────────────────────┤
│ PostgreSQL    │ 5432     │ Relational database         │
│ MongoDB       │ 27017    │ Document database           │
│ Redis         │ 6379     │ Cache/session store         │
│ RabbitMQ      │ 5672     │ Message queue (AMQP)        │
│ RabbitMQ UI   │ 15672    │ Management interface        │
│ Kafka         │ 9092     │ Event streaming             │
│ Prometheus    │ 9090     │ Metrics collection          │
│ Grafana       │ 3001     │ Metrics visualization       │
│ Jaeger        │ 16686    │ Distributed tracing UI      │
│ Elasticsearch │ 9200     │ Log storage/search          │
│ Kibana        │ 5601     │ Log visualization           │
└───────────────┴──────────┴─────────────────────────────┘
```

## 🛠️ Customization Patterns

### Pattern 1: Add Authentication

```javascript
// src/middleware/auth.js
const jwt = require('jsonwebtoken');

const authenticate = (req, res, next) => {
  const token = req.headers.authorization?.split(' ')[1];
  if (!token) return res.status(401).json({ error: 'No token' });
  
  try {
    req.user = jwt.verify(token, process.env.JWT_SECRET);
    next();
  } catch (err) {
    res.status(401).json({ error: 'Invalid token' });
  }
};

module.exports = authenticate;
```

### Pattern 2: Add Database Model

```javascript
// src/models/User.js
const { DataTypes } = require('sequelize');

module.exports = (sequelize) => {
  return sequelize.define('User', {
    id: {
      type: DataTypes.UUID,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true,
    },
    email: {
      type: DataTypes.STRING,
      allowNull: false,
      unique: true,
    },
    name: DataTypes.STRING,
  });
};
```

### Pattern 3: Add Service Layer

```javascript
// src/services/userService.js
const logger = require('../utils/logger');

class UserService {
  async createUser(userData) {
    logger.info('Creating user', { email: userData.email });
    // Business logic here
    return { id: '123', ...userData };
  }
  
  async getUser(id) {
    logger.info('Fetching user', { id });
    // Fetch from database
    return { id, name: 'John Doe' };
  }
}

module.exports = new UserService();
```

## 📈 Scaling Your Setup

```
Development (1-2 services)
├── templates/microservice/
└── docker-compose.yml

                ↓

Production (5+ services)
├── services/
│   ├── auth-service/
│   ├── user-service/
│   ├── product-service/
│   ├── order-service/
│   └── notification-service/
├── k8s/
│   ├── namespace.yaml
│   ├── services/
│   └── ingress.yaml
└── monitoring/
    ├── prometheus/
    ├── grafana/
    └── alertmanager/
```

## 🎓 Learning Path

```
┌────────────┐
│   Week 1   │  Learn concepts → Use basic template
└──────┬─────┘
       │
┌──────▼─────┐
│   Week 2   │  Build first service → Use API spec
└──────┬─────┘
       │
┌──────▼─────┐
│  Week 3-4  │  Add messaging → Use infrastructure stack
└──────┬─────┘
       │
┌──────▼─────┐
│  Week 5-6  │  Containerize → Use Docker templates
└──────┬─────┘
       │
┌──────▼─────┐
│  Week 7-8  │  Orchestrate → Use Kubernetes templates
└──────┬─────┘
       │
┌──────▼─────┐
│ Week 9-10  │  Monitor → Use observability stack
└──────┬─────┘
       │
┌──────▼─────┐
│ Week 11-12 │  Automate → Use CI/CD template
└────────────┘
```

## 🚀 Quick Commands Cheat Sheet

```bash
# Create new service
./templates/setup-service.sh SERVICE_NAME "Description"

# Start infrastructure
docker-compose -f templates/docker-compose-infrastructure.yml up -d

# Stop infrastructure
docker-compose -f templates/docker-compose-infrastructure.yml down

# View logs
docker-compose -f templates/docker-compose-infrastructure.yml logs -f SERVICE

# Check service health
curl http://localhost:3000/health

# Run tests
npm test

# Build Docker image
docker build -t my-service:latest .

# Deploy to Kubernetes
kubectl apply -f k8s/

# View Kubernetes pods
kubectl get pods

# Port forward
kubectl port-forward svc/my-service 3000:80

# View metrics
open http://localhost:9090  # Prometheus
open http://localhost:3001  # Grafana
```

## 📚 Additional Resources

- [Full Template Documentation](./README.md)
- [Quick Reference](./QUICK_REFERENCE.md)
- [Troubleshooting Guide](./README.md#-troubleshooting)
- [Main Roadmap](../README.md)

---

**Ready to start?** Run `./templates/setup-service.sh my-first-service "My first microservice"` and begin your journey! 🚀

