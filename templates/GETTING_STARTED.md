# 🚀 Getting Started with Templates

A step-by-step guide to using the microservices starter templates.

## ⚡ 5-Minute Quick Start

### Step 1: Create Your First Service

```bash
cd templates
./setup-service.sh my-first-service "My first microservice"
```

### Step 2: Navigate to Your Service

```bash
cd ../services/my-first-service
```

### Step 3: Install Dependencies

```bash
npm install
```

### Step 4: Configure Environment

```bash
cp .env.example .env
# Edit .env with your preferred editor
```

### Step 5: Run Your Service

```bash
npm run dev
```

### Step 6: Test It

```bash
# In another terminal
curl http://localhost:3000/health

# Expected response:
# {"status":"healthy","service":"my-first-service","timestamp":"..."}
```

🎉 **Congratulations!** You've created your first microservice!

---

## 📚 Next Steps by Experience Level

### 🌱 Beginner (Week 2-4)

#### 1. Add Your First Route

Create `src/routes/itemRoutes.js`:
```javascript
const express = require('express');
const router = express.Router();

router.get('/', (req, res) => {
  res.json({ items: [] });
});

router.post('/', (req, res) => {
  res.status(201).json({ message: 'Item created', item: req.body });
});

module.exports = router;
```

Update `src/routes/index.js`:
```javascript
const express = require('express');
const router = express.Router();
const itemRoutes = require('./itemRoutes');

router.use('/items', itemRoutes);

router.get('/', (req, res) => {
  res.json({ 
    message: 'API is running',
    version: '1.0.0',
  });
});

module.exports = router;
```

Test it:
```bash
curl http://localhost:3000/api/items
```

#### 2. Add Simple Validation

Create `src/schemas/itemSchema.js`:
```javascript
const Joi = require('joi');

const createItemSchema = Joi.object({
  name: Joi.string().required().min(3).max(100),
  description: Joi.string().max(500),
  price: Joi.number().positive(),
});

module.exports = { createItemSchema };
```

Update your route to use validation:
```javascript
const validate = require('../middleware/validator');
const { createItemSchema } = require('../schemas/itemSchema');

router.post('/', validate(createItemSchema), (req, res) => {
  res.status(201).json({ message: 'Item created', item: req.body });
});
```

#### 3. Run Tests

```bash
npm test
```

---

### 🌿 Intermediate (Week 5-8)

#### 1. Add Database Support

Install PostgreSQL packages:
```bash
npm install pg sequelize
```

Create a model in `src/models/Item.js`:
```javascript
const { DataTypes } = require('sequelize');

module.exports = (sequelize) => {
  return sequelize.define('Item', {
    id: {
      type: DataTypes.UUID,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true,
    },
    name: {
      type: DataTypes.STRING,
      allowNull: false,
    },
    description: DataTypes.TEXT,
    price: {
      type: DataTypes.DECIMAL(10, 2),
      allowNull: false,
    },
  });
};
```

#### 2. Add Service Layer

Create `src/services/itemService.js`:
```javascript
const logger = require('../utils/logger');

class ItemService {
  constructor(itemModel) {
    this.Item = itemModel;
  }

  async getAllItems() {
    logger.info('Fetching all items');
    return await this.Item.findAll();
  }

  async createItem(itemData) {
    logger.info('Creating item', { name: itemData.name });
    return await this.Item.create(itemData);
  }

  async getItemById(id) {
    logger.info('Fetching item', { id });
    const item = await this.Item.findByPk(id);
    if (!item) {
      throw new Error('Item not found');
    }
    return item;
  }
}

module.exports = ItemService;
```

#### 3. Containerize Your Service

```bash
# Build Docker image
docker build -t my-first-service:latest .

# Run container
docker run -p 3000:3000 --env-file .env my-first-service:latest

# Or use Docker Compose
docker-compose up
```

---

### 🌳 Advanced (Week 9-12)

#### 1. Start Full Infrastructure

```bash
cd ../../templates
docker-compose -f docker-compose-infrastructure.yml up -d

# Verify services are running
docker ps

# Access management UIs:
# - Grafana: http://localhost:3001
# - RabbitMQ: http://localhost:15672
# - Jaeger: http://localhost:16686
```

#### 2. Deploy to Kubernetes

Create Kubernetes manifests:
```bash
cd ../services/my-first-service
mkdir k8s
cp ../../templates/kubernetes-deployment.yaml k8s/deployment.yaml
```

Edit `k8s/deployment.yaml` and replace placeholders:
- `{{SERVICE_NAME}}` → `my-first-service`
- `{{DOCKER_IMAGE}}` → `your-registry/my-first-service`
- `{{VERSION}}` → `latest`

Deploy:
```bash
kubectl apply -f k8s/deployment.yaml
kubectl get pods
kubectl logs -f <pod-name>
```

#### 3. Setup CI/CD

```bash
mkdir -p .github/workflows
cp ../../templates/github-actions-ci.yaml .github/workflows/ci.yml

# Add secrets to GitHub repo:
# - KUBE_CONFIG
# - GITHUB_TOKEN (automatic)

git add .github/workflows/ci.yml
git commit -m "Add CI/CD pipeline"
git push
```

