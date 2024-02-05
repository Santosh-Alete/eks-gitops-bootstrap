# 🚀 EKS GitOps Bootstrap

One-command EKS cluster bootstrap using ArgoCD and Helm. Deploys all platform services via GitOps app-of-apps pattern.

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Git Repository                         │
│  ┌─────────────┐  ┌──────────────────────────────────┐  │
│  │   ArgoCD    │  │        Platform Apps              │  │
│  │  App-of-Apps│──│  ingress-nginx, cert-manager,     │  │
│  │             │  │  external-dns, metrics-server,    │  │
│  │             │  │  cluster-autoscaler, prometheus,  │  │
│  │             │  │  fluent-bit, ALB controller       │  │
│  └─────────────┘  └──────────────────────────────────┘  │
└────────────────────────────┬────────────────────────────┘
                             │ GitOps Sync
                             ▼
┌─────────────────────────────────────────────────────────┐
│                    EKS Cluster                            │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌────────┐  │
│  │ ArgoCD   │  │ Ingress  │  │Monitoring│  │Logging │  │
│  │          │  │ (nginx)  │  │(Prom+Graf│  │(Fluent)│  │
│  └──────────┘  └──────────┘  └──────────┘  └────────┘  │
└─────────────────────────────────────────────────────────┘
```

## Features

- **One-Command Bootstrap** — `./scripts/bootstrap.sh` installs ArgoCD and deploys all platform services
- **App-of-Apps Pattern** — Single ArgoCD Application manages all platform apps declaratively
- **Version Pinned** — All Helm charts pinned to specific versions for reproducibility
- **Standardized App Template** — Helm chart template for application teams with best practices baked in
- **GitOps-Driven** — All changes through Git PRs, no manual `kubectl apply`
- **Self-Service** — Dev teams onboard by adding their app to the repo

## Impact

| Metric | Before | After |
|--------|--------|-------|
| Cluster bootstrap time | 2-3 hours manual | 15 minutes automated |
| Platform service drift | Frequent | Zero (GitOps enforced) |
| Dev team onboarding | Days | Hours (self-service template) |
| Teams using platform | — | 20+ teams enabled |

## Quick Start

```bash
# Prerequisites: kubectl configured for target cluster
./scripts/bootstrap.sh

# Verify ArgoCD is running
kubectl get pods -n argocd

# Access ArgoCD UI
kubectl port-forward svc/argocd-server -n argocd 8080:443
# Username: admin
# Password: kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
```

## Platform Apps

| App | Chart Version | Purpose |
|-----|---------------|---------|
| ingress-nginx | 4.9.1 | Ingress controller |
| cert-manager | v1.14.4 | TLS certificate automation |
| external-dns | 1.14.3 | DNS record management |
| metrics-server | 3.12.0 | Pod resource metrics |
| cluster-autoscaler | 9.35.0 | Node auto-scaling |
| kube-prometheus-stack | 57.0.3 | Monitoring + Grafana |
| fluent-bit | 0.43.0 | Log forwarding |
| aws-load-balancer-controller | 1.7.1 | AWS ALB/NLB integration |

## App Template for Dev Teams

```bash
# Copy the template
cp -r app-template/ my-app/

# Customize values.yaml
vim my-app/values.yaml

# Deploy via ArgoCD (add to platform-apps or create separate ArgoCD Application)
```

The template enforces: resource limits, liveness/readiness probes, PodDisruptionBudget, anti-affinity, and security context.

## Structure

```
├── argocd/                   # ArgoCD installation and app-of-apps
├── platform-apps/            # Platform service Helm values
│   ├── ingress-nginx/
│   ├── cert-manager/
│   ├── external-dns/
│   ├── metrics-server/
│   ├── cluster-autoscaler/
│   ├── kube-prometheus-stack/
│   ├── fluent-bit/
│   └── aws-load-balancer-controller/
├── app-template/             # Standardized Helm chart for app teams
├── scripts/                  # Bootstrap automation
└── docs/                     # Onboarding guide
```

## Author

**Santosh Alete** — [GitHub](https://github.com/Santosh-Alete) | [LinkedIn](https://linkedin.com/in/santosh-alete-09260a27b/) | [Portfolio](https://santosh-alete.github.io)
