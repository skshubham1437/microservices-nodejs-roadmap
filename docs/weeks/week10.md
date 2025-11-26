# Week 10 – CI/CD Pipelines (GitHub Actions + Kubernetes)

**🎯 Goal:** Build automated CI/CD pipelines for microservices

**⏱️ Time:** 12-18 hours (2-4 hours/day)  
**📊 Difficulty:** ⭐⭐⭐⭐ (Complex automation and deployment strategies)

---

## 📚 Overview

This week focuses on continuous integration and deployment:

- GitHub Actions workflows
- Automated testing and linting
- Docker image building and pushing
- Kubernetes deployment automation
- Deployment strategies (rolling, blue-green, canary)
- Automated rollbacks
- Notifications and monitoring

**Key Concepts:**

- CI/CD pipelines
- Infrastructure as Code
- GitOps principles
- Deployment strategies
- Automated testing

---

## 📅 Daily Breakdown

### Day 1 – Basic CI Workflow (2-3 hours)

**Learning Objectives:**

- Create GitHub Actions workflow
- Run automated tests
- Implement code quality checks
- Cache dependencies

**Activities:**

📖 **Read:** (30 min)

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [CI/CD Best Practices](https://www.atlassian.com/continuous-delivery/principles/continuous-integration-vs-delivery-vs-deployment)

🎯 **Task 1:** Create Basic CI Workflow (60 min)

```yaml
# .github/workflows/ci.yml
name: Continuous Integration

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]

env:
  NODE_VERSION: "18"

jobs:
  # Job 1: Code quality checks
  lint:
    name: Lint Code
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: ${{ env.NODE_VERSION }}
          cache: "npm"

      - name: Install dependencies
        run: npm ci

      - name: Run ESLint
        run: npm run lint

      - name: Run Prettier check
        run: npm run format:check

      - name: TypeScript type check
        run: npm run type-check

  # Job 2: Unit tests
  test-unit:
    name: Unit Tests
    runs-on: ubuntu-latest
    strategy:
      matrix:
        service: [user-service, order-service, product-service, api-gateway]
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: ${{ env.NODE_VERSION }}
          cache: "npm"
          cache-dependency-path: ${{ matrix.service }}/package-lock.json

      - name: Install dependencies
        working-directory: ${{ matrix.service }}
        run: npm ci

      - name: Run unit tests
        working-directory: ${{ matrix.service }}
        run: npm run test:unit -- --coverage

      - name: Upload coverage reports
        uses: codecov/codecov-action@v3
        with:
          files: ${{ matrix.service }}/coverage/lcov.info
          flags: ${{ matrix.service }}
          name: ${{ matrix.service }}-coverage

  # Job 3: Integration tests
  test-integration:
    name: Integration Tests
    runs-on: ubuntu-latest
    services:
      postgres:
        image: postgres:15-alpine
        env:
          POSTGRES_DB: testdb
          POSTGRES_USER: testuser
          POSTGRES_PASSWORD: testpass
        options: >-
          --health-cmd pg_isready
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5
        ports:
          - 5432:5432

      redis:
        image: redis:7-alpine
        options: >-
          --health-cmd "redis-cli ping"
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5
        ports:
          - 6379:6379

    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: ${{ env.NODE_VERSION }}
          cache: "npm"

      - name: Install dependencies
        run: npm ci

      - name: Run migrations
        env:
          DATABASE_URL: postgresql://testuser:testpass@localhost:5432/testdb
        run: npm run migrate

      - name: Run integration tests
        env:
          DATABASE_URL: postgresql://testuser:testpass@localhost:5432/testdb
          REDIS_URL: redis://localhost:6379
        run: npm run test:integration

  # Job 4: Security scanning
  security:
    name: Security Scan
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Run npm audit
        run: npm audit --audit-level=moderate

      - name: Run Trivy vulnerability scanner
        uses: aquasecurity/trivy-action@master
        with:
          scan-type: "fs"
          scan-ref: "."
          format: "sarif"
          output: "trivy-results.sarif"

      - name: Upload Trivy results to GitHub Security
        uses: github/codeql-action/upload-sarif@v2
        with:
          sarif_file: "trivy-results.sarif"

  # Job 5: Build check
  build:
    name: Build Check
    runs-on: ubuntu-latest
    needs: [lint, test-unit]
    strategy:
      matrix:
        service: [user-service, order-service, product-service, api-gateway]
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: ${{ env.NODE_VERSION }}
          cache: "npm"
          cache-dependency-path: ${{ matrix.service }}/package-lock.json

      - name: Install dependencies
        working-directory: ${{ matrix.service }}
        run: npm ci

      - name: Build TypeScript
        working-directory: ${{ matrix.service }}
        run: npm run build

      - name: Check build artifacts
        working-directory: ${{ matrix.service }}
        run: |
          if [ ! -d "dist" ]; then
            echo "Build failed - dist directory not found"
            exit 1
          fi
```

🎯 **Task 2:** Add Package Scripts (30 min)

```json
// package.json (each service)
{
  "scripts": {
    "dev": "ts-node-dev --respawn src/index.ts",
    "build": "tsc",
    "start": "node dist/index.js",
    "test": "jest",
    "test:unit": "jest --testPathPattern=.unit.test.ts",
    "test:integration": "jest --testPathPattern=.integration.test.ts",
    "test:coverage": "jest --coverage",
    "lint": "eslint 'src/**/*.{ts,tsx}'",
    "lint:fix": "eslint 'src/**/*.{ts,tsx}' --fix",
    "format": "prettier --write 'src/**/*.{ts,tsx,json,md}'",
    "format:check": "prettier --check 'src/**/*.{ts,tsx,json,md}'",
    "type-check": "tsc --noEmit",
    "migrate": "node scripts/migrate.js"
  }
}
```

🎯 **Task 3:** Configure Code Quality Tools (45 min)

```json
// .eslintrc.json
{
  "parser": "@typescript-eslint/parser",
  "extends": [
    "eslint:recommended",
    "plugin:@typescript-eslint/recommended",
    "plugin:prettier/recommended"
  ],
  "parserOptions": {
    "ecmaVersion": 2022,
    "sourceType": "module"
  },
  "rules": {
    "@typescript-eslint/no-explicit-any": "warn",
    "@typescript-eslint/no-unused-vars": [
      "error",
      { "argsIgnorePattern": "^_" }
    ],
    "no-console": ["warn", { "allow": ["warn", "error"] }]
  }
}
```

```json
// .prettierrc
{
  "semi": true,
  "trailingComma": "es5",
  "singleQuote": true,
  "printWidth": 100,
  "tabWidth": 2
}
```

```yaml
# .github/dependabot.yml
version: 2
updates:
  - package-ecosystem: "npm"
    directory: "/user-service"
    schedule:
      interval: "weekly"
    open-pull-requests-limit: 5

  - package-ecosystem: "npm"
    directory: "/order-service"
    schedule:
      interval: "weekly"
    open-pull-requests-limit: 5

  - package-ecosystem: "docker"
    directory: "/"
    schedule:
      interval: "weekly"

  - package-ecosystem: "github-actions"
    directory: "/"
    schedule:
      interval: "weekly"
```

---

### Day 2 – Docker Build & Push (3-4 hours)

**Learning Objectives:**

- Build Docker images in CI
- Push to container registry
- Implement semantic versioning
- Use BuildKit and layer caching

**Activities:**

📖 **Read:** (30 min)

- [Docker Build Push Action](https://github.com/docker/build-push-action)
- [Semantic Versioning](https://semver.org/)

🎯 **Task 1:** Docker Build Workflow (90 min)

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
  IMAGE_PREFIX: ${{ github.repository_owner }}

jobs:
  build-and-push:
    name: Build and Push Docker Images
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
        if: github.event_name != 'pull_request'
        uses: docker/login-action@v3
        with:
          registry: ${{ env.REGISTRY }}
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}

      - name: Extract metadata (tags, labels)
        id: meta
        uses: docker/metadata-action@v5
        with:
          images: ${{ env.REGISTRY }}/${{ env.IMAGE_PREFIX }}/${{ matrix.service }}
          tags: |
            type=ref,event=branch
            type=ref,event=pr
            type=semver,pattern={{version}}
            type=semver,pattern={{major}}.{{minor}}
            type=semver,pattern={{major}}
            type=sha,prefix={{branch}}-
            type=raw,value=latest,enable={{is_default_branch}}

      - name: Build and push Docker image
        uses: docker/build-push-action@v5
        with:
          context: ./${{ matrix.service }}
          file: ./${{ matrix.service }}/Dockerfile
          push: ${{ github.event_name != 'pull_request' }}
          tags: ${{ steps.meta.outputs.tags }}
          labels: ${{ steps.meta.outputs.labels }}
          cache-from: type=gha
          cache-to: type=gha,mode=max
          build-args: |
            VERSION=${{ github.sha }}
            BUILD_DATE=${{ github.event.head_commit.timestamp }}

      - name: Scan image for vulnerabilities
        if: github.event_name != 'pull_request'
        uses: aquasecurity/trivy-action@master
        with:
          image-ref: ${{ env.REGISTRY }}/${{ env.IMAGE_PREFIX }}/${{ matrix.service }}:${{ github.sha }}
          format: "sarif"
          output: "trivy-results-${{ matrix.service }}.sarif"

      - name: Upload scan results
        if: github.event_name != 'pull_request'
        uses: github/codeql-action/upload-sarif@v2
        with:
          sarif_file: "trivy-results-${{ matrix.service }}.sarif"

  # Create release on version tag
  create-release:
    name: Create GitHub Release
    runs-on: ubuntu-latest
    needs: build-and-push
    if: startsWith(github.ref, 'refs/tags/v')
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Create Release
        uses: actions/create-release@v1
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
        with:
          tag_name: ${{ github.ref_name }}
          release_name: Release ${{ github.ref_name }}
          body: |
            ## Changes in this Release
            - Docker images built and pushed
            - All services updated to ${{ github.ref_name }}
          draft: false
          prerelease: false
```

🎯 **Task 2:** Optimize Dockerfiles for CI (60 min)

```dockerfile
# user-service/Dockerfile (optimized for CI)
# syntax=docker/dockerfile:1.4

# Build stage
FROM node:18-alpine AS builder

WORKDIR /app

# Copy package files
COPY package*.json ./
COPY tsconfig.json ./

# Install dependencies with cache mount
RUN --mount=type=cache,target=/root/.npm \
    npm ci --prefer-offline

# Copy source code
COPY src ./src

# Build
RUN npm run build

# Production stage
FROM node:18-alpine AS production

# Install dumb-init
RUN apk add --no-cache dumb-init

WORKDIR /app

# Copy package files
COPY package*.json ./

# Install production dependencies with cache mount
RUN --mount=type=cache,target=/root/.npm \
    npm ci --only=production --prefer-offline && \
    npm cache clean --force

# Copy built files from builder
COPY --from=builder /app/dist ./dist

# Create non-root user
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001 && \
    chown -R nodejs:nodejs /app

USER nodejs

# Build arguments
ARG VERSION=dev
ARG BUILD_DATE=unknown

# Labels
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.created="${BUILD_DATE}"
LABEL org.opencontainers.image.source="https://github.com/yourusername/microservices"

ENV NODE_ENV=production
ENV APP_VERSION="${VERSION}"

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD node -e "require('http').get('http://localhost:3000/health', (r) => {process.exit(r.statusCode === 200 ? 0 : 1)})"

ENTRYPOINT ["dumb-init", "--"]
CMD ["node", "dist/index.js"]
```

🎯 **Task 3:** Semantic Versioning Script (45 min)

```bash
#!/bin/bash
# scripts/release.sh

set -e

# Get current version
CURRENT_VERSION=$(git describe --tags --abbrev=0 2>/dev/null || echo "v0.0.0")

echo "Current version: $CURRENT_VERSION"
echo ""
echo "Select release type:"
echo "1) Major (breaking changes)"
echo "2) Minor (new features)"
echo "3) Patch (bug fixes)"
read -p "Enter choice [1-3]: " choice

# Remove 'v' prefix
VERSION=${CURRENT_VERSION#v}

# Split version
IFS='.' read -r -a parts <<< "$VERSION"
major="${parts[0]}"
minor="${parts[1]}"
patch="${parts[2]}"

# Increment version based on choice
case $choice in
  1)
    major=$((major + 1))
    minor=0
    patch=0
    ;;
  2)
    minor=$((minor + 1))
    patch=0
    ;;
  3)
    patch=$((patch + 1))
    ;;
  *)
    echo "Invalid choice"
    exit 1
    ;;
