# Infrastructure

Local Environments:

- Docker Compose for full stack spin-up
- Minikube/Kind for K8s scenarios

Kubernetes Layout:

- k8s/base (Deployments, Services, ConfigMaps, Secrets templates)
- k8s/overlays/dev (dev-specific patches)

Helm:

- Charts per service OR umbrella chart with subcharts
- values.yaml for environment overrides

GitOps (Optional Extension):

- ArgoCD or Flux for declarative sync
- Separate infra repo (if polyrepo chosen)

Resource Sizing Heuristics:

- Start CPU: 100–250m, Memory: 128–256Mi per lightweight service
- Adjust based on p95 latency & utilization

Image Hardening:

- Use distroless or alpine
- Drop root user

Networking:

- Ingress Controller (NGINX or Traefik)
- Service-to-service via cluster DNS

Environment Configuration:

- Central config library (shared) or env injection
- Sensitive: secrets only; non-sensitive: ConfigMap

Backup & Restore (DB):

- Daily snapshot (PostgreSQL base backup)
- Test restore quarterly

Cost Optimization:

- Right-size requests/limits
- Prune unused namespaces/resources
