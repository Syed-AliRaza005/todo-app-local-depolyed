#!/bin/bash

# Cleanup script for Fullstack Todo Application
# This script removes all Kubernetes resources

set -e

NAMESPACE="fullstack-todo"

echo "=========================================="
echo "Cleaning up Fullstack Todo Application"
echo "=========================================="
echo ""

# Confirm deletion
read -p "This will delete all resources in namespace '$NAMESPACE'. Are you sure? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cleanup cancelled."
    exit 0
fi

echo "Deleting all resources..."

# Delete in reverse order
kubectl delete -f ingress.yaml --ignore-not-found=true
kubectl delete -f frontend-service.yaml --ignore-not-found=true
kubectl delete -f frontend-deployment.yaml --ignore-not-found=true
kubectl delete -f backend-service.yaml --ignore-not-found=true
kubectl delete -f backend-deployment.yaml --ignore-not-found=true
kubectl delete -f postgres-service.yaml --ignore-not-found=true
kubectl delete -f postgres-statefulset.yaml --ignore-not-found=true
kubectl delete -f postgres-pvc.yaml --ignore-not-found=true
kubectl delete -f secret.yaml --ignore-not-found=true
kubectl delete -f configmap.yaml --ignore-not-found=true

# Optional: Delete namespace (this will delete everything)
read -p "Do you want to delete the namespace '$NAMESPACE'? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    kubectl delete namespace "$NAMESPACE" --ignore-not-found=true
    echo "✓ Namespace deleted"
else
    echo "Namespace preserved"
fi

echo ""
echo "=========================================="
echo "Cleanup Complete!"
echo "=========================================="
