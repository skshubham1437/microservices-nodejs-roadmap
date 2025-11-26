# 📦 Templates Index

Complete index of all available templates and resources.

## 🎯 Quick Access

| Template | Purpose | Difficulty | Week |
|----------|---------|------------|------|
| [Microservice](./microservice/) | Complete Node.js service | ⭐⭐ | 2+ |
| [API Spec](./api-spec-template.yaml) | OpenAPI documentation | ⭐ | 2 |
| [Kubernetes](./kubernetes-deployment.yaml) | K8s deployment | ⭐⭐⭐ | 7+ |
| [CI/CD](./github-actions-ci.yaml) | GitHub Actions | ⭐⭐⭐ | 10+ |
| [Infrastructure](./docker-compose-infrastructure.yml) | Dev environment | ⭐⭐ | 3+ |
| [Monitoring](./prometheus.yml) | Prometheus config | ⭐⭐ | 9+ |
| [Migration](./migration-template.js) | Database migration | ⭐⭐ | 4+ |
| [Week](./week-template.md) | Learning module | ⭐ | All |

## 📖 Documentation

| Document | Description |
|----------|-------------|
| [README](./README.md) | Comprehensive template guide |
| [Quick Reference](./QUICK_REFERENCE.md) | Fast lookup and commands |
| [Overview](./OVERVIEW.md) | Visual guide and architecture |

## 🚀 Getting Started

### For Learners

1. **Week 1-2:** Start with concepts, no templates yet
2. **Week 2-4:** Use [Microservice Template](./microservice/)
3. **Week 5-6:** Add [Docker Compose](./docker-compose-infrastructure.yml)
4. **Week 7-8:** Use [Kubernetes Template](./kubernetes-deployment.yaml)
5. **Week 9+:** Full stack with [CI/CD](./github-actions-ci.yaml)

### For Contributors

1. Read [CONTRIBUTING.md](../CONTRIBUTING.md)
2. Use [Week Template](./week-template.md) for new content
3. Test templates before submitting PRs
4. Update this index when adding templates

## 📁 Directory Structure

```
templates/
├── README.md                          # Main documentation
├── QUICK_REFERENCE.md                # Command reference
├── OVERVIEW.md                       # Visual guide
├── INDEX.md                          # This file
├── setup-service.sh                  # Automated setup script
├── api-spec-template.yaml           # OpenAPI specification
├── kubernetes-deployment.yaml        # K8s manifest
├── github-actions-ci.yaml           # CI/CD pipeline
├── docker-compose-infrastructure.yml # Infrastructure stack
├── prometheus.yml                    # Monitoring config
├── migration-template.js            # Database migration
├── week-template.md                 # Learning module template
└── microservice/                    # Complete service template
    ├── src/
    │   ├── index.js
    │   ├── config/
    │   │   └── database.js
    │   ├── middleware/
    │   │   ├── errorHandler.js
    │   │   ├── validator.js
    │   │   └── metrics.js
    │   ├── routes/
    │   │   └── index.js
    │   └── utils/
    │       └── logger.js
    ├── tests/
    │   └── example.test.js
    ├── .env.example
    ├── .gitignore
    ├── .eslintrc.js
    ├── Dockerfile
    ├── docker-compose.yml
    ├── healthcheck.js
    ├── jest.config.js
    ├── package.json
    └── README.md
```

## 🔍 Template Details

### Microservice Template

**Path:** `./microservice/`

**What's included:**
- ✅ Express.js server with middleware
- ✅ Health check endpoint
- ✅ Structured logging (Winston)
- ✅ Error handling & validation
- ✅ Prometheus metrics
- ✅ Testing setup (Jest + Supertest)
- ✅ Docker & Docker Compose
- ✅ ESLint configuration
- ✅ Environment configuration

**Use when:**
- Starting a new microservice (Week 2+)
- Building capstone project services (Week 12)

**Quick start:**
```bash
./setup-service.sh my-service "Service description"
```

### API Spec Template

**Path:** `./api-spec-template.yaml`

**What's included:**
- ✅ OpenAPI 3.0 specification
- ✅ CRUD endpoints
- ✅ Pagination support
- ✅ Error responses
- ✅ JWT authentication
- ✅ Reusable components

