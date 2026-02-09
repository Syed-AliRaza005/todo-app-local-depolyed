# Kubernetes Deployment Guide for Fullstack Todo Application

This directory contains Kubernetes manifests for deploying the fullstack todo application.

## Prerequisites

- Kubernetes cluster (local or cloud)
- kubectl configured to access your cluster
- Docker images built and available:
  - `fullstack-todo-backend:latest`
  - `fullstack-todo-frontend:latest`

## Architecture

The deployment consists of:
- **Frontend**: Next.js application (2 replicas)
- **Backend**: FastAPI application (2 replicas)
- **Database**: PostgreSQL StatefulSet with persistent storage

## Quick Start

### 1. Update Secrets

**IMPORTANT**: Before deploying, update the secrets in `secret.yaml`:

```bash
# Edit the secret file and replace placeholder values
# - POSTGRES_PASSWORD
# - DATABASE_URL
```

### 2. Deploy to Kubernetes

Deploy all resources in order:

```bash
# Create namespace
kubectl apply -f namespace.yaml

# Create ConfigMap and Secrets
kubectl apply -f configmap.yaml
kubectl apply -f secret.yaml

# Deploy PostgreSQL
kubectl apply -f postgres-pvc.yaml
kubectl apply -f postgres-statefulset.yaml
kubectl apply -f postgres-service.yaml

# Wait for PostgreSQL to be ready
kubectl wait --for=condition=ready pod -l app=postgres -n fullstack-todo --timeout=120s

# Deploy Backend
kubectl apply -f backend-deployment.yaml
kubectl apply -f backend-service.yaml

# Wait for Backend to be ready
kubectl wait --for=condition=ready pod -l component=backend -n fullstack-todo --timeout=120s

# Deploy Frontend
kubectl apply -f frontend-deployment.yaml
kubectl apply -f frontend-service.yaml

# Optional: Deploy Ingress (configure first)
# kubectl apply -f ingress.yaml
```

### 3. Verify Deployment

```bash
# Check all resources
kubectl get all -n fullstack-todo

# Check pod status
kubectl get pods -n fullstack-todo

# Check services
kubectl get svc -n fullstack-todo

# View logs
kubectl logs -f deployment/fullstack-todo-backend -n fullstack-todo
kubectl logs -f deployment/fullstack-todo-frontend -n fullstack-todo
```

### 4. Access the Application

#### Using LoadBalancer (Cloud environments)

```bash
# Get the external IP
kubectl get svc frontend-service -n fullstack-todo

# Access the application at the EXTERNAL-IP
```

#### Using Port Forwarding (Local development)

```bash
# Forward frontend port
kubectl port-forward svc/frontend-service 3000:80 -n fullstack-todo

# Access at http://localhost:3000
```

## Configuration

### Environment Variables

#### Backend
- `DATABASE_URL`: PostgreSQL connection string (from Secret)
- `ENVIRONMENT`: Deployment environment (from ConfigMap)
- `FRONTEND_URL`: Frontend service URL
- `PORT`: Backend port (default: 8000)

#### Frontend
- `NEXT_PUBLIC_API_URL`: Backend API URL
- `PORT`: Frontend port (default: 3000)

### Resource Limits

Current resource allocations per pod:

**Backend & Frontend:**
- Requests: 256Mi memory, 250m CPU
- Limits: 512Mi memory, 500m CPU

**PostgreSQL:**
- Requests: 256Mi memory, 250m CPU
- Limits: 512Mi memory, 500m CPU
- Storage: 10Gi

Adjust these values in the deployment files based on your needs.

## Scaling

### Manual Scaling

```bash
# Scale backend
kubectl scale deployment fullstack-todo-backend --replicas=3 -n fullstack-todo

# Scale frontend
kubectl scale deployment fullstack-todo-frontend --replicas=3 -n fullstack-todo
```

### Horizontal Pod Autoscaler (HPA)

```bash
# Create HPA for backend (requires metrics-server)
kubectl autoscale deployment fullstack-todo-backend \
  --cpu-percent=70 \
  --min=2 \
  --max=10 \
  -n fullstack-todo

# Create HPA for frontend
kubectl autoscale deployment fullstack-todo-frontend \
  --cpu-percent=70 \
  --min=2 \
  --max=10 \
  -n fullstack-todo
```