---

## 🎯 Common Use Cases

### Use Case 1: REST API with Database

```bash
# 1. Create service
./templates/setup-service.sh user-service "Manages users"

# 2. Start PostgreSQL
docker-compose -f templates/docker-compose-infrastructure.yml up -d postgres

# 3. Install database packages
cd services/user-service
npm install sequelize pg pg-hstore

# 4. Add models, services, and routes
# 5. Run
npm run dev
```

### Use Case 2: Message Consumer

```bash
# 1. Create service
./templates/setup-service.sh email-service "Sends emails"

# 2. Start RabbitMQ
docker-compose -f templates/docker-compose-infrastructure.yml up -d rabbitmq

# 3. Install messaging packages
cd services/email-service
npm install amqplib

# 4. Add consumer logic
# 5. Run
npm run dev
```

### Use Case 3: Multiple Interconnected Services

```bash
# Create services
./templates/setup-service.sh auth-service "Authentication"
./templates/setup-service.sh user-service "User management"
./templates/setup-service.sh product-service "Product catalog"

# Start infrastructure
docker-compose -f templates/docker-compose-infrastructure.yml up -d

# Configure each service and run
# Services can communicate via HTTP or messaging
```

---

## 📋 Checklist for New Services

### Before You Start
- [ ] Have Node.js 18+ installed
- [ ] Have Docker installed (optional but recommended)
- [ ] Know what your service will do
- [ ] Have a database schema in mind (if needed)

### During Setup
- [ ] Run setup script with descriptive name
- [ ] Install dependencies (`npm install`)
- [ ] Copy and configure `.env` file
- [ ] Update README with service-specific info

### Development
- [ ] Add routes in `src/routes/`
- [ ] Add business logic in `src/services/`
- [ ] Add database models in `src/models/`
- [ ] Write tests in `tests/`
- [ ] Run tests frequently (`npm test`)

### Before Deployment
- [ ] All tests passing
- [ ] Environment variables documented
- [ ] API documented (use api-spec-template.yaml)
- [ ] Health check endpoint working
- [ ] Dockerfile builds successfully
- [ ] Docker Compose works locally

### Production Ready
- [ ] Kubernetes manifests created
- [ ] CI/CD pipeline configured
- [ ] Monitoring and logging setup
- [ ] Security review completed
- [ ] Load testing performed
- [ ] Documentation updated

---

## 🐛 Troubleshooting

### Service Won't Start

```bash
# Check if port is in use
lsof -i :3000

# Kill process if needed
kill -9 <PID>

# Check logs
tail -f logs/combined.log
```

### Database Connection Failed

```bash
# Verify database is running
docker ps | grep postgres

# Check connection details in .env
cat .env | grep DB_

# Test connection manually
psql -h localhost -U postgres -d mydb
```

### Tests Failing

```bash
# Clean install
rm -rf node_modules package-lock.json
npm install

# Run tests with verbose output
npm test -- --verbose

# Run specific test
npm test -- tests/example.test.js
```

### Docker Build Issues

```bash
# Clean Docker cache
docker system prune -a

# Build with no cache
docker build --no-cache -t my-service:latest .

# Check Dockerfile syntax
docker build --dry-run -t my-service:latest .
```

---

## 📚 Learn More

- **Full Documentation:** [templates/README.md](./README.md)
- **Quick Commands:** [templates/QUICK_REFERENCE.md](./QUICK_REFERENCE.md)
- **Architecture:** [templates/OVERVIEW.md](./OVERVIEW.md)
- **Template Index:** [templates/INDEX.md](./INDEX.md)
- **Main Roadmap:** [README.md](../README.md)

---

## 💡 Tips & Best Practices

### Development Tips
- Use `npm run dev` for auto-reload during development
- Keep business logic in service layer, not routes
- Write tests as you develop, not after
- Use environment variables for all configuration
- Log important events, but don't over-log

### Code Organization
- One route file per resource (users, products, orders)
- One service file per domain concept
- Keep controllers thin - delegate to services
- Use middleware for cross-cutting concerns
- Organize by feature, not by type

### Testing Strategy
- Unit test services (business logic)
- Integration test routes (API endpoints)
- Mock external dependencies
- Aim for >80% code coverage
- Test error cases, not just happy path

### Security
- Always validate input
- Use helmet middleware (already included)
- Don't expose internal errors to clients
- Use environment variables for secrets
- Keep dependencies updated

---

## 🎓 Next Learning Steps

1. **Week 2-3:** Build basic CRUD APIs
2. **Week 4:** Add database integration
3. **Week 5:** Implement messaging between services
4. **Week 6:** Containerize with Docker
5. **Week 7:** Deploy to Kubernetes
6. **Week 8:** Add resilience patterns
7. **Week 9:** Setup monitoring and observability
8. **Week 10:** Implement CI/CD
9. **Week 11-12:** Build capstone project

---

**Ready to build?** Start with the 5-minute quick start above! 🚀

*Questions? Check the [main roadmap](../README.md) or open an issue.*