esac

NEW_VERSION="v${major}.${minor}.${patch}"

echo ""
echo "New version will be: $NEW_VERSION"
read -p "Proceed? (y/n): " confirm

if [ "$confirm" != "y" ]; then
  echo "Aborted"
  exit 0
fi

# Create and push tag
git tag -a "$NEW_VERSION" -m "Release $NEW_VERSION"
git push origin "$NEW_VERSION"

echo ""
echo "✅ Released $NEW_VERSION"
echo "GitHub Actions will build and deploy automatically"
```

---

### Day 3 – Kubernetes Deployment (3-4 hours)

**Learning Objectives:**

- Automate Kubernetes deployments
- Implement GitOps principles
- Handle secrets securely
- Implement health checks

**Activities:**

📖 **Read:** (30 min)

- [GitOps Principles](https://www.gitops.tech/)
- [Kubernetes Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)

🎯 **Task 1:** Kubernetes Deployment Workflow (90 min)

```yaml
# .github/workflows/deploy.yml
name: Deploy to Kubernetes

on:
  workflow_run:
    workflows: ["Docker Build and Push"]
    types:
      - completed
    branches: [main]
  workflow_dispatch:
    inputs:
      environment:
        description: "Environment to deploy to"
        required: true
        default: "staging"
        type: choice
        options:
          - staging
          - production

