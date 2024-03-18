#!/bin/bash
# Bootstrap EKS cluster with ArgoCD and platform services
set -euo pipefail

echo "=== EKS GitOps Bootstrap ==="
echo ""

# Check prerequisites
command -v kubectl >/dev/null 2>&1 || { echo "kubectl required but not found"; exit 1; }
command -v helm >/dev/null 2>&1 || { echo "helm required but not found"; exit 1; }

CONTEXT=$(kubectl config current-context)
echo "Target cluster: $CONTEXT"
read -p "Continue? (y/n) " -n 1 -r
echo ""
[[ $REPLY =~ ^[Yy]$ ]] || exit 0

# Install ArgoCD
echo "[1/4] Installing ArgoCD..."
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update
helm upgrade --install argocd argo/argo-cd \
  --namespace argocd \
  --version 6.4.1 \
  --set server.service.type=ClusterIP \
  --set configs.params."server\.insecure"=true \
  --wait --timeout 5m

# Wait for ArgoCD to be ready
echo "[2/4] Waiting for ArgoCD to be ready..."
kubectl wait --for=condition=available deployment/argocd-server -n argocd --timeout=300s

# Apply projects
echo "[3/4] Creating ArgoCD projects..."
kubectl apply -f argocd/projects.yml

# Apply app-of-apps
echo "[4/4] Deploying platform apps via app-of-apps..."
kubectl apply -f argocd/app-of-apps.yml

echo ""
echo "=== Bootstrap Complete ==="
echo ""
echo "ArgoCD UI: kubectl port-forward svc/argocd-server -n argocd 8080:443"
echo "Password:  kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d"