**Use when:**
- Designing APIs before coding (Week 2)
- Documenting existing services
- Contract-first development

**Quick start:**
```bash
cp api-spec-template.yaml my-service-api.yaml
# Edit in https://editor.swagger.io/
```

### Kubernetes Template

**Path:** `./kubernetes-deployment.yaml`

**What's included:**
- ✅ Deployment with replicas
- ✅ Service (ClusterIP)
- ✅ Horizontal Pod Autoscaler
- ✅ Resource limits/requests
- ✅ Health probes
- ✅ Secret management

**Use when:**
- Deploying to Kubernetes (Week 7+)
- Production deployments (Week 12)

**Quick start:**
```bash
cp kubernetes-deployment.yaml k8s/my-service.yaml
kubectl apply -f k8s/my-service.yaml
```

### CI/CD Template

**Path:** `./github-actions-ci.yaml`

**What's included:**
- ✅ Automated testing
- ✅ Docker image build/push
- ✅ Kubernetes deployment
- ✅ Code coverage reporting
- ✅ Multi-stage pipeline

**Use when:**
- Setting up automation (Week 10+)
- Production deployments

**Quick start:**
```bash
mkdir -p .github/workflows
cp github-actions-ci.yaml .github/workflows/ci.yml
```

### Infrastructure Template

**Path:** `./docker-compose-infrastructure.yml`

**What's included:**
- ✅ PostgreSQL
- ✅ MongoDB
- ✅ Redis
- ✅ RabbitMQ
- ✅ Kafka + Zookeeper
- ✅ Prometheus + Grafana
- ✅ Jaeger
- ✅ Elasticsearch + Kibana

**Use when:**
- Starting local development (Week 3+)
- Testing integrations
- Running full stack locally

**Quick start:**
```bash
docker-compose -f docker-compose-infrastructure.yml up -d
```

## 🎯 Use Case Matrix

| Scenario | Templates Needed | Command |
|----------|-----------------|---------|
| Simple REST API | Microservice | `./setup-service.sh api "API"` |
| API with docs | Microservice + API Spec | Copy both templates |
| Containerized service | Microservice (includes Docker) | Use microservice template |
| Local full stack | Infrastructure + Microservices | Start infra, create services |
| K8s deployment | Microservice + Kubernetes | Add K8s manifests |
| Production setup | All templates | Follow week 12 guide |

## 📊 Weekly Template Usage

```
Week 1: Concepts only (no templates)
Week 2: Microservice + API Spec
Week 3: + Infrastructure (PostgreSQL, Redis)
Week 4: + Migration Template
Week 5: + Infrastructure (RabbitMQ/Kafka)
Week 6: Docker (included in Microservice)
Week 7: + Kubernetes Template
Week 8: Microservice (with metrics)
Week 9: + Monitoring (Prometheus/Grafana)
Week 10: + CI/CD Template
Week 11: All templates
Week 12: All templates (Capstone)
```

## 🔧 Maintenance

### Adding New Templates

1. Create template file in `templates/`
2. Add placeholders (e.g., `{{SERVICE_NAME}}`)
3. Update `setup-service.sh` if needed
4. Add to this INDEX.md
5. Add to QUICK_REFERENCE.md
6. Update README.md

### Testing Templates

```bash
# Test automated setup
./setup-service.sh test-service "Test"
cd ../services/test-service
npm install
npm test

# Clean up
cd ../../
rm -rf services/test-service
```

### Version Control

All templates follow semantic versioning aligned with the main project.

## 🆘 Support

- **Documentation:** [README.md](./README.md)
- **Quick Help:** [QUICK_REFERENCE.md](./QUICK_REFERENCE.md)
- **Visual Guide:** [OVERVIEW.md](./OVERVIEW.md)
- **Issues:** [GitHub Issues](../../issues)
- **Discussions:** [GitHub Discussions](../../discussions)

## 🤝 Contributing

Contributions welcome! See [CONTRIBUTING.md](../CONTRIBUTING.md) for:
- Template improvement guidelines
- Testing requirements
- Documentation standards
- PR process

## 📝 License

All templates are MIT licensed. See [LICENSE](../LICENSE).

---

**Last Updated:** November 2025  
**Template Version:** 2.0  
**Maintainers:** See [CONTRIBUTING.md](../CONTRIBUTING.md)