env:
  KUBECTL_VERSION: "v1.28.0"

jobs:
  deploy:
    name: Deploy to Kubernetes
    runs-on: ubuntu-latest
    if: ${{ github.event.workflow_run.conclusion == 'success' || github.event_name == 'workflow_dispatch' }}
    environment:
      name: ${{ inputs.environment || 'staging' }}
      url: https://${{ inputs.environment || 'staging' }}.example.com

    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup kubectl
        uses: azure/setup-kubectl@v3
        with:
          version: ${{ env.KUBECTL_VERSION }}

      - name: Configure Kubernetes context
        run: |
          mkdir -p $HOME/.kube
          echo "${{ secrets.KUBE_CONFIG }}" | base64 -d > $HOME/.kube/config
          kubectl config use-context ${{ inputs.environment || 'staging' }}

      - name: Create namespace if not exists
        run: |
          kubectl create namespace microservices --dry-run=client -o yaml | kubectl apply -f -

      - name: Create image pull secret
        run: |
          kubectl create secret docker-registry ghcr-secret \
            --docker-server=ghcr.io \
            --docker-username=${{ github.actor }} \
            --docker-password=${{ secrets.GITHUB_TOKEN }} \
            --namespace=microservices \
            --dry-run=client -o yaml | kubectl apply -f -

      - name: Deploy secrets
        run: |
          kubectl create secret generic app-secrets \
            --from-literal=db-password=${{ secrets.DB_PASSWORD }} \
            --from-literal=jwt-secret=${{ secrets.JWT_SECRET }} \
            --from-literal=redis-password=${{ secrets.REDIS_PASSWORD }} \
            --namespace=microservices \
            --dry-run=client -o yaml | kubectl apply -f -

      - name: Update image tags in manifests
        run: |
          export IMAGE_TAG=${{ github.sha }}
          envsubst < k8s/user-service/deployment.yaml | kubectl apply -f -
          envsubst < k8s/order-service/deployment.yaml | kubectl apply -f -
          envsubst < k8s/product-service/deployment.yaml | kubectl apply -f -
          envsubst < k8s/api-gateway/deployment.yaml | kubectl apply -f -

      - name: Apply ConfigMaps
        run: |
          kubectl apply -f k8s/user-service/configmap.yaml
          kubectl apply -f k8s/order-service/configmap.yaml
          kubectl apply -f k8s/product-service/configmap.yaml

      - name: Apply Services
        run: |
          kubectl apply -f k8s/user-service/service.yaml
          kubectl apply -f k8s/order-service/service.yaml
          kubectl apply -f k8s/product-service/service.yaml
          kubectl apply -f k8s/api-gateway/service.yaml

      - name: Apply Ingress
        run: |
          kubectl apply -f k8s/ingress.yaml

      - name: Wait for rollout
        run: |
          kubectl rollout status deployment/user-service -n microservices --timeout=5m
          kubectl rollout status deployment/order-service -n microservices --timeout=5m
          kubectl rollout status deployment/product-service -n microservices --timeout=5m
          kubectl rollout status deployment/api-gateway -n microservices --timeout=5m

      - name: Verify deployment
        run: |
          kubectl get pods -n microservices
          kubectl get services -n microservices
          kubectl get ingress -n microservices

      - name: Run smoke tests
        run: |
          # Wait for pods to be ready
          sleep 30

          # Get ingress URL
          INGRESS_URL=$(kubectl get ingress microservices-ingress -n microservices -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

          # Test health endpoints
          curl -f http://${INGRESS_URL}/api/health || exit 1
          curl -f http://${INGRESS_URL}/api/users/health || exit 1
          curl -f http://${INGRESS_URL}/api/orders/health || exit 1
          curl -f http://${INGRESS_URL}/api/products/health || exit 1

      - name: Rollback on failure
        if: failure()
        run: |
          echo "Deployment failed, rolling back..."
          kubectl rollout undo deployment/user-service -n microservices
          kubectl rollout undo deployment/order-service -n microservices
          kubectl rollout undo deployment/product-service -n microservices
          kubectl rollout undo deployment/api-gateway -n microservices
```

🎯 **Task 2:** Parameterized Kubernetes Manifests (60 min)

```yaml
# k8s/user-service/deployment.yaml (with env substitution)
apiVersion: apps/v1
kind: Deployment
metadata:
  name: user-service
  namespace: microservices
  labels:
    app: user-service
    version: ${IMAGE_TAG:-latest}
spec:
  replicas: ${REPLICAS:-3}
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  selector:
    matchLabels:
      app: user-service
  template:
    metadata:
      labels:
        app: user-service
        version: ${IMAGE_TAG:-latest}
      annotations:
        prometheus.io/scrape: "true"
        prometheus.io/port: "3000"
        prometheus.io/path: "/metrics"
    spec:
      imagePullSecrets:
        - name: ghcr-secret
      containers:
        - name: user-service
          image: ghcr.io/${GITHUB_REPOSITORY}/user-service:${IMAGE_TAG:-latest}
          imagePullPolicy: Always
          ports:
            - containerPort: 3000
              name: http
          env:
            - name: NODE_ENV
              value: "${ENVIRONMENT:-production}"
            - name: PORT
              value: "3000"
            - name: DB_HOST
              value: postgres-user
            - name: DB_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: app-secrets
                  key: db-password
          resources:
            requests:
              memory: "256Mi"
              cpu: "200m"
            limits:
              memory: "512Mi"
              cpu: "500m"
          livenessProbe:
            httpGet:
              path: /health
              port: 3000
            initialDelaySeconds: 30
            periodSeconds: 10
            timeoutSeconds: 5
            failureThreshold: 3
          readinessProbe:
            httpGet:
              path: /ready
              port: 3000
            initialDelaySeconds: 10
            periodSeconds: 5
            timeoutSeconds: 3
            failureThreshold: 3
```

🎯 **Task 3:** GitHub Environments and Secrets (45 min)

**Setup GitHub Environments:**

1. Go to repository Settings → Environments
2. Create environments: `staging`, `production`
3. Add environment-specific secrets:

   - `KUBE_CONFIG`: Base64-encoded kubeconfig
   - `DB_PASSWORD`: Database password
   - `JWT_SECRET`: JWT signing secret
   - `REDIS_PASSWORD`: Redis password

4. Add protection rules for production:
   - Required reviewers
   - Wait timer (e.g., 5 minutes)
   - Deployment branches (only `main`)

**Generate and encode kubeconfig:**

```bash
# Get kubeconfig
kubectl config view --raw > kubeconfig.yaml

# Base64 encode
cat kubeconfig.yaml | base64 -w 0 > kubeconfig.base64

# Copy content of kubeconfig.base64 to GitHub secret
cat kubeconfig.base64

# Clean up
rm kubeconfig.yaml kubeconfig.base64
```

---

### Day 4 – Advanced Deployment Strategies (3-4 hours)

**Learning Objectives:**

- Implement blue-green deployments
- Configure canary releases
- Use Flagger (optional)
- A/B testing setup

**Activities:**

📖 **Read:** (30 min)

- [Deployment Strategies](https://docs.flagger.app/usage/deployment-strategies)
- [Blue-Green Deployments](https://martinfowler.com/bliki/BlueGreenDeployment.html)

🎯 **Task 1:** Blue-Green Deployment (90 min)

```yaml
# k8s/user-service/deployment-blue-green.yaml
# Blue deployment
apiVersion: apps/v1
kind: Deployment
metadata:
  name: user-service-blue
  namespace: microservices
  labels:
    app: user-service
    version: blue
spec:
  replicas: 3
  selector:
    matchLabels:
      app: user-service
      version: blue
  template:
    metadata:
      labels:
        app: user-service
        version: blue
    spec:
      containers:
        - name: user-service
          image: ghcr.io/username/user-service:v1.0.0
          # ... same as before

---
# Green deployment
apiVersion: apps/v1
kind: Deployment
metadata:
  name: user-service-green
  namespace: microservices
  labels:
    app: user-service
    version: green
spec:
  replicas: 3
  selector:
    matchLabels:
      app: user-service
      version: green
  template:
    metadata:
      labels:
        app: user-service
        version: green
    spec:
      containers:
        - name: user-service
          image: ghcr.io/username/user-service:v1.1.0
          # ... same as before

---
# Service (can switch between blue and green)
apiVersion: v1
kind: Service
metadata:
  name: user-service
  namespace: microservices
spec:
  selector:
    app: user-service
    version: blue # Change to 'green' to switch
  ports:
    - port: 3000
      targetPort: 3000
```

**Blue-Green deployment script:**

```bash
#!/bin/bash
# scripts/blue-green-deploy.sh

set -e

NEW_VERSION=$1
CURRENT_COLOR=$2  # blue or green
NEW_COLOR=$3      # blue or green

if [ -z "$NEW_VERSION" ] || [ -z "$CURRENT_COLOR" ] || [ -z "$NEW_COLOR" ]; then
  echo "Usage: ./blue-green-deploy.sh <version> <current-color> <new-color>"
  exit 1
fi

echo "🚀 Starting blue-green deployment"
echo "Current: $CURRENT_COLOR"
echo "New: $NEW_COLOR"
echo "Version: $NEW_VERSION"

# Deploy new version to inactive color
echo "1. Deploying $NEW_VERSION to $NEW_COLOR..."
kubectl set image deployment/user-service-$NEW_COLOR \
  user-service=ghcr.io/username/user-service:$NEW_VERSION \
  -n microservices

# Wait for rollout
echo "2. Waiting for rollout..."
kubectl rollout status deployment/user-service-$NEW_COLOR -n microservices

# Run smoke tests on new deployment
echo "3. Running smoke tests..."
POD=$(kubectl get pod -n microservices -l app=user-service,version=$NEW_COLOR -o jsonpath='{.items[0].metadata.name}')
kubectl exec -n microservices $POD -- curl -f http://localhost:3000/health || {
  echo "❌ Smoke tests failed!"
  exit 1
}

