# Week 6 – Docker & Containerization

**🎯 Goal:** Containerize all microservices with optimized Docker images

**⏱️ Time:** 10-15 hours (2-3 hours/day)  
**📊 Difficulty:** ⭐⭐⭐ (Hands-on, practical skills)

---

## 📚 Overview

This week focuses on containerization:

- Multi-stage Docker builds for Node.js
- Image optimization techniques
- Docker Compose for local development
- Container security best practices
- Publishing to container registries
- Environment configuration management

**Key Concepts:**

- Docker fundamentals
- Layer caching optimization
- Image size reduction
- Docker Compose orchestration
- Container networking

---

## 📅 Daily Breakdown

### Day 1 – Docker Fundamentals & Basic Dockerfiles (2-3 hours)

**Learning Objectives:**

- Understand Docker architecture
- Create basic Dockerfiles
- Build and run containers
- Understand layers and caching

**Activities:**

📖 **Read:** (45 min)

- [Docker Overview](https://docs.docker.com/get-started/overview/)
- [Dockerfile Best Practices](https://docs.docker.com/develop/develop-images/dockerfile_best-practices/)
- [Node.js Docker Guide](https://nodejs.org/en/docs/guides/nodejs-docker-webapp/)

🎯 **Task 1:** Install and Verify Docker (15 min)

```bash
# Verify installation
docker --version
docker compose version

# Test Docker
docker run hello-world

# Check running containers
docker ps

# Check all containers
docker ps -a

# Check images
docker images
```

🎯 **Task 2:** Create Basic Dockerfile for User Service (60 min)

```dockerfile
# user-service/Dockerfile
FROM node:18-alpine

# Set working directory
WORKDIR /app

# Copy package files
COPY package*.json ./

# Install dependencies
RUN npm ci --only=production

# Copy application code
COPY . .

# Expose port
EXPOSE 3000

# Set user (security)
USER node

# Start application
CMD ["node", "dist/index.js"]
```

**Build and run:**

```bash
cd user-service

# Build image
docker build -t user-service:latest .

# Run container
docker run -p 3000:3000 --name user-service user-service:latest

# Check logs
docker logs user-service

# Stop container
docker stop user-service

# Remove container
docker rm user-service
```

🎯 **Task 3:** Understand Docker Layers (30 min)

```bash
# Inspect image layers
docker history user-service:latest

# See layer details
docker inspect user-service:latest
```

**Exercise: Modify Dockerfile and rebuild**

- Change only the application code
- Notice which layers are cached
- Change dependencies
- Notice full rebuild from that layer

✍️ **Document your findings:**

```markdown
# Docker Layer Caching Observations

## Test 1: Code Change Only

- Changed: src/index.ts
- Cached layers: 1-4 (FROM, WORKDIR, COPY package, RUN npm)
- Rebuilt layers: 5-7 (COPY code, EXPOSE, CMD)
- Build time: ~5 seconds

## Test 2: Dependency Change

- Changed: Added new package to package.json
- Cached layers: 1-2 (FROM, WORKDIR)
- Rebuilt layers: 3-7 (everything after COPY package)
- Build time: ~45 seconds

## Key Insight

Order matters! Copy dependencies before code to maximize cache hits.
```

💡 **Key Insight:** Docker caches each layer. Order your Dockerfile to maximize cache reuse!

---

### Day 2 – Multi-Stage Builds & Optimization (3-4 hours)

**Learning Objectives:**

- Implement multi-stage builds
- Optimize image size
- Separate build and runtime environments
- Use .dockerignore effectively

**Activities:**

📖 **Read:** (30 min)

- [Multi-Stage Builds](https://docs.docker.com/build/building/multi-stage/)
- [Image Optimization](https://docs.docker.com/build/building/best-practices/)

🎯 **Task 1:** Create Multi-Stage Dockerfile (60 min)

```dockerfile
# user-service/Dockerfile (Optimized)
# Stage 1: Build
FROM node:18-alpine AS builder

WORKDIR /app

# Copy package files
COPY package*.json ./
COPY tsconfig.json ./

# Install ALL dependencies (including dev)
RUN npm ci

# Copy source code
COPY src ./src

# Build TypeScript
RUN npm run build

# Stage 2: Production
FROM node:18-alpine AS production

WORKDIR /app

# Copy package files
COPY package*.json ./

# Install production dependencies only
RUN npm ci --only=production && \
    npm cache clean --force

# Copy built files from builder
COPY --from=builder /app/dist ./dist

# Create non-root user
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001

# Change ownership
RUN chown -R nodejs:nodejs /app

# Switch to non-root user
USER nodejs

# Expose port
EXPOSE 3000

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD node -e "require('http').get('http://localhost:3000/health', (r) => {process.exit(r.statusCode === 200 ? 0 : 1)})"

# Start application
CMD ["node", "dist/index.js"]
```

🎯 **Task 2:** Create .dockerignore (30 min)

```
# user-service/.dockerignore
node_modules
npm-debug.log
dist
.git
.gitignore
README.md
.env
.env.*
!.env.example
*.md
.vscode
.idea
coverage
.nyc_output
.DS_Store
Dockerfile
docker-compose*.yml
.dockerignore
```

🎯 **Task 3:** Compare Image Sizes (45 min)

**Build both versions:**

```bash
# Basic Dockerfile
docker build -f Dockerfile.basic -t user-service:basic .

# Multi-stage Dockerfile
docker build -f Dockerfile -t user-service:optimized .

# Compare sizes
docker images | grep user-service
```

**Create comparison document:**

```markdown
# Docker Image Size Comparison

## Results

| Version              | Size   | Layers | Notes                        |
| -------------------- | ------ | ------ | ---------------------------- |
| Basic                | 350 MB | 12     | Includes dev dependencies    |
| Multi-stage          | 180 MB | 8      | Production dependencies only |
| Alpine + Multi-stage | 120 MB | 7      | Alpine base image            |

## Optimizations Applied

1. **Multi-stage build**: Separate build and runtime
2. **Alpine base**: Smaller base image (5 MB vs 100+ MB)
3. **Production deps only**: No dev dependencies
4. **Layer optimization**: Combined RUN commands
5. **Cache cleaning**: Removed npm cache

## Build Time

- Initial build: ~2 minutes
- Cached build (code change only): ~10 seconds
- Dependency change: ~1 minute
```

🎯 **Task 4:** Additional Optimizations (45 min)

```dockerfile
# Advanced optimizations
FROM node:18-alpine AS builder

WORKDIR /app

# Copy only package files first (better caching)
COPY package*.json ./
COPY tsconfig.json ./

# Install dependencies
RUN npm ci

# Copy source
COPY src ./src

# Build
RUN npm run build && \
    npm prune --production

# Production stage
FROM node:18-alpine

WORKDIR /app

# Copy built app and production deps from builder
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/package*.json ./

# Security: non-root user
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001 && \
    chown -R nodejs:nodejs /app

USER nodejs

EXPOSE 3000

# Use dumb-init to handle signals properly
RUN apk add --no-cache dumb-init

ENTRYPOINT ["dumb-init", "--"]
CMD ["node", "dist/index.js"]
```

**Optimization techniques:**

- ✅ Multi-stage builds
- ✅ Alpine base images
- ✅ Layer caching optimization
- ✅ Production dependencies only
- ✅ Non-root user
- ✅ .dockerignore
- ✅ Combined RUN commands
- ✅ Health checks
- ✅ Signal handling (dumb-init)

---

### Day 3 – Docker Compose for Local Development (2-3 hours)

**Learning Objectives:**

- Create comprehensive Docker Compose configuration
- Manage multi-container applications
- Configure networking and volumes
- Use environment variables

**Activities:**

📖 **Read:** (30 min)

- [Docker Compose Overview](https://docs.docker.com/compose/)
- [Compose File Reference](https://docs.docker.com/compose/compose-file/)

🎯 **Task 1:** Create Complete Docker Compose (90 min)

```yaml
# docker-compose.yml
version: "3.8"

services:
  # API Gateway
  api-gateway:
    build:
      context: ./api-gateway
      dockerfile: Dockerfile
    container_name: api-gateway
    ports:
      - "8000:8000"
    environment:
      - NODE_ENV=development
      - PORT=8000
      - USER_SERVICE_URL=http://user-service:3000
      - ORDER_SERVICE_URL=http://order-service:3001
      - PRODUCT_SERVICE_URL=http://product-service:3002
      - KEYCLOAK_URL=http://keycloak:8080
    depends_on:
      - user-service
      - order-service
      - product-service
      - keycloak
    networks:
      - microservices-network
    restart: unless-stopped

  # User Service
  user-service:
    build:
      context: ./user-service
      dockerfile: Dockerfile
    container_name: user-service
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=development
      - PORT=3000
      - DB_HOST=postgres-user
      - DB_PORT=5432
      - DB_NAME=userdb
      - DB_USER=userservice
      - DB_PASSWORD=password123
    env_file:
      - ./user-service/.env
    depends_on:
      postgres-user:
        condition: service_healthy
    networks:
      - microservices-network
    volumes:
      - ./user-service/src:/app/src
    restart: unless-stopped
    healthcheck:
      test:
        [
          "CMD",
          "wget",
          "--quiet",
          "--tries=1",
          "--spider",
          "http://localhost:3000/health",
        ]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 40s

  # Order Service
  order-service:
    build:
      context: ./order-service
      dockerfile: Dockerfile
    container_name: order-service
    ports:
      - "3001:3001"
    environment:
      - NODE_ENV=development
      - PORT=3001
      - DB_HOST=postgres-order
      - DB_PORT=5432
      - DB_NAME=orderdb
      - DB_USER=orderservice
      - DB_PASSWORD=password123
      - KAFKA_BROKERS=kafka:9093
    depends_on:
      - postgres-order
      - kafka
    networks:
      - microservices-network
    restart: unless-stopped

  # Product Service
  product-service:
    build:
      context: ./product-service
      dockerfile: Dockerfile
    container_name: product-service
    ports:
      - "3002:3002"
    environment:
      - NODE_ENV=development
      - PORT=3002
      - MONGODB_URI=mongodb://admin:password123@mongodb:27017/productdb?authSource=admin
    depends_on:
      - mongodb
    networks:
      - microservices-network
    restart: unless-stopped

  # PostgreSQL - User Service
  postgres-user:
    image: postgres:15-alpine
    container_name: postgres-user
    environment:
      POSTGRES_DB: userdb
      POSTGRES_USER: userservice
      POSTGRES_PASSWORD: password123
    ports:
      - "5432:5432"
    volumes:
      - postgres-user-data:/var/lib/postgresql/data
      - ./user-service/db/init.sql:/docker-entrypoint-initdb.d/init.sql
    networks:
      - microservices-network
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U userservice -d userdb"]
      interval: 10s
      timeout: 5s
      retries: 5

  # PostgreSQL - Order Service
  postgres-order:
    image: postgres:15-alpine
    container_name: postgres-order
    environment:
      POSTGRES_DB: orderdb
      POSTGRES_USER: orderservice
      POSTGRES_PASSWORD: password123
    ports:
      - "5433:5432"
    volumes:
      - postgres-order-data:/var/lib/postgresql/data
    networks:
      - microservices-network

  # MongoDB - Product Service
  mongodb:
    image: mongo:7-jammy
    container_name: mongodb
    environment:
      MONGO_INITDB_ROOT_USERNAME: admin
      MONGO_INITDB_ROOT_PASSWORD: password123
      MONGO_INITDB_DATABASE: productdb
    ports:
      - "27017:27017"
    volumes:
      - mongodb-data:/data/db
      - ./product-service/db/mongo-init.js:/docker-entrypoint-initdb.d/mongo-init.js
    networks:
      - microservices-network

  # Redis
  redis:
    image: redis:7-alpine
    container_name: redis
    ports:
      - "6379:6379"
    volumes:
      - redis-data:/data
    networks:
      - microservices-network
    command: redis-server --appendonly yes

  # Kafka & Zookeeper
  zookeeper:
    image: confluentinc/cp-zookeeper:latest
    container_name: zookeeper
    environment:
      ZOOKEEPER_CLIENT_PORT: 2181
      ZOOKEEPER_TICK_TIME: 2000
    networks:
      - microservices-network

  kafka:
    image: confluentinc/cp-kafka:latest
    container_name: kafka
    depends_on:
      - zookeeper
    ports:
      - "9092:9092"
    environment:
      KAFKA_BROKER_ID: 1
      KAFKA_ZOOKEEPER_CONNECT: zookeeper:2181
      KAFKA_ADVERTISED_LISTENERS: PLAINTEXT://kafka:9093,PLAINTEXT_HOST://localhost:9092
      KAFKA_LISTENER_SECURITY_PROTOCOL_MAP: PLAINTEXT:PLAINTEXT,PLAINTEXT_HOST:PLAINTEXT
      KAFKA_INTER_BROKER_LISTENER_NAME: PLAINTEXT
      KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR: 1
    networks:
      - microservices-network

  # Keycloak
  keycloak:
    image: quay.io/keycloak/keycloak:23.0
    container_name: keycloak
    environment:
      KEYCLOAK_ADMIN: admin
      KEYCLOAK_ADMIN_PASSWORD: admin123
      KC_DB: postgres
      KC_DB_URL: jdbc:postgresql://postgres-keycloak:5432/keycloak
      KC_DB_USERNAME: keycloak
      KC_DB_PASSWORD: password123
      KC_HOSTNAME: localhost
      KC_HTTP_ENABLED: "true"
    ports:
      - "8080:8080"
    command: start-dev
    depends_on:
      - postgres-keycloak
    networks:
      - microservices-network

  postgres-keycloak:
    image: postgres:15-alpine
    container_name: postgres-keycloak
    environment:
      POSTGRES_DB: keycloak
      POSTGRES_USER: keycloak
      POSTGRES_PASSWORD: password123
    volumes:
      - postgres-keycloak-data:/var/lib/postgresql/data
    networks:
      - microservices-network

volumes:
  postgres-user-data:
  postgres-order-data:
  postgres-keycloak-data:
  mongodb-data:
  redis-data:

networks:
  microservices-network:
    driver: bridge
```

🎯 **Task 2:** Create Environment Files (30 min)

```bash
# .env (root level)
COMPOSE_PROJECT_NAME=microservices

# Development/Staging/Production flags
NODE_ENV=development

# Database passwords (override in production)
POSTGRES_PASSWORD=password123
MONGO_PASSWORD=password123
REDIS_PASSWORD=

# Keycloak
KEYCLOAK_ADMIN_PASSWORD=admin123
```

```bash
# user-service/.env
PORT=3000
DB_HOST=postgres-user
DB_PORT=5432
DB_NAME=userdb
DB_USER=userservice
DB_PASSWORD=password123

# Keycloak
KEYCLOAK_URL=http://keycloak:8080
KEYCLOAK_REALM=microservices
CLIENT_ID=user-service
CLIENT_SECRET=your-client-secret-here
```

🎯 **Task 3:** Create Override Files (30 min)

```yaml
# docker-compose.override.yml (for local development)
version: "3.8"

services:
  user-service:
    build:
      target: development
    volumes:
      - ./user-service/src:/app/src
      - ./user-service/package.json:/app/package.json
    command: npm run dev
    environment:
      - DEBUG=*

  order-service:
    volumes:
      - ./order-service/src:/app/src
    command: npm run dev

  product-service:
    volumes:
      - ./product-service/src:/app/src
    command: npm run dev
```

```yaml
# docker-compose.prod.yml (for production)
version: "3.8"

services:
  user-service:
    restart: always
    deploy:
      replicas: 3
      resources:
        limits:
          cpus: "0.5"
          memory: 512M
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  # Repeat for other services...
```

**Usage:**

```bash
# Development (uses docker-compose.override.yml automatically)
docker compose up

# Production
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d

# Specific services only
docker compose up user-service postgres-user
```

---

### Day 4 – Container Security & Best Practices (2-3 hours)

**Learning Objectives:**

- Implement container security
- Scan images for vulnerabilities
- Use secrets securely
- Follow security best practices

**Activities:**

📖 **Read:** (30 min)

- [Docker Security](https://docs.docker.com/engine/security/)
- [Container Security Best Practices](https://snyk.io/blog/10-docker-image-security-best-practices/)

🎯 **Task 1:** Security Hardening (60 min)

```dockerfile
# Secure Dockerfile
FROM node:18-alpine AS builder

# Run as non-root during build
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001

WORKDIR /app

# Copy package files
COPY --chown=nodejs:nodejs package*.json ./

USER nodejs

# Install dependencies
RUN npm ci

# Copy source
COPY --chown=nodejs:nodejs . .

# Build
RUN npm run build

# Production stage
FROM node:18-alpine

# Install dumb-init for proper signal handling
RUN apk add --no-cache dumb-init

# Create user
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001

WORKDIR /app

# Copy files with correct ownership
COPY --from=builder --chown=nodejs:nodejs /app/dist ./dist
COPY --from=builder --chown=nodejs:nodejs /app/node_modules ./node_modules
COPY --chown=nodejs:nodejs package*.json ./

# Remove unnecessary packages
RUN apk del apk-tools

# Use non-root user
USER nodejs

# Read-only filesystem (add writable volume if needed)
# VOLUME ["/tmp"]

EXPOSE 3000

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD node -e "require('http').get('http://localhost:3000/health', (r) => {process.exit(r.statusCode === 200 ? 0 : 1)})"

# Use dumb-init
ENTRYPOINT ["dumb-init", "--"]
CMD ["node", "dist/index.js"]
```

🎯 **Task 2:** Scan Images for Vulnerabilities (45 min)

```bash
# Install Trivy
brew install trivy  # macOS
# or
wget -qO - https://aquasecurity.github.io/trivy-repo/deb/public.key | sudo apt-key add -
echo "deb https://aquasecurity.github.io/trivy-repo/deb $(lsb_release -sc) main" | sudo tee -a /etc/apt/sources.list.d/trivy.list
sudo apt-get update
sudo apt-get install trivy

# Scan image
trivy image user-service:latest

# Scan with severity filter
trivy image --severity HIGH,CRITICAL user-service:latest

# Generate report
trivy image --format json --output report.json user-service:latest
```

**Create scanning script:**

```bash
#!/bin/bash
# scripts/scan-images.sh

IMAGES=(
  "user-service:latest"
  "order-service:latest"
  "product-service:latest"
  "api-gateway:latest"
)

echo "Scanning Docker images for vulnerabilities..."

for image in "${IMAGES[@]}"; do
  echo "Scanning $image..."
  trivy image --severity HIGH,CRITICAL "$image"

  if [ $? -ne 0 ]; then
    echo "❌ Critical vulnerabilities found in $image"
    exit 1
  fi
done

echo "✅ All images passed security scan"
```

🎯 **Task 3:** Implement Docker Secrets (45 min)

```yaml
# docker-compose.yml (with secrets)
version: "3.8"

services:
  user-service:
    image: user-service:latest
    secrets:
      - db_password
      - jwt_secret
    environment:
      - DB_PASSWORD_FILE=/run/secrets/db_password
      - JWT_SECRET_FILE=/run/secrets/jwt_secret

secrets:
  db_password:
    file: ./secrets/db_password.txt
  jwt_secret:
    file: ./secrets/jwt_secret.txt
```

**Read secrets in application:**

```typescript
// src/config/secrets.ts
import fs from "fs";

export function getSecret(secretName: string): string {
  const secretFile = process.env[`${secretName.toUpperCase()}_FILE`];

  if (secretFile && fs.existsSync(secretFile)) {
    return fs.readFileSync(secretFile, "utf8").trim();
  }

  // Fallback to environment variable (dev only)
  return process.env[secretName.toUpperCase()] || "";
}

// Usage
const dbPassword = getSecret("db_password");
const jwtSecret = getSecret("jwt_secret");
```

**Security checklist:**

- ✅ Non-root user
- ✅ Minimal base image (Alpine)
- ✅ No secrets in Dockerfile
- ✅ Security scanning
- ✅ Health checks
- ✅ Read-only filesystem (when possible)
- ✅ Resource limits
- ✅ Proper signal handling
- ✅ Vulnerability patching

---

### Day 5 – Container Registry & CI Integration (2-3 hours)

**Learning Objectives:**

- Push images to container registry
- Tag images properly
- Automate builds with CI
- Implement versioning strategy

**Activities:**

📖 **Read:** (30 min)

- [Docker Registry](https://docs.docker.com/registry/)
- [Docker Hub](https://docs.docker.com/docker-hub/)

🎯 **Task 1:** Setup Container Registry (45 min)

**Option A: Docker Hub**

```bash
# Login
docker login

# Tag image
docker tag user-service:latest yourusername/user-service:latest
docker tag user-service:latest yourusername/user-service:v1.0.0

# Push
docker push yourusername/user-service:latest
docker push yourusername/user-service:v1.0.0
```

**Option B: GitHub Container Registry**

```bash
# Login
echo $GITHUB_TOKEN | docker login ghcr.io -u USERNAME --password-stdin

# Tag
docker tag user-service:latest ghcr.io/username/user-service:latest
docker tag user-service:latest ghcr.io/username/user-service:v1.0.0

# Push
docker push ghcr.io/username/user-service:latest
docker push ghcr.io/username/user-service:v1.0.0
```

**Option C: Private Registry (Self-hosted)**

```yaml
# docker-compose.registry.yml
version: "3.8"

services:
  registry:
    image: registry:2
    ports:
      - "5000:5000"
    environment:
      REGISTRY_STORAGE_FILESYSTEM_ROOTDIRECTORY: /data
    volumes:
      - registry-data:/data

volumes:
  registry-data:
```

🎯 **Task 2:** Create Tagging Strategy (30 min)

```bash
#!/bin/bash
# scripts/tag-and-push.sh

SERVICE=$1
VERSION=$2
REGISTRY="ghcr.io/yourusername"

if [ -z "$SERVICE" ] || [ -z "$VERSION" ]; then
  echo "Usage: ./tag-and-push.sh <service> <version>"
  exit 1
fi

# Build
docker build -t $SERVICE:$VERSION ./$SERVICE

# Tag
docker tag $SERVICE:$VERSION $REGISTRY/$SERVICE:$VERSION
docker tag $SERVICE:$VERSION $REGISTRY/$SERVICE:latest

# Push
docker push $REGISTRY/$SERVICE:$VERSION
docker push $REGISTRY/$SERVICE:latest

echo "✅ Pushed $SERVICE:$VERSION to registry"
```

**Tagging conventions:**

- `latest`: Current production version
- `v1.0.0`: Semantic version
- `v1.0.0-beta.1`: Pre-release
- `dev`: Development branch
- `pr-123`: Pull request builds
- `sha-abc123`: Git commit SHA

🎯 **Task 3:** GitHub Actions for Docker Build (60 min)

```yaml
# .github/workflows/docker-build.yml
name: Docker Build and Push

on:
  push:
    branches: [main, develop]
    tags:
      - "v*"
  pull_request:
    branches: [main]

env:
  REGISTRY: ghcr.io
  IMAGE_NAME: ${{ github.repository }}

jobs:
  build-and-push:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      packages: write

    strategy:
      matrix:
        service:
          - user-service
          - order-service
          - product-service
          - api-gateway

    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Set up Docker Buildx
        uses: docker/setup-buildx-action@v3

      - name: Log in to Container Registry
        uses: docker/login-action@v3
        with:
          registry: ${{ env.REGISTRY }}
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}

      - name: Extract metadata
        id: meta
        uses: docker/metadata-action@v5
        with:
          images: ${{ env.REGISTRY }}/${{ env.IMAGE_NAME }}/${{ matrix.service }}
          tags: |
            type=ref,event=branch
            type=ref,event=pr
            type=semver,pattern={{version}}
            type=semver,pattern={{major}}.{{minor}}
            type=sha,prefix={{branch}}-

      - name: Build and push
        uses: docker/build-push-action@v5
        with:
          context: ./${{ matrix.service }}
          push: ${{ github.event_name != 'pull_request' }}
          tags: ${{ steps.meta.outputs.tags }}
          labels: ${{ steps.meta.outputs.labels }}
          cache-from: type=gha
          cache-to: type=gha,mode=max

      - name: Scan image
        uses: aquasecurity/trivy-action@master
        with:
          image-ref: ${{ env.REGISTRY }}/${{ env.IMAGE_NAME }}/${{ matrix.service }}:${{ github.sha }}
          format: "sarif"
          output: "trivy-results.sarif"

      - name: Upload scan results
        uses: github/codeql-action/upload-sarif@v2
        with:
          sarif_file: "trivy-results.sarif"
```

📝 **Document your registry setup:**

````markdown
# Container Registry Setup

## Registry Information

- **Provider**: GitHub Container Registry
- **URL**: ghcr.io/yourusername
- **Visibility**: Private

## Authentication

```bash
echo $GITHUB_TOKEN | docker login ghcr.io -u USERNAME --password-stdin
```
````

## Image Naming Convention

```
ghcr.io/yourusername/<service>:<tag>
```

## Available Images

- `user-service:latest`, `user-service:v1.0.0`
- `order-service:latest`, `order-service:v1.0.0`
- `product-service:latest`, `product-service:v1.0.0`
- `api-gateway:latest`, `api-gateway:v1.0.0`

## Pulling Images

```bash
docker pull ghcr.io/yourusername/user-service:latest
```

## CI/CD Integration

- Automatic builds on push to main
- Version tags on Git tags
- Security scanning with Trivy

```

---

## 📝 Week 6 Checkpoint Quiz

Test your understanding:

### Questions

1. **What is the benefit of multi-stage Docker builds?**
   <details>
   <summary>Answer</summary>
   Smaller final images by separating build-time dependencies from runtime, only copying necessary artifacts.
   </details>

2. **Why should containers run as non-root users?**
   <details>
   <summary>Answer</summary>
   Security: limits damage if container is compromised, follows principle of least privilege.
   </details>

3. **What is the purpose of .dockerignore?**
   <details>
   <summary>Answer</summary>
   Exclude files from build context, reducing build time and preventing sensitive files from being copied into images.
   </details>

4. **How does Docker layer caching work?**
   <details>
   <summary>Answer</summary>
   Each instruction creates a layer. If instruction and files haven't changed, cached layer is reused. Cache breaks at first change.
   </details>

5. **What's the difference between CMD and ENTRYPOINT?**
   <details>
   <summary>Answer</summary>
   ENTRYPOINT: Command that always runs. CMD: Default arguments that can be overridden. Often used together.
   </details>

6. **Why use health checks in containers?**
   <details>
   <summary>Answer</summary>
   Allow orchestrators to detect unhealthy containers and restart them automatically.
   </details>

7. **What is dumb-init and why use it?**
   <details>
   <summary>Answer</summary>
   Lightweight init system that properly handles signals and reaps zombie processes in containers.
   </details>

8. **How do you manage secrets in Docker?**
   <details>
   <summary>Answer</summary>
   Use Docker secrets (Swarm), Kubernetes secrets, environment variables from secure sources, or secret management tools (Vault).
   </details>

---

## ⚠️ Common Pitfalls

**❌ Running as Root**
- Always create and use non-root user
- Potential security vulnerability

**❌ Large Image Sizes**
- Use multi-stage builds
- Choose minimal base images (Alpine)
- Clean up in same layer

**❌ Secrets in Images**
- Never COPY secrets into images
- Use environment variables or secret management

**❌ No Health Checks**
- Container may appear running but be unhealthy
- Orchestrators can't auto-recover

**❌ Poor Layer Ordering**
- Copy package.json before source code
- Maximize cache hits

**❌ Not Using .dockerignore**
- Larger build context
- Slower builds
- Potential security issues

**❌ Installing Unnecessary Packages**
- Larger images
- More attack surface
- Use --no-install-recommends

---

## 📦 Week 6 Deliverables

```

week-06-docker/
├── user-service/
│ ├── Dockerfile
│ ├── .dockerignore
│ └── docker-compose.service.yml
├── order-service/
│ ├── Dockerfile
│ └── .dockerignore
├── product-service/
│ ├── Dockerfile
│ └── .dockerignore
├── api-gateway/
│ ├── Dockerfile
│ └── .dockerignore
├── docker-compose.yml
├── docker-compose.override.yml
├── docker-compose.prod.yml
├── scripts/
│ ├── build-all.sh
│ ├── tag-and-push.sh
│ └── scan-images.sh
├── .github/
│ └── workflows/
│ └── docker-build.yml
└── docs/
├── docker-setup.md
├── image-size-report.md
└── registry-setup.md

```

### Required Deliverables:

✅ **Dockerfiles for All Services**
- Multi-stage builds
- Optimized for size
- Security hardened
- Health checks included

✅ **Docker Compose Configuration**
- Complete stack definition
- Environment variables
- Override files for different environments
- Volume and network configuration

✅ **Security Implementation**
- Non-root users
- Vulnerability scanning
- Secrets management
- Security documentation

✅ **Registry Setup**
- Images pushed to registry
- Proper tagging strategy
- CI/CD integration
- Pull documentation

✅ **Documentation**
- Build instructions
- Image size comparison
- Security scan results
- Deployment guide

---

## 📚 Additional Resources

**Docker:**
- [Official Docker Docs](https://docs.docker.com/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [Dockerfile Reference](https://docs.docker.com/engine/reference/builder/)

**Security:**
- [Docker Security Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Docker_Security_Cheat_Sheet.html)
- [Snyk Container Security](https://snyk.io/learn/container-security/)

**Optimization:**
- [Dive - Image Layer Explorer](https://github.com/wagoodman/dive)
- [Docker Slim](https://dockersl.im/)

**Tools:**
- [Trivy](https://github.com/aquasecurity/trivy) - Vulnerability scanner
- [Hadolint](https://github.com/hadolint/hadolint) - Dockerfile linter

---

## ✅ Self-Assessment

Before Week 7:

- [ ] Can write optimized multi-stage Dockerfiles
- [ ] Understand Docker layer caching
- [ ] Know how to minimize image size
- [ ] Can create comprehensive Docker Compose files
- [ ] Understand container security best practices
- [ ] Can scan images for vulnerabilities
- [ ] Know how to manage secrets securely
- [ ] Can push images to container registry
- [ ] Understand image tagging strategies
- [ ] Have working containerized microservices

---

## 🎯 Next Week Preview

**Week 7: Kubernetes Basics**
- Kubernetes architecture
- Deployments and Services
- ConfigMaps and Secrets
- Ingress controllers
- Horizontal Pod Autoscaling

**Preparation:**
- Install kubectl
- Setup Minikube or Kind
- Review Kubernetes concepts
- Understand YAML syntax

---

## 💬 Discussion Questions

1. When would you choose Docker Swarm vs Kubernetes?
2. How do you handle database migrations in containers?
3. What's your strategy for managing environment-specific configurations?
4. How do you debug applications running in containers?
5. What are the trade-offs between Alpine and Debian-based images?

---

**🎉 Congratulations on completing Week 6!**

You've containerized your entire microservices stack!

👉 **[Continue to Week 7: Kubernetes Basics](./week07.md)**

**Last Updated:** November 2025
```