## Health Checks

Both frontend and backend include:
- **Liveness Probe**: Restarts container if unhealthy
- **Readiness Probe**: Removes from service if not ready

Backend health endpoint: `http://backend-service:8000/health`

## Ingress Configuration

The `ingress.yaml` file provides routing for:
- `/api/*` → Backend service
- `/*` → Frontend service

**Before using Ingress:**
1. Install an Ingress Controller (e.g., nginx-ingress)
2. Update the `host` field with your domain
3. Configure TLS/SSL certificates if needed
4. Uncomment and configure annotations

## Database Management

### Backup PostgreSQL

```bash
# Create a backup
kubectl exec -n fullstack-todo postgres-0 -- pg_dump -U todouser tododb > backup.sql

# Restore from backup
kubectl exec -i -n fullstack-todo postgres-0 -- psql -U todouser tododb < backup.sql
```

### Access PostgreSQL

```bash
# Port forward to access locally
kubectl port-forward -n fullstack-todo postgres-0 5432:5432

# Connect using psql
psql -h localhost -U todouser -d tododb
```

## Troubleshooting

### Check Pod Logs

```bash
# Backend logs
kubectl logs -f deployment/fullstack-todo-backend -n fullstack-todo

# Frontend logs
kubectl logs -f deployment/fullstack-todo-frontend -n fullstack-todo

# PostgreSQL logs
kubectl logs -f statefulset/postgres -n fullstack-todo
```

### Check Pod Events

```bash
kubectl describe pod <pod-name> -n fullstack-todo
```

### Common Issues

1. **ImagePullBackOff**: Images not available in cluster
   - Solution: Load images into cluster or push to registry

2. **CrashLoopBackOff**: Application failing to start
   - Check logs: `kubectl logs <pod-name> -n fullstack-todo`
   - Verify environment variables and secrets

3. **Database Connection Failed**
   - Verify PostgreSQL is running: `kubectl get pods -n fullstack-todo`
   - Check DATABASE_URL in secrets
   - Ensure backend can reach postgres-service

## Local Kubernetes Setup

### Using kind (Kubernetes in Docker)

```bash
# Create cluster
kind create cluster --name fullstack-todo

# Load images into kind
kind load docker-image fullstack-todo-backend:latest --name fullstack-todo
kind load docker-image fullstack-todo-frontend:latest --name fullstack-todo

# Deploy
kubectl apply -f k8s/
```

### Using minikube

```bash
# Start minikube
minikube start

# Use minikube's Docker daemon
eval $(minikube docker-env)

# Build images (they'll be available in minikube)
docker build -t fullstack-todo-backend:latest ./Back-End
docker build -t fullstack-todo-frontend:latest ./front

# Deploy
kubectl apply -f k8s/

# Access via minikube service
minikube service frontend-service -n fullstack-todo
```

## Cleanup

```bash
# Delete all resources
kubectl delete namespace fullstack-todo

# Or delete individually
kubectl delete -f k8s/
```

## Production Considerations

1. **Secrets Management**: Use external secret managers (e.g., HashiCorp Vault, AWS Secrets Manager)
2. **Image Registry**: Push images to a container registry (Docker Hub, ECR, GCR)
3. **Persistent Storage**: Configure appropriate StorageClass for your cloud provider
4. **Monitoring**: Set up Prometheus and Grafana for monitoring
5. **Logging**: Configure centralized logging (ELK stack, Loki)
6. **TLS/SSL**: Configure certificates for HTTPS
7. **Network Policies**: Implement network policies for security
8. **Resource Quotas**: Set namespace resource quotas
9. **Backup Strategy**: Implement automated database backups
10. **CI/CD**: Integrate with CI/CD pipeline for automated deployments

## Security Best Practices

- ✅ Non-root containers
- ✅ Read-only root filesystem (where applicable)
- ✅ Dropped capabilities
- ✅ Resource limits defined
- ✅ Health checks configured
- ✅ Secrets stored separately
- ⚠️ Update default passwords before production
- ⚠️ Configure network policies
- ⚠️ Enable Pod Security Standards

## Support

For issues or questions:
1. Check pod logs and events
2. Verify configuration in ConfigMap and Secrets
3. Ensure all prerequisites are met
4. Review the troubleshooting section