# Switch service to new color
echo "4. Switching traffic to $NEW_COLOR..."
kubectl patch service user-service -n microservices -p "{\"spec\":{\"selector\":{\"version\":\"$NEW_COLOR\"}}}"

# Wait and verify
sleep 10
echo "5. Verifying new deployment..."
curl -f http://api.example.com/api/users/health || {
  echo "❌ Verification failed! Rolling back..."
  kubectl patch service user-service -n microservices -p "{\"spec\":{\"selector\":{\"version\":\"$CURRENT_COLOR\"}}}"
  exit 1
}

echo "✅ Blue-green deployment successful!"
echo "Old $CURRENT_COLOR deployment is still running (can be scaled down manually)"
```

🎯 **Task 2:** Canary Deployment (90 min)

```yaml
# k8s/user-service/deployment-canary.yaml
# Stable deployment
apiVersion: apps/v1
kind: Deployment
metadata:
  name: user-service-stable
  namespace: microservices
spec:
  replicas: 9
  selector:
    matchLabels:
      app: user-service
      track: stable
  template:
    metadata:
      labels:
        app: user-service
        track: stable
    spec:
      containers:
        - name: user-service
          image: ghcr.io/username/user-service:v1.0.0

---
# Canary deployment
apiVersion: apps/v1
kind: Deployment
metadata:
  name: user-service-canary
  namespace: microservices
