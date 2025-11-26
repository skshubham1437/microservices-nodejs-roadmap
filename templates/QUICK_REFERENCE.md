# Templates Quick Reference Guide

Quick reference for using the microservices starter templates.

## 🚀 Create New Service (Automated)

```bash
cd templates
./setup-service.sh my-service "Service description"
```

This creates a complete service with all dependencies and configuration.

## 📦 Manual Template Usage

### 1. Basic Microservice

**Location:** `templates/microservice/`

**Copy and customize:**
```bash
cp -r templates/microservice my-service
cd my-service
# Replace {{SERVICE_NAME}} with your service name
# Replace {{SERVICE_DESCRIPTION}} with description
npm install
cp .env.example .env
npm run dev
```

**Includes:**
- Express.js server with middleware
- Health check endpoint
- Error handling
- Logging (Winston)
- Testing setup (Jest)
- Docker support
- Docker Compose

### 2. API Specification

**Location:** `templates/api-spec-template.yaml`

**Usage:**
```bash
cp templates/api-spec-template.yaml my-service-api.yaml
# Edit and replace placeholders:
# - {{SERVICE_NAME}}
# - {{RESOURCE_NAME}}
# - {{resource}}
```

**Online editor:** https://editor.swagger.io/

### 3. Kubernetes Deployment

**Location:** `templates/kubernetes-deployment.yaml`

**Usage:**
```bash
cp templates/kubernetes-deployment.yaml k8s/deployment.yaml
# Replace {{SERVICE_NAME}} with your service name
# Replace {{DOCKER_IMAGE}} with your image name
kubectl apply -f k8s/deployment.yaml
```

### 4. CI/CD Pipeline

**Location:** `templates/github-actions-ci.yaml`

**Usage:**
```bash
mkdir -p .github/workflows
cp templates/github-actions-ci.yaml .github/workflows/ci.yml
# Update secrets in GitHub repo settings
```

### 5. Infrastructure Stack

**Location:** `templates/docker-compose-infrastructure.yml`

**Start all infrastructure:**
```bash
docker-compose -f templates/docker-compose-infrastructure.yml up -d
```

**Services included:**
- PostgreSQL (port 5432)
- Redis (port 6379)
- RabbitMQ (port 5672, UI: 15672)
- MongoDB (port 27017)
- Kafka + Zookeeper
- Prometheus (port 9090)
- Grafana (port 3001)
- Jaeger (port 16686)
- Elasticsearch (port 9200)
- Kibana (port 5601)

**Access UIs:**
- RabbitMQ: http://localhost:15672 (admin/admin)
- Grafana: http://localhost:3001 (admin/admin)
- Jaeger: http://localhost:16686
- Kibana: http://localhost:5601
- Prometheus: http://localhost:9090

### 6. Week Template

**Location:** `templates/week-template.md`

**For maintainers creating new weeks:**
```bash
cp templates/week-template.md docs/weeks/week13.md
# Fill in placeholders with week content
```

### 7. Database Migration

**Location:** `templates/migration-template.js`

**Usage with Sequelize:**
```bash
# Install Sequelize CLI
npm install -g sequelize-cli

# Create migration
cp templates/migration-template.js migrations/YYYYMMDD-create-table.js
# Edit migration file
sequelize db:migrate
```

## 🔧 Placeholder Reference

Common placeholders used in templates:

| Placeholder | Example | Description |
|------------|---------|-------------|
| `{{SERVICE_NAME}}` | `user-service` | Service name (kebab-case) |
| `{{SERVICE_DESCRIPTION}}` | `Manages user accounts` | Brief description |
| `{{RESOURCE_NAME}}` | `User` | Primary resource (PascalCase) |
| `{{resource}}` | `users` | Resource plural (lowercase) |
| `{{table_name}}` | `users` | Database table name |
| `{{DOCKER_IMAGE}}` | `myorg/user-service` | Docker image name |
| `{{VERSION}}` | `1.0.0` | Version tag |

## 🎯 Common Workflows

### Create User Service
```bash
./templates/setup-service.sh user-service "Manages user accounts and authentication"
cd ../services/user-service
npm install
cp .env.example .env
npm run dev
```

### Add Database
```bash
cd user-service
npm install pg sequelize
# Update src/config/database.js
# Create models in src/models/
```

### Add API Documentation
```bash
cp templates/api-spec-template.yaml user-service-api.yaml
# Edit spec with your endpoints
# View at: https://editor.swagger.io/
```

### Deploy to Kubernetes
```bash
cp templates/kubernetes-deployment.yaml k8s/user-service.yaml
# Customize resources and environment
kubectl apply -f k8s/user-service.yaml
kubectl get pods
kubectl logs <pod-name>
```

### Setup CI/CD
```bash
mkdir -p .github/workflows
cp templates/github-actions-ci.yaml .github/workflows/ci.yml
# Add secrets to GitHub repo:
# - KUBE_CONFIG (for deployment)
# - DOCKER_TOKEN (if using Docker Hub)
git add .github/workflows/ci.yml
git commit -m "Add CI/CD pipeline"
git push
```

### Start Development Environment
```bash
# Start infrastructure
docker-compose -f templates/docker-compose-infrastructure.yml up -d

# Verify services are running
docker ps

# Check logs
docker-compose -f templates/docker-compose-infrastructure.yml logs -f
```

## 📊 Template Features Matrix

| Feature | Microservice | API Spec | K8s | CI/CD | Infrastructure |
|---------|--------------|----------|-----|-------|----------------|
| Express Server | ✅ | - | - | - | - |
| Health Checks | ✅ | - | ✅ | - | - |
| Logging | ✅ | - | - | - | - |
| Error Handling | ✅ | - | - | - | - |
| Validation | ✅ | ✅ | - | - | - |
| Docker | ✅ | - | ✅ | ✅ | - |
| Testing | ✅ | - | - | ✅ | - |
| Metrics | ✅ | - | - | - | ✅ |
| Auto-scaling | - | - | ✅ | - | - |
| CI/CD | - | - | - | ✅ | - |
| Monitoring | - | - | - | - | ✅ |

## 🔍 Template Combinations

### Minimal Setup (Week 1-2)
- Microservice template
- API specification
- Docker Compose

### Standard Setup (Week 3-6)
- Microservice template
- API specification
- Docker Compose
- Database migrations
- Infrastructure stack (PostgreSQL, Redis)

### Production Setup (Week 7-12)
- Microservice template with metrics
- API specification
- Kubernetes deployment
- CI/CD pipeline
- Full infrastructure stack
- Monitoring & tracing

## 🆘 Quick Troubleshooting

### Template Not Working
```bash
# Check Node version
node --version  # Should be 18+

# Clean install
rm -rf node_modules package-lock.json
npm install
```

### Port Conflicts
```bash
# Find process using port
lsof -i :3000
# Kill process
kill -9 <PID>
```

### Docker Issues
```bash
# Clean Docker
docker system prune -a
docker volume prune

# Restart Docker Desktop
```

### Permission Issues (macOS/Linux)
```bash
# Make script executable
chmod +x templates/setup-service.sh
```

## 📚 Next Steps

1. **Read:** [Templates README](./README.md) for detailed documentation
2. **Practice:** Create a test service using the automated setup
3. **Customize:** Modify templates for your specific needs
4. **Share:** Contribute improvements back to the project

## 🔗 Related Resources

- [Express.js Documentation](https://expressjs.com/)
- [OpenAPI Specification](https://swagger.io/specification/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [GitHub Actions](https://docs.github.com/en/actions)

