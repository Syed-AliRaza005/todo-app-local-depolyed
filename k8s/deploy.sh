#!/bin/bash

# Deployment script for Fullstack Todo Application
# This script deploys all Kubernetes resources in the correct order

set -e  # Exit on error

NAMESPACE="fullstack-todo"

echo "=========================================="
echo "Deploying Fullstack Todo Application"
echo "=========================================="
echo ""

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo "Error: kubectl is not installed or not in PATH"
    exit 1
fi

# Function to wait for pods to be ready
wait_for_pods() {
    local label=$1
    local timeout=${2:-120}
    echo "Waiting for pods with label $label to be ready..."
    kubectl wait --for=condition=ready pod -l "$label" -n "$NAMESPACE" --timeout="${timeout}s" || {
        echo "Warning: Timeout waiting for pods. Continuing anyway..."
    }
}

# Step 1: Create namespace
echo "Step 1: Creating namespace..."
kubectl apply -f namespace.yaml
echo "✓ Namespace created"
echo ""

# Step 2: Create ConfigMap and Secrets
echo "Step 2: Creating ConfigMap and Secrets..."
kubectl apply -f configmap.yaml
kubectl apply -f secret.yaml
echo "✓ ConfigMap and Secrets created"
echo ""

# Step 3: Deploy PostgreSQL
echo "Step 3: Deploying PostgreSQL..."
kubectl apply -f postgres-pvc.yaml
kubectl apply -f postgres-statefulset.yaml
kubectl apply -f postgres-service.yaml
wait_for_pods "app=postgres" 180
echo "✓ PostgreSQL deployed"
echo ""

# Step 4: Deploy Backend
echo "Step 4: Deploying Backend..."
kubectl apply -f backend-deployment.yaml
kubectl apply -f backend-service.yaml
wait_for_pods "component=backend" 120
echo "✓ Backend deployed"
echo ""

# Step 5: Deploy Frontend
echo "Step 5: Deploying Frontend..."
kubectl apply -f frontend-deployment.yaml
kubectl apply -f frontend-service.yaml
wait_for_pods "component=frontend" 120
echo "✓ Frontend deployed"
echo ""

# Optional: Deploy Ingress
read -p "Do you want to deploy Ingress? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Step 6: Deploying Ingress..."
    kubectl apply -f ingress.yaml
    echo "✓ Ingress deployed"
    echo ""
fi

# Display deployment status
echo "=========================================="
echo "Deployment Summary"
echo "=========================================="
echo ""

echo "All resources in namespace '$NAMESPACE':"
kubectl get all -n "$NAMESPACE"
echo ""

echo "Services:"
kubectl get svc -n "$NAMESPACE"
echo ""

echo "=========================================="
echo "Deployment Complete!"
echo "=========================================="
echo ""

# Get frontend service details
FRONTEND_SERVICE=$(kubectl get svc frontend-service -n "$NAMESPACE" -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || echo "pending")

if [ "$FRONTEND_SERVICE" != "pending" ] && [ -n "$FRONTEND_SERVICE" ]; then
    echo "Frontend is accessible at: http://$FRONTEND_SERVICE"
else
    echo "Frontend LoadBalancer IP is pending or not available."
    echo "For local access, use port forwarding:"
    echo "  kubectl port-forward svc/frontend-service 3000:80 -n $NAMESPACE"
    echo "  Then access at: http://localhost:3000"
fi

echo ""
echo "To view logs:"
echo "  Backend:  kubectl logs -f deployment/fullstack-todo-backend -n $NAMESPACE"
echo "  Frontend: kubectl logs -f deployment/fullstack-todo-frontend -n $NAMESPACE"
echo "  Database: kubectl logs -f statefulset/postgres -n $NAMESPACE"
echo ""