spec:
  replicas: 1 # 10% of traffic
  selector:
    matchLabels:
      app: user-service
      track: canary
  template:
    metadata:
      labels:
        app: user-service
        track: canary
    spec:
      containers:
        - name: user-service
          image: ghcr.io/username/user-service:v1.1.0

---
# Service (routes to both stable and canary)
apiVersion: v1
kind: Service
metadata:
  name: user-service
  namespace: microservices
spec:
  selector:
    app: user-service # Both stable and canary match
  ports:
    - port: 3000
      targetPort: 3000
```

**Canary deployment script:**

```bash
#!/bin/bash
# scripts/canary-deploy.sh

set -e

NEW_VERSION=$1
CANARY_PERCENTAGE=${2:-10}

echo "🚀 Starting canary deployment"
echo "Version: $NEW_VERSION"
echo "Canary percentage: $CANARY_PERCENTAGE%"

# Calculate replicas (assuming 10 total)
TOTAL_REPLICAS=10
CANARY_REPLICAS=$((TOTAL_REPLICAS * CANARY_PERCENTAGE / 100))
STABLE_REPLICAS=$((TOTAL_REPLICAS - CANARY_REPLICAS))

echo "Stable replicas: $STABLE_REPLICAS"
echo "Canary replicas: $CANARY_REPLICAS"

# Deploy canary
echo "1. Deploying canary..."
kubectl set image deployment/user-service-canary \
  user-service=ghcr.io/username/user-service:$NEW_VERSION \
  -n microservices

kubectl scale deployment/user-service-canary --replicas=$CANARY_REPLICAS -n microservices

# Wait for canary rollout
kubectl rollout status deployment/user-service-canary -n microservices

# Monitor canary metrics for 5 minutes
echo "2. Monitoring canary metrics..."
for i in {1..10}; do
  echo "Checking metrics... ($i/10)"

  # Get error rate
  ERROR_RATE=$(kubectl exec -n microservices deployment/prometheus -- \
    wget -qO- 'http://localhost:9090/api/v1/query?query=rate(http_requests_total{track="canary",status_code=~"5.."}[1m])/rate(http_requests_total{track="canary"}[1m])' \
    | jq -r '.data.result[0].value[1]' || echo "0")

  echo "Canary error rate: $ERROR_RATE"

  # If error rate > 5%, rollback
  if (( $(echo "$ERROR_RATE > 0.05" | bc -l) )); then
    echo "❌ Canary error rate too high! Rolling back..."
    kubectl scale deployment/user-service-canary --replicas=0 -n microservices
    exit 1
  fi

  sleep 30
done

# Promote canary to stable
echo "3. Promoting canary to stable..."
kubectl set image deployment/user-service-stable \
  user-service=ghcr.io/username/user-service:$NEW_VERSION \
  -n microservices

kubectl rollout status deployment/user-service-stable -n microservices

# Scale down canary
kubectl scale deployment/user-service-canary --replicas=0 -n microservices

echo "✅ Canary deployment successful!"
```

🎯 **Task 3:** Install Flagger (Optional) (60 min)

```bash
# Install Flagger
kubectl apply -k github.com/fluxcd/flagger//kustomize/linkerd

