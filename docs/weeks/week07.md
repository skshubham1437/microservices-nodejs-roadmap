# Week 7 – Kubernetes Basics

**🎯 Goal:** Deploy microservices to Kubernetes cluster

**⏱️ Time:** 12-18 hours (2-4 hours/day)  
**📊 Difficulty:** ⭐⭐⭐⭐ (Complex orchestration concepts)

---

## 📚 Overview

This week introduces Kubernetes (K8s):

- Kubernetes architecture and concepts
- Pods, Deployments, and Services
- ConfigMaps and Secrets
- Ingress controllers for routing
- Horizontal Pod Autoscaling (HPA)
- Health checks and readiness probes
- Persistent volumes and storage

**Key Concepts:**

- Container orchestration
- Declarative configuration
- Service discovery
- Load balancing
- Auto-scaling

---

## 📅 Daily Breakdown

### Day 1 – Kubernetes Setup & Architecture (2-3 hours)

**Learning Objectives:**

- Understand Kubernetes architecture
- Set up local Kubernetes cluster
- Learn kubectl basics
- Understand core resources

**Activities:**

📖 **Read:** (45 min)

- [Kubernetes Overview](https://kubernetes.io/docs/concepts/overview/)
- [Kubernetes Components](https://kubernetes.io/docs/concepts/overview/components/)
- [Kubernetes Objects](https://kubernetes.io/docs/concepts/overview/working-with-objects/)

🎯 **Task 1:** Install Kubernetes Tools (30 min)

```bash
# Install kubectl
# macOS
brew install kubectl

# Linux
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

# Windows (PowerShell)
choco install kubernetes-cli

# Verify
kubectl version --client

# Install Minikube (local cluster)
# macOS
brew install minikube

# Linux
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube

# Verify
minikube version
```

🎯 **Task 2:** Start Kubernetes Cluster (30 min)

```bash
# Start Minikube
minikube start --cpus=4 --memory=8192 --driver=docker

# Check cluster status
minikube status

# View cluster info
kubectl cluster-info

# View nodes
kubectl get nodes

# Enable useful addons
minikube addons enable metrics-server
minikube addons enable ingress
minikube addons enable dashboard

# Access dashboard
minikube dashboard
```

**Alternative: Kind (Kubernetes in Docker)**

```bash
# Install Kind
brew install kind  # macOS
# or
curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.20.0/kind-linux-amd64
chmod +x ./kind
sudo mv ./kind /usr/local/bin/kind

# Create cluster
kind create cluster --name microservices

# Configure kubectl
kubectl cluster-info --context kind-microservices
```

🎯 **Task 3:** Learn kubectl Basics (45 min)

```bash
# Get resources
kubectl get pods
kubectl get deployments
kubectl get services
kubectl get all

# Describe resources
kubectl describe pod <pod-name>
kubectl describe node <node-name>

# View logs
kubectl logs <pod-name>
kubectl logs -f <pod-name>  # Follow logs
kubectl logs <pod-name> -c <container-name>  # Specific container

# Execute commands in pod
kubectl exec -it <pod-name> -- /bin/sh
kubectl exec <pod-name> -- env

# Port forwarding
kubectl port-forward <pod-name> 8080:3000

# Create resources
kubectl apply -f deployment.yaml
kubectl create deployment nginx --image=nginx

# Delete resources
kubectl delete pod <pod-name>
kubectl delete -f deployment.yaml

# Get YAML/JSON
kubectl get deployment nginx -o yaml
kubectl get pod <pod-name> -o json

# Namespaces
kubectl get namespaces
kubectl create namespace microservices
kubectl config set-context --current --namespace=microservices
```

✍️ **Exercise:** (30 min)
Create and deploy a simple nginx pod:

```bash
# Create pod
kubectl run nginx --image=nginx --port=80

# Expose pod
kubectl expose pod nginx --type=NodePort --port=80

# Get service URL
minikube service nginx --url

# Visit in browser
curl $(minikube service nginx --url)

# Clean up
kubectl delete pod nginx
kubectl delete service nginx
```

💡 **Key Insight:** Kubernetes uses declarative configuration. You describe the desired state, and K8s makes it happen!

---

### Day 2 – Deployments, Pods & Services (3-4 hours)

**Learning Objectives:**

- Create Kubernetes Deployments
- Understand Pod lifecycle
- Expose services with different types
- Implement service discovery

**Activities:**

📖 **Read:** (30 min)

- [Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)
- [Pods](https://kubernetes.io/docs/concepts/workloads/pods/)
- [Services](https://kubernetes.io/docs/concepts/services-networking/service/)

🎯 **Task 1:** Create Deployment for User Service (60 min)

```yaml
# k8s/user-service/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: user-service
  namespace: microservices
  labels:
    app: user-service
    version: v1
spec:
  replicas: 3
  selector:
    matchLabels:
      app: user-service
  template:
    metadata:
      labels:
        app: user-service
        version: v1
    spec:
      containers:
        - name: user-service
          image: ghcr.io/yourusername/user-service:latest
          imagePullPolicy: Always
          ports:
            - containerPort: 3000
              name: http
              protocol: TCP
          env:
            - name: NODE_ENV
              value: "production"
            - name: PORT
              value: "3000"
            - name: DB_HOST
              value: postgres-user
            - name: DB_PORT
              value: "5432"
            - name: DB_NAME
              valueFrom:
                secretKeyRef:
                  name: user-service-secrets
                  key: db-name
            - name: DB_USER
              valueFrom:
                secretKeyRef:
                  name: user-service-secrets
                  key: db-user
            - name: DB_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: user-service-secrets
                  key: db-password
          resources:
            requests:
              memory: "128Mi"
              cpu: "100m"
            limits:
              memory: "256Mi"
              cpu: "200m"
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
---
apiVersion: v1
kind: Service
metadata:
  name: user-service
  namespace: microservices
  labels:
    app: user-service
spec:
  type: ClusterIP
  selector:
    app: user-service
  ports:
    - port: 3000
      targetPort: 3000
      protocol: TCP
      name: http
  sessionAffinity: None
```

**Apply the configuration:**

```bash
# Create namespace
kubectl create namespace microservices

# Apply deployment
kubectl apply -f k8s/user-service/deployment.yaml

# Watch deployment rollout
kubectl rollout status deployment/user-service -n microservices

# Check pods
kubectl get pods -n microservices -l app=user-service

# Check service
kubectl get svc -n microservices user-service

# Describe deployment
kubectl describe deployment user-service -n microservices
```

🎯 **Task 2:** Understand Service Types (45 min)

```yaml
# ClusterIP (internal only) - default
apiVersion: v1
kind: Service
metadata:
  name: user-service-internal
spec:
  type: ClusterIP
  selector:
    app: user-service
  ports:
    - port: 3000
      targetPort: 3000

---
# NodePort (expose on each node)
apiVersion: v1
kind: Service
metadata:
  name: user-service-nodeport
spec:
  type: NodePort
  selector:
    app: user-service
  ports:
    - port: 3000
      targetPort: 3000
      nodePort: 30080 # Optional: 30000-32767

---
# LoadBalancer (cloud provider LB)
apiVersion: v1
kind: Service
metadata:
  name: user-service-lb
spec:
  type: LoadBalancer
  selector:
    app: user-service
  ports:
    - port: 80
      targetPort: 3000

---
# Headless Service (for StatefulSets)
apiVersion: v1
kind: Service
metadata:
  name: user-service-headless
spec:
  clusterIP: None
  selector:
    app: user-service
  ports:
    - port: 3000
      targetPort: 3000
```

**Test service types:**

```bash
# ClusterIP (access from within cluster)
kubectl run debug --image=curlimages/curl --rm -it -- curl user-service:3000/health

# NodePort (access from host)
minikube service user-service-nodeport --url

# LoadBalancer (Minikube)
minikube tunnel  # Run in separate terminal
kubectl get svc user-service-lb  # Get EXTERNAL-IP
```

🎯 **Task 3:** Deploy All Services (90 min)

Create deployments for all services:

```bash
k8s/
├── namespace.yaml
├── user-service/
│   ├── deployment.yaml
│   ├── service.yaml
│   └── secrets.yaml
├── order-service/
│   ├── deployment.yaml
│   └── service.yaml
├── product-service/
│   ├── deployment.yaml
│   └── service.yaml
├── api-gateway/
│   ├── deployment.yaml
│   └── service.yaml
└── databases/
    ├── postgres-user.yaml
    └── mongodb.yaml
```

**Deploy all:**

```bash
# Create namespace
kubectl apply -f k8s/namespace.yaml

# Deploy databases
kubectl apply -f k8s/databases/

# Deploy services
kubectl apply -f k8s/user-service/
kubectl apply -f k8s/order-service/
kubectl apply -f k8s/product-service/
kubectl apply -f k8s/api-gateway/

# Check all resources
kubectl get all -n microservices

# Check pod logs
kubectl logs -f deployment/user-service -n microservices
```

📝 **Document service mesh:**

```markdown
# Service Communication in Kubernetes

## Internal Communication (ClusterIP)

Services communicate using DNS names:

- `user-service:3000`
- `order-service:3001`
- `product-service:3002`

## Service Discovery

Kubernetes DNS automatically resolves:

- `<service-name>.<namespace>.svc.cluster.local`
- Example: `user-service.microservices.svc.cluster.local`

## Environment Variables

Kubernetes injects service info:

- `USER_SERVICE_SERVICE_HOST`
- `USER_SERVICE_SERVICE_PORT`
```

---

### Day 3 – ConfigMaps, Secrets & Volumes (2-3 hours)

**Learning Objectives:**

- Manage configuration with ConfigMaps
- Store sensitive data in Secrets
- Use persistent volumes
- Mount configurations

**Activities:**

📖 **Read:** (30 min)

- [ConfigMaps](https://kubernetes.io/docs/concepts/configuration/configmap/)
- [Secrets](https://kubernetes.io/docs/concepts/configuration/secret/)
- [Volumes](https://kubernetes.io/docs/concepts/storage/volumes/)

🎯 **Task 1:** Create ConfigMaps (45 min)

```yaml
# k8s/user-service/configmap.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: user-service-config
  namespace: microservices
data:
  # Key-value pairs
  NODE_ENV: "production"
  PORT: "3000"
  LOG_LEVEL: "info"

  # File content
  app-config.json: |
    {
      "features": {
        "registration": true,
        "socialLogin": false,
        "twoFactor": true
      },
      "limits": {
        "maxLoginAttempts": 5,
        "sessionTimeout": 3600
      }
    }

  # Environment file
  .env: |
    NODE_ENV=production
    PORT=3000
    LOG_LEVEL=info
    MAX_CONNECTIONS=100
```

**Use ConfigMap in Deployment:**

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: user-service
spec:
  template:
    spec:
      containers:
        - name: user-service
          image: user-service:latest

          # Environment variables from ConfigMap
          envFrom:
            - configMapRef:
                name: user-service-config

          # Or specific keys
          env:
            - name: PORT
              valueFrom:
                configMapKeyRef:
                  name: user-service-config
                  key: PORT

          # Mount as files
          volumeMounts:
            - name: config-volume
              mountPath: /app/config
              readOnly: true

      volumes:
        - name: config-volume
          configMap:
            name: user-service-config
            items:
              - key: app-config.json
                path: config.json
```

**Create and apply:**

```bash
# Create from file
kubectl create configmap user-service-config \
  --from-file=config.json \
  --from-literal=NODE_ENV=production \
  -n microservices

# Create from YAML
kubectl apply -f k8s/user-service/configmap.yaml

# View ConfigMap
kubectl get configmap user-service-config -n microservices -o yaml

# Edit ConfigMap
kubectl edit configmap user-service-config -n microservices
```

🎯 **Task 2:** Create and Use Secrets (60 min)

```yaml
# k8s/user-service/secrets.yaml
apiVersion: v1
kind: Secret
metadata:
  name: user-service-secrets
  namespace: microservices
type: Opaque
data:
  # Base64 encoded values
  db-name: dXNlcmRi # userdb
  db-user: dXNlcnNlcnZpY2U= # userservice
  db-password: cGFzc3dvcmQxMjM= # password123
  jwt-secret: c3VwZXItc2VjcmV0LWp3dC1rZXk=
---
# Alternative: String data (automatically encoded)
apiVersion: v1
kind: Secret
metadata:
  name: user-service-secrets-v2
  namespace: microservices
type: Opaque
stringData:
  db-name: userdb
  db-user: userservice
  db-password: password123
  jwt-secret: super-secret-jwt-key
```

**Use Secrets in Deployment:**

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: user-service
spec:
  template:
    spec:
      containers:
        - name: user-service
          image: user-service:latest

          # Environment variables from Secret
          env:
            - name: DB_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: user-service-secrets
                  key: db-password
            - name: JWT_SECRET
              valueFrom:
                secretKeyRef:
                  name: user-service-secrets
                  key: jwt-secret

          # Mount secrets as files
          volumeMounts:
            - name: secret-volume
              mountPath: /app/secrets
              readOnly: true

      volumes:
        - name: secret-volume
          secret:
            secretName: user-service-secrets
            items:
              - key: db-password
                path: db-password.txt
```

**Create secrets securely:**

```bash
# Create from literal
kubectl create secret generic user-service-secrets \
  --from-literal=db-password=password123 \
  --from-literal=jwt-secret=super-secret \
  -n microservices

# Create from file
echo -n 'password123' > db-password.txt
kubectl create secret generic user-service-secrets \
  --from-file=db-password=db-password.txt \
  -n microservices
rm db-password.txt

# View secret (values hidden)
kubectl get secret user-service-secrets -n microservices

# Decode secret
kubectl get secret user-service-secrets -n microservices -o jsonpath='{.data.db-password}' | base64 -d
```

🎯 **Task 3:** Persistent Volumes for Databases (45 min)

```yaml
# k8s/databases/postgres-pv.yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: postgres-pv
spec:
  capacity:
    storage: 10Gi
  accessModes:
    - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  storageClassName: standard
  hostPath:
    path: /data/postgres
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: postgres-pvc
  namespace: microservices
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 10Gi
  storageClassName: standard
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: postgres
  namespace: microservices
spec:
  serviceName: postgres
  replicas: 1
  selector:
    matchLabels:
      app: postgres
  template:
    metadata:
      labels:
        app: postgres
    spec:
      containers:
        - name: postgres
          image: postgres:15-alpine
          ports:
            - containerPort: 5432
          env:
            - name: POSTGRES_DB
              value: userdb
            - name: POSTGRES_USER
              value: userservice
            - name: POSTGRES_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: postgres-secrets
                  key: password
          volumeMounts:
            - name: postgres-storage
              mountPath: /var/lib/postgresql/data
  volumeClaimTemplates:
    - metadata:
        name: postgres-storage
      spec:
        accessModes: ["ReadWriteOnce"]
        storageClassName: standard
        resources:
          requests:
            storage: 10Gi
```

**Apply and verify:**

```bash
# Apply PV and PVC
kubectl apply -f k8s/databases/postgres-pv.yaml

# Check PV and PVC
kubectl get pv
kubectl get pvc -n microservices

# Check StatefulSet
kubectl get statefulset -n microservices
kubectl get pods -n microservices -l app=postgres
```

---

### Day 4 – Ingress & External Access (2-3 hours)

**Learning Objectives:**

- Configure Ingress controller
- Set up routing rules
- Enable TLS/SSL
- Implement path-based routing

**Activities:**

📖 **Read:** (30 min)

- [Ingress](https://kubernetes.io/docs/concepts/services-networking/ingress/)
- [Ingress Controllers](https://kubernetes.io/docs/concepts/services-networking/ingress-controllers/)

🎯 **Task 1:** Install Ingress Controller (30 min)

```bash
# Enable Ingress addon (Minikube)
minikube addons enable ingress

# Verify
kubectl get pods -n ingress-nginx

# Alternative: Install NGINX Ingress Controller
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.1/deploy/static/provider/cloud/deploy.yaml

# Check ingress controller
kubectl get pods -n ingress-nginx
kubectl get svc -n ingress-nginx
```

🎯 **Task 2:** Create Ingress Rules (60 min)

```yaml
# k8s/ingress.yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: microservices-ingress
  namespace: microservices
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
    nginx.ingress.kubernetes.io/ssl-redirect: "false"
    nginx.ingress.kubernetes.io/rate-limit: "100"
spec:
  ingressClassName: nginx
  rules:
    - host: api.microservices.local
      http:
        paths:
          # API Gateway
          - path: /
            pathType: Prefix
            backend:
              service:
                name: api-gateway
                port:
                  number: 8000

          # Direct service access (for testing)
          - path: /users
            pathType: Prefix
            backend:
              service:
                name: user-service
                port:
                  number: 3000

          - path: /orders
            pathType: Prefix
            backend:
              service:
                name: order-service
                port:
                  number: 3001

          - path: /products
            pathType: Prefix
            backend:
              service:
                name: product-service
                port:
                  number: 3002
```

**Apply and test:**

```bash
# Apply Ingress
kubectl apply -f k8s/ingress.yaml

# Get Ingress details
kubectl get ingress -n microservices
kubectl describe ingress microservices-ingress -n microservices

# Add to /etc/hosts (Minikube)
echo "$(minikube ip) api.microservices.local" | sudo tee -a /etc/hosts

# Test
curl http://api.microservices.local/health
curl http://api.microservices.local/users
```

🎯 **Task 3:** Enable TLS/HTTPS (60 min)

```bash
# Create self-signed certificate
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout tls.key -out tls.crt \
  -subj "/CN=api.microservices.local/O=microservices"

# Create TLS secret
kubectl create secret tls microservices-tls \
  --cert=tls.crt \
  --key=tls.key \
  -n microservices

# Clean up local files
rm tls.key tls.crt
```

```yaml
# k8s/ingress-tls.yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: microservices-ingress-tls
  namespace: microservices
  annotations:
    nginx.ingress.kubernetes.io/ssl-redirect: "true"
    cert-manager.io/cluster-issuer: "letsencrypt-prod" # If using cert-manager
spec:
  ingressClassName: nginx
  tls:
    - hosts:
        - api.microservices.local
      secretName: microservices-tls
  rules:
    - host: api.microservices.local
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: api-gateway
                port:
                  number: 8000
```

**Test HTTPS:**

```bash
# Apply TLS Ingress
kubectl apply -f k8s/ingress-tls.yaml

# Test HTTPS (ignore self-signed cert warning)
curl -k https://api.microservices.local/health
```

---

### Day 5 – Horizontal Pod Autoscaling (2-3 hours)

**Learning Objectives:**

- Configure HPA based on CPU/memory
- Perform load testing
- Monitor autoscaling behavior
- Set resource requests/limits

**Activities:**

📖 **Read:** (30 min)

- [Horizontal Pod Autoscaler](https://kubernetes.io/docs/tasks/run-application/horizontal-pod-autoscale/)
- [Resource Management](https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/)

🎯 **Task 1:** Configure Resource Requests and Limits (45 min)

```yaml
# k8s/user-service/deployment-hpa.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: user-service
  namespace: microservices
spec:
  replicas: 2 # Initial replicas
  selector:
    matchLabels:
      app: user-service
  template:
    metadata:
      labels:
        app: user-service
    spec:
      containers:
        - name: user-service
          image: user-service:latest
          ports:
            - containerPort: 3000
          resources:
            requests:
              memory: "128Mi"
              cpu: "100m" # 0.1 CPU
            limits:
              memory: "256Mi"
              cpu: "200m" # 0.2 CPU
          env:
            - name: NODE_ENV
              value: "production"
```

**Apply:**

```bash
kubectl apply -f k8s/user-service/deployment-hpa.yaml

# Check resource usage
kubectl top nodes
kubectl top pods -n microservices
```

🎯 **Task 2:** Create Horizontal Pod Autoscaler (45 min)

```yaml
# k8s/user-service/hpa.yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: user-service-hpa
  namespace: microservices
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: user-service
  minReplicas: 2
  maxReplicas: 10
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70 # Scale when CPU > 70%
    - type: Resource
      resource:
        name: memory
        target:
          type: Utilization
          averageUtilization: 80 # Scale when memory > 80%
  behavior:
    scaleDown:
      stabilizationWindowSeconds: 300 # Wait 5 min before scaling down
      policies:
        - type: Percent
          value: 50
          periodSeconds: 60
    scaleUp:
      stabilizationWindowSeconds: 0
      policies:
        - type: Percent
          value: 100
          periodSeconds: 30
        - type: Pods
          value: 2
          periodSeconds: 30
      selectPolicy: Max
```

**Apply and monitor:**

```bash
# Apply HPA
kubectl apply -f k8s/user-service/hpa.yaml

# Check HPA status
kubectl get hpa -n microservices
kubectl describe hpa user-service-hpa -n microservices

# Watch HPA (updates every 15s)
kubectl get hpa user-service-hpa -n microservices --watch
```

🎯 **Task 3:** Load Testing & Autoscaling (60 min)

**Install load testing tool:**

```bash
# Install hey (HTTP load generator)
# macOS
brew install hey

# Linux
wget https://hey-release.s3.us-east-2.amazonaws.com/hey_linux_amd64
chmod +x hey_linux_amd64
sudo mv hey_linux_amd64 /usr/local/bin/hey
```

**Run load test:**

```bash
# Get service URL
URL=$(minikube service user-service --url -n microservices)

# Generate load (200 concurrent requests, 30 seconds)
hey -z 30s -c 200 -q 10 $URL/health

# Watch pods scaling
kubectl get pods -n microservices -w -l app=user-service

# Watch HPA
watch kubectl get hpa -n microservices
```

**Create load test script:**

```bash
#!/bin/bash
# scripts/load-test.sh

SERVICE=$1
DURATION=${2:-60}
CONCURRENCY=${3:-200}

if [ -z "$SERVICE" ]; then
  echo "Usage: ./load-test.sh <service> [duration] [concurrency]"
  exit 1
fi

URL=$(minikube service $SERVICE --url -n microservices)

echo "Starting load test on $SERVICE"
echo "URL: $URL"
echo "Duration: ${DURATION}s"
echo "Concurrency: $CONCURRENCY"

# Run load test
hey -z ${DURATION}s -c $CONCURRENCY -q 10 $URL/health

# Show final HPA status
echo "\nHPA Status:"
kubectl get hpa -n microservices
```

📝 **Document autoscaling behavior:**

```markdown
# Autoscaling Test Results

## Configuration

- Min Replicas: 2
- Max Replicas: 10
- Target CPU: 70%
- Target Memory: 80%

## Load Test

- Duration: 60 seconds
- Concurrent requests: 200
- Requests per second: ~1000

## Results

| Time | CPU % | Memory % | Pods | Notes                  |
| ---- | ----- | -------- | ---- | ---------------------- |
| 0s   | 10%   | 20%      | 2    | Initial state          |
| 15s  | 75%   | 45%      | 2    | Load started           |
| 30s  | 80%   | 50%      | 4    | First scale-up         |
| 45s  | 85%   | 55%      | 6    | Second scale-up        |
| 60s  | 90%   | 60%      | 8    | Third scale-up         |
| 90s  | 30%   | 35%      | 8    | Load stopped           |
| 300s | 15%   | 25%      | 4    | Scale-down after 5 min |
| 600s | 10%   | 20%      | 2    | Back to min replicas   |

## Observations

- Scale-up was aggressive (30s intervals)
- Scale-down was conservative (5 min stabilization)
- CPU threshold more sensitive than memory
- Max replicas not reached during test
```

---

## 📝 Week 7 Checkpoint Quiz

Test your understanding:

### Questions

1. **What is a Pod in Kubernetes?**
   <details>
   <summary>Answer</summary>
   Smallest deployable unit, can contain one or more containers that share network and storage.
   </details>

2. **What's the difference between Deployment and StatefulSet?**
   <details>
   <summary>Answer</summary>
   Deployment: For stateless apps, any pod is interchangeable. StatefulSet: For stateful apps, pods have stable identity and persistent storage.
   </details>

3. **What are the different Service types?**
   <details>
   <summary>Answer</summary>
   ClusterIP (internal only), NodePort (expose on nodes), LoadBalancer (cloud LB), Headless (no load balancing).
   </details>

4. **How do ConfigMaps differ from Secrets?**
   <details>
   <summary>Answer</summary>
   ConfigMaps: Non-sensitive configuration. Secrets: Sensitive data, base64 encoded, more access controls.
   </details>

5. **What is an Ingress controller?**
   <details>
   <summary>Answer</summary>
   Manages external access to services, provides load balancing, SSL termination, and name-based virtual hosting.
   </details>

6. **What metrics can HPA use for autoscaling?**
   <details>
   <summary>Answer</summary>
   CPU utilization, memory utilization, custom metrics (from Prometheus), external metrics.
   </details>

7. **What's the purpose of liveness and readiness probes?**
   <details>
   <summary>Answer</summary>
   Liveness: Restart unhealthy containers. Readiness: Don't send traffic to containers that aren't ready.
   </details>

8. **How does service discovery work in Kubernetes?**
   <details>
   <summary>Answer</summary>
   DNS: Services get DNS names like `<service>.<namespace>.svc.cluster.local`. Environment variables also injected.
   </details>

---

## ⚠️ Common Pitfalls

**❌ No Resource Requests/Limits**

- Can't schedule pods efficiently
- HPA doesn't work without requests

**❌ Missing Health Checks**

- Can't detect unhealthy pods
- Traffic sent to failed containers

**❌ Using Latest Tag**

- Hard to rollback
- Unpredictable deployments
- Use specific versions

**❌ Not Using Namespaces**

- Resource collisions
- Harder to manage
- No isolation

**❌ Secrets in ConfigMaps**

- ConfigMaps are not encrypted
- Use Secrets for sensitive data

**❌ Tight Coupling**

- Hardcoded service names
- Use environment variables
- Use service discovery

**❌ No PersistentVolumes**

- Data lost on pod restart
- Use PVCs for stateful apps

---

## 📦 Week 7 Deliverables

```
week-07-kubernetes/
├── k8s/
│   ├── namespace.yaml
│   ├── user-service/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   ├── configmap.yaml
│   │   ├── secrets.yaml
│   │   └── hpa.yaml
│   ├── order-service/
│   │   ├── deployment.yaml
│   │   └── service.yaml
│   ├── product-service/
│   │   ├── deployment.yaml
│   │   └── service.yaml
│   ├── api-gateway/
│   │   ├── deployment.yaml
│   │   └── service.yaml
│   ├── databases/
│   │   ├── postgres-pv.yaml
│   │   ├── postgres-statefulset.yaml
│   │   └── mongodb-statefulset.yaml
│   └── ingress.yaml
├── scripts/
│   ├── deploy-all.sh
│   ├── load-test.sh
│   └── cleanup.sh
└── docs/
    ├── kubernetes-setup.md
    ├── autoscaling-results.md
    └── troubleshooting.md
```

### Required Deliverables:

✅ **Kubernetes Cluster**

- Minikube or Kind running
- Metrics server enabled
- Ingress controller installed

✅ **Service Deployments**

- All services deployed
- Proper resource limits
- Health checks configured
- Multiple replicas

✅ **Configuration Management**

- ConfigMaps for configuration
- Secrets for sensitive data
- Environment-specific configs

✅ **Networking**

- Services exposing pods
- Ingress rules configured
- TLS/SSL enabled
- Service discovery working

✅ **Autoscaling**

- HPA configured
- Load testing performed
- Scaling behavior documented

✅ **Documentation**

- Deployment instructions
- Architecture diagram
- Troubleshooting guide

---

## 📚 Additional Resources

**Kubernetes:**

- [Official Kubernetes Docs](https://kubernetes.io/docs/home/)
- [Kubernetes Patterns](https://k8spatterns.io/)
- [kubectl Cheat Sheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)

**Tools:**

- [K9s](https://k9scli.io/) - Terminal UI for Kubernetes
- [Lens](https://k8slens.dev/) - Kubernetes IDE
- [Helm](https://helm.sh/) - Package manager

**Learning:**

- [Kubernetes by Example](https://kubernetesbyexample.com/)
- [Play with Kubernetes](https://labs.play-with-k8s.com/)

---

## ✅ Self-Assessment

Before Week 8:

- [ ] Understand Kubernetes architecture
- [ ] Can create Deployments and Services
- [ ] Know how to use ConfigMaps and Secrets
- [ ] Can configure Ingress for external access
- [ ] Understand HPA and autoscaling
- [ ] Can set resource requests and limits
- [ ] Know how to troubleshoot pods
- [ ] Can perform rolling updates
- [ ] Have all services running in K8s
- [ ] Can monitor cluster with kubectl top

---

## 🎯 Next Week Preview

**Week 8: Resilience Patterns**

- Retry with exponential backoff
- Circuit breaker pattern
- Timeout strategies
- Bulkhead isolation
- Chaos engineering basics

**Preparation:**

- Review error handling patterns
- Understand fault tolerance
- Read about Netflix OSS tools

---

## 💬 Discussion Questions

1. When would you use StatefulSet vs Deployment?
2. How do you handle database migrations in K8s?
3. What's your strategy for zero-downtime deployments?
4. How do you secure inter-service communication in K8s?
5. What metrics would you use for HPA besides CPU/memory?

---

**🎉 Congratulations on completing Week 7!**

You've deployed your microservices to Kubernetes!

👉 **[Continue to Week 8: Resilience Patterns](./week08.md)**

**Last Updated:** November 2025