# Install load tester
kubectl apply -k github.com/fluxcd/flagger//kustomize/tester
```

```yaml
# k8s/user-service/canary-flagger.yaml
apiVersion: flagger.app/v1beta1
kind: Canary
metadata:
  name: user-service
  namespace: microservices
spec:
  targetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: user-service
  service:
    port: 3000
  analysis:
    interval: 1m
    threshold: 5
    maxWeight: 50
    stepWeight: 10
    metrics:
      - name: request-success-rate
        thresholdRange:
          min: 99
        interval: 1m
      - name: request-duration
        thresholdRange:
          max: 500
        interval: 1m
    webhooks:
      - name: load-test
        url: http://flagger-loadtester.microservices/
        timeout: 5s
        metadata:
          type: cmd
          cmd: "hey -z 1m -q 10 -c 2 http://user-service-canary:3000/health"
```

---

### Day 5 – Notifications & Rollback Automation (2-3 hours)

**Learning Objectives:**

- Setup deployment notifications
- Automate rollback conditions
- Monitor deployment health
- Create incident response workflows

**Activities:**

📖 **Read:** (30 min)

- [GitHub Actions Notifications](https://docs.github.com/en/actions/monitoring-and-troubleshooting-workflows/enabling-debug-logging)
- [Incident Response](https://response.pagerduty.com/)

🎯 **Task 1:** Slack Notifications (60 min)

```yaml
# .github/workflows/notify.yml
name: Deployment Notifications

on:
  workflow_run:
    workflows: ["Deploy to Kubernetes"]
    types:
      - completed

jobs:
  notify-slack:
    name: Notify Slack
    runs-on: ubuntu-latest
    steps:
      - name: Send success notification
        if: ${{ github.event.workflow_run.conclusion == 'success' }}
        uses: slackapi/slack-github-action@v1
        with:
          payload: |
            {
              "text": "✅ Deployment Successful",
              "blocks": [
                {
                  "type": "header",
                  "text": {
                    "type": "plain_text",
                    "text": "✅ Deployment Successful"
                  }
                },
                {
                  "type": "section",
                  "fields": [
                    {
                      "type": "mrkdwn",
                      "text": "*Repository:*\n${{ github.repository }}"
                    },
                    {
                      "type": "mrkdwn",
                      "text": "*Branch:*\n${{ github.ref_name }}"
                    },
                    {
                      "type": "mrkdwn",
                      "text": "*Commit:*\n${{ github.sha }}"
                    },
                    {
                      "type": "mrkdwn",
                      "text": "*Author:*\n${{ github.actor }}"
                    }
                  ]
                },
                {
                  "type": "actions",
                  "elements": [
                    {
                      "type": "button",
                      "text": {
                        "type": "plain_text",
                        "text": "View Deployment"
                      },
                      "url": "${{ github.event.workflow_run.html_url }}"
                    }
                  ]
                }
              ]
            }
        env:
          SLACK_WEBHOOK_URL: ${{ secrets.SLACK_WEBHOOK_URL }}

      - name: Send failure notification
        if: ${{ github.event.workflow_run.conclusion == 'failure' }}
        uses: slackapi/slack-github-action@v1
        with:
          payload: |
            {
              "text": "❌ Deployment Failed",
              "blocks": [
                {
                  "type": "header",
                  "text": {
                    "type": "plain_text",
                    "text": "❌ Deployment Failed"
                  }
                },
                {
                  "type": "section",
                  "text": {
                    "type": "mrkdwn",
                    "text": "*Immediate action required!*\nThe deployment to production has failed."
                  }
                },
                {
                  "type": "section",
                  "fields": [
                    {
                      "type": "mrkdwn",
                      "text": "*Repository:*\n${{ github.repository }}"
                    },
                    {
                      "type": "mrkdwn",
                      "text": "*Branch:*\n${{ github.ref_name }}"
                    }
                  ]
                },
                {
                  "type": "actions",
                  "elements": [
                    {
                      "type": "button",
                      "text": {
                        "type": "plain_text",
                        "text": "View Logs"
                      },
                      "url": "${{ github.event.workflow_run.html_url }}"
                    },
                    {
                      "type": "button",
                      "text": {
                        "type": "plain_text",
                        "text": "Trigger Rollback"
                      },
                      "url": "${{ github.server_url }}/${{ github.repository }}/actions/workflows/rollback.yml"
                    }
                  ]
                }
              ]
            }
        env:
          SLACK_WEBHOOK_URL: ${{ secrets.SLACK_WEBHOOK_URL }}
```

🎯 **Task 2:** Automated Rollback Workflow (60 min)

```yaml
# .github/workflows/rollback.yml
name: Rollback Deployment

on:
  workflow_dispatch:
    inputs:
      environment:
        description: "Environment to rollback"
        required: true
        type: choice
        options:
          - staging
          - production
      revision:
        description: "Revision to rollback to (leave empty for previous)"
        required: false
        type: string

jobs:
  rollback:
    name: Rollback Kubernetes Deployment
    runs-on: ubuntu-latest
    environment: ${{ inputs.environment }}
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup kubectl
        uses: azure/setup-kubectl@v3

      - name: Configure Kubernetes context
        run: |
          mkdir -p $HOME/.kube
          echo "${{ secrets.KUBE_CONFIG }}" | base64 -d > $HOME/.kube/config

      - name: Get current revision
        id: current
        run: |
          CURRENT=$(kubectl rollout history deployment/user-service -n microservices --revision=0 | tail -n 1 | awk '{print $1}')
          echo "current=$CURRENT" >> $GITHUB_OUTPUT

      - name: Rollback deployments
        run: |
          if [ -n "${{ inputs.revision }}" ]; then
            REVISION="--to-revision=${{ inputs.revision }}"
          else
            REVISION=""
          fi

          kubectl rollout undo deployment/user-service -n microservices $REVISION
          kubectl rollout undo deployment/order-service -n microservices $REVISION
          kubectl rollout undo deployment/product-service -n microservices $REVISION
          kubectl rollout undo deployment/api-gateway -n microservices $REVISION

      - name: Wait for rollback
        run: |
          kubectl rollout status deployment/user-service -n microservices
          kubectl rollout status deployment/order-service -n microservices
          kubectl rollout status deployment/product-service -n microservices
          kubectl rollout status deployment/api-gateway -n microservices

      - name: Verify rollback
        run: |
          sleep 30
          kubectl get pods -n microservices

          # Run health checks
          INGRESS_URL=$(kubectl get ingress microservices-ingress -n microservices -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
          curl -f http://${INGRESS_URL}/api/health || exit 1

      - name: Notify Slack
        if: always()
        uses: slackapi/slack-github-action@v1
        with:
          payload: |
            {
              "text": "${{ job.status == 'success' && '✅ Rollback Successful' || '❌ Rollback Failed' }}",
              "blocks": [
                {
                  "type": "header",
                  "text": {
                    "type": "plain_text",
                    "text": "${{ job.status == 'success' && '✅ Rollback Successful' || '❌ Rollback Failed' }}"
                  }
                },
                {
                  "type": "section",
                  "fields": [
                    {
                      "type": "mrkdwn",
                      "text": "*Environment:*\n${{ inputs.environment }}"
                    },
                    {
                      "type": "mrkdwn",
                      "text": "*From Revision:*\n${{ steps.current.outputs.current }}"
                    },
                    {
                      "type": "mrkdwn",
                      "text": "*To Revision:*\n${{ inputs.revision || 'Previous' }}"
                    }
                  ]
                }
              ]
            }
        env:
          SLACK_WEBHOOK_URL: ${{ secrets.SLACK_WEBHOOK_URL }}
```

🎯 **Task 3:** Health Check Monitoring (45 min)

```yaml
# .github/workflows/health-check.yml
name: Post-Deployment Health Check

on:
  workflow_run:
    workflows: ["Deploy to Kubernetes"]
    types:
      - completed
  schedule:
    - cron: "*/5 * * * *" # Every 5 minutes

jobs:
  health-check:
    name: Check Service Health
    runs-on: ubuntu-latest
    if: ${{ github.event.workflow_run.conclusion == 'success' || github.event_name == 'schedule' }}
    steps:
      - name: Check API Gateway
        run: |
          response=$(curl -s -o /dev/null -w "%{http_code}" https://api.example.com/health)
          if [ "$response" != "200" ]; then
            echo "API Gateway health check failed: $response"
            exit 1
          fi

      - name: Check User Service
        run: |
          response=$(curl -s -o /dev/null -w "%{http_code}" https://api.example.com/api/users/health)
          if [ "$response" != "200" ]; then
            echo "User Service health check failed: $response"
            exit 1
          fi

      - name: Check Order Service
        run: |
          response=$(curl -s -o /dev/null -w "%{http_code}" https://api.example.com/api/orders/health)
          if [ "$response" != "200" ]; then
            echo "Order Service health check failed: $response"
            exit 1
          fi

      - name: Check metrics endpoints
        run: |
          curl -f https://api.example.com/metrics || exit 1

      - name: Trigger rollback if health checks fail
        if: failure()
        uses: actions/github-script@v7
        with:
          script: |
            await github.rest.actions.createWorkflowDispatch({
              owner: context.repo.owner,
              repo: context.repo.repo,
              workflow_id: 'rollback.yml',
              ref: 'main',
              inputs: {
                environment: 'production'
              }
            });
```

📝 **Document deployment strategies:**

````markdown
# Deployment Strategies Guide

## Rolling Update (Default)

**Use Case:** Standard deployments, low risk changes

**Process:**

1. Update deployment with new image
2. Kubernetes gradually replaces old pods
3. MaxSurge: 1, MaxUnavailable: 0 (zero downtime)

**Command:**

```bash
kubectl set image deployment/user-service user-service=:v1.1.0
kubectl rollout status deployment/user-service
```
````

**Rollback:**

```bash
kubectl rollout undo deployment/user-service
```

## Blue-Green Deployment

**Use Case:** High-risk changes, instant rollback needed

**Process:**

1. Deploy new version to "green" environment
2. Run smoke tests on green
3. Switch traffic from blue to green
4. Keep blue running for quick rollback

**Benefits:**

- Instant rollback (just switch back)
- Full testing before traffic switch
- No mixed versions

**Drawbacks:**

- Requires 2x resources
- Database migrations tricky

## Canary Deployment

**Use Case:** Gradual rollout, monitor metrics

**Process:**

1. Deploy canary with 10% of replicas
2. Route 10% of traffic to canary
3. Monitor error rates, latency
4. Gradually increase to 25%, 50%, 100%
5. Rollback if metrics degrade

**Benefits:**

- Gradual risk exposure
- Real production testing
- Easy rollback

**Monitoring:**

- Error rate: < 0.1%
- P95 latency: < 500ms
- Success rate: > 99.9%

## A/B Testing

**Use Case:** Feature testing, user feedback

**Process:**

1. Deploy version B alongside A
2. Route 50% traffic to each
3. Compare user metrics
4. Promote better version

**Implementation:**

- Use Ingress annotations
- Route based on headers/cookies
- Track conversion rates

## When to Use Each

| Strategy   | Risk Level | Resources | Rollback Speed | Testing   |
| ---------- | ---------- | --------- | -------------- | --------- |
| Rolling    | Low        | 1x        | Medium         | Limited   |
| Blue-Green | High       | 2x        | Instant        | Full      |
| Canary     | Medium     | 1.1-1.5x  | Fast           | Gradual   |
| A/B Test   | Low        | 1.5-2x    | Fast           | Extensive |

## Rollback Triggers

Automatic rollback if:

- Health check failures > 3 consecutive
- Error rate > 5% for 5 minutes
- P95 latency > 1000ms for 5 minutes
- Memory/CPU > 90% for 10 minutes

Manual rollback via:

- GitHub Actions workflow
- kubectl command
- Slack command (with approval)

```

---

## 📝 Week 10 Checkpoint Quiz

Test your understanding:

### Questions

1. **What's the difference between CI and CD?**
   <details>
   <summary>Answer</summary>
   CI (Continuous Integration): Automatically build and test code on every commit. CD (Continuous Delivery/Deployment): Automatically deploy tested code to environments.
   </details>

2. **Why use matrix strategy in GitHub Actions?**
   <details>
   <summary>Answer</summary>
   To run jobs in parallel for multiple services, reducing total pipeline time.
   </details>

3. **What are the advantages of blue-green deployment?**
   <details>
   <summary>Answer</summary>
   Instant rollback, full testing before traffic switch, zero downtime, no mixed versions.
   </details>

4. **When would you use canary deployment?**
   <details>
   <summary>Answer</summary>
   For gradual rollouts, high-risk changes, when you want to monitor real production metrics before full deployment.
   </details>

5. **How do you secure secrets in CI/CD?**
   <details>
   <summary>Answer</summary>
   Use GitHub Secrets, environment-specific secrets, never commit secrets to code, use sealed secrets in K8s.
   </details>

6. **What triggers an automatic rollback?**
   <details>
   <summary>Answer</summary>
   Health check failures, high error rates, high latency, deployment failure, failed smoke tests.
   </details>

7. **Why use semantic versioning?**
   <details>
   <summary>Answer</summary>
   Communicates change significance (major/minor/patch), enables proper dependency management, clear release history.
   </details>

8. **What's GitOps?**
   <details>
   <summary>Answer</summary>
   Using Git as single source of truth for infrastructure and applications, declarative config, automated deployments.
   </details>

---

## ⚠️ Common Pitfalls

**❌ No Automated Tests**
- Deploying untested code
- Always run tests before deploy

**❌ Secrets in Code**
- Never commit secrets
- Use GitHub Secrets or secret managers

**❌ No Rollback Strategy**
- Must have rollback plan
- Test rollback procedure

**❌ Deploying on Friday**
- Avoid deployments before weekends
- Deploy early in week

**❌ No Smoke Tests**
- Deploy without verification
- Always verify after deployment

**❌ Ignoring Failed Deployments**
- Don't ignore CI/CD failures
- Investigate and fix immediately

**❌ Too Many Manual Steps**
- Manual deployments error-prone
- Automate everything possible

---

## 📦 Week 10 Deliverables

```

week-10-cicd/
├── .github/
│ └── workflows/
│ ├── ci.yml
│ ├── docker-build.yml
│ ├── deploy.yml
│ ├── rollback.yml
│ ├── health-check.yml
│ └── notify.yml
├── k8s/
│ ├── user-service/
│ │ ├── deployment-blue-green.yaml
│ │ └── deployment-canary.yaml
│ └── flagger/
│ └── canary.yaml
├── scripts/
│ ├── release.sh
│ ├── blue-green-deploy.sh
│ └── canary-deploy.sh
└── docs/
├── deployment-strategies.md
├── cicd-setup.md
└── rollback-procedures.md

```

### Required Deliverables:

✅ **CI Pipeline**
- Automated testing
- Code quality checks
- Security scanning
- Build verification

✅ **CD Pipeline**
- Docker build and push
- Kubernetes deployment
- Environment management
- Smoke tests

✅ **Deployment Strategies**
- Rolling update configured
- Blue-green implementation
- Canary deployment
- Documentation

✅ **Automation**
- Rollback workflows
- Health monitoring
- Slack notifications
- Version management

✅ **Documentation**
- CI/CD setup guide
- Deployment procedures
- Rollback instructions
- Troubleshooting guide

---

## 📚 Additional Resources

**CI/CD:**
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Kubernetes Deployment Strategies](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)

**Tools:**
- [Flagger](https://flagger.app/) - Progressive delivery
- [ArgoCD](https://argo-cd.readthedocs.io/) - GitOps CD
- [Flux](https://fluxcd.io/) - GitOps toolkit

**Best Practices:**
- [The Twelve-Factor App](https://12factor.net/)
- [State of DevOps Report](https://cloud.google.com/devops/state-of-devops/)

---

## ✅ Self-Assessment

Before Week 11:

- [ ] Understand CI/CD concepts
- [ ] Can create GitHub Actions workflows
- [ ] Know how to build and push Docker images
- [ ] Can deploy to Kubernetes automatically
- [ ] Understand deployment strategies
- [ ] Can implement automated rollbacks
- [ ] Have working CI/CD pipelines
- [ ] Can monitor deployment health
- [ ] Know how to respond to deployment failures
- [ ] Have documented procedures

---

## 🎯 Next Week Preview

**Week 11: Performance & Load Testing**
- Load testing with Artillery/k6
- Performance profiling
- Database query optimization
- Caching strategies
- CDN integration

**Preparation:**
- Review performance metrics
- Understand load testing concepts
- Familiarize with profiling tools

---

## 💬 Discussion Questions

1. How often should you deploy to production?
2. What's your branching strategy for CI/CD?
3. How do you handle database migrations in CD?
4. When would you NOT automate deployment?
5. How do you balance speed vs safety in deployments?

---

**🎉 Congratulations on completing Week 10!**

You have fully automated CI/CD pipelines!

👉 **[Continue to Week 11: Performance & Load Testing](./week11.md)**

**Last Updated:** November 2025
```
