# Chuyên đề 4: ArgoCD
## Tuần 9 (5 ngày) — Từ cơ bản đến nâng cao

> `swohn` là prefix công ty. Bitbucket: `https://github.com/softwareOneHN/`

---

### Ngày 41: GitOps Fundamentals

**Lý thuyết (3h)**
- GitOps là gì: Git as single source of truth cho infrastructure và application state
- GitOps principles:
  - Declarative: desired state mô tả trong Git
  - Versioned & Immutable: mọi thay đổi qua Git commits
  - Pulled Automatically: agent tự sync từ Git
  - Continuously Reconciled: agent đảm bảo actual = desired
- Push-based vs Pull-based deployment:
  - Push: CI pipeline deploy trực tiếp (kubectl apply, helm install)
  - Pull: Agent trong cluster tự pull changes từ Git (ArgoCD, Flux)
- Tại sao Pull-based tốt hơn: security (không cần cluster credentials trong CI), audit trail, drift detection
- GitOps repository patterns:
  - Mono-repo: app code + manifests cùng repo
  - Multi-repo: app code riêng, manifests riêng (project dùng pattern này)
- Helm vs Kustomize vs Plain YAML

**Thực hành (2h)**
- Hiểu GitOps flow trong project:

```
Developer workflow:
1. Terraform apply → tạo AWS resources (IAM, SQS, ...)
2. Terraform commit Helm values lên Bitbucket repo "argo-cd"
3. ArgoCD detect changes trong Bitbucket repo
4. ArgoCD sync: install/upgrade Helm charts lên EKS cluster

Bitbucket repo structure (argo-cd):
├── default-charts/
│   ├── karpenter/
│   │   ├── Chart.yaml        # Helm chart reference
│   │   ├── values.yaml       # Default values
│   │   └── <cluster>.yaml    # Cluster-specific overrides
│   ├── cilium/
│   │   ├── Chart.yaml
│   │   └── values.yaml
│   ├── crossplane/
│   │   ├── Chart.yaml
│   │   └── values.yaml
│   └── eks-node-templates/
│       └── workload.yaml      # Karpenter NodePool + EC2NodeClass
```

- So sánh traditional deployment vs GitOps deployment
- Vẽ sơ đồ GitOps flow cho project

**Bài kiểm tra:** Giải thích 4 principles của GitOps và cách project áp dụng từng principle

---

### Ngày 42: ArgoCD Architecture & Installation

**Lý thuyết (3h)**
- ArgoCD components:
  - API Server: gRPC/REST API, Web UI, CLI
  - Repo Server: clone Git repos, generate manifests
  - Application Controller: reconciliation loop, sync operations
  - ApplicationSet Controller: template-based Application generation
  - Redis: caching layer
  - Dex/OIDC: authentication (disabled trong project)
  - Notifications Controller: alerts
- ArgoCD CRDs: Application, AppProject, ApplicationSet
- Sync strategies: Manual vs Auto-sync, self-heal, prune
- Health assessment: Healthy, Progressing, Degraded, Suspended, Missing
- IRSA cho ArgoCD: tại sao cần AWS access

**Thực hành (2h)**
- Phân tích ArgoCD Helm installation trong project:

```hcl
# catalogs/modules/eks-addons/argocd.tf
resource "helm_release" "argocd" {
  name       = "argo-cd"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  version    = "8.1.1"
  namespace  = "argo-cd"
  timeout    = 600
  
  values = [
    templatefile(".../argocd.yaml", {
      role       = aws_iam_role.argocd[0].arn  # IRSA
      hook_token = random_string.random[0].result
      tolerations = ...
      node_selector = ...
    })
  ]
}
```

- Phân tích Helm values được set qua `set` blocks:

```hcl
# catalogs/units/eks-addons/terragrunt.hcl
argocd_helm_values = {
  # Controller
  "controller.replicas" = "1"
  
  # Dex disabled
  "dex.enabled" = "false"
  
  # Redis HA disabled (nonprod)
  "redis-ha.enabled" = "false"
  
  # Server autoscaling
  "server.autoscaling.enabled"     = "true"
  "server.autoscaling.minReplicas" = "1"
  "server.autoscaling.maxReplicas" = "4"
  
  # ApplicationSet enabled
  "applicationSet.enabled" = "true"
  
  # Notifications enabled
  "notifications.enabled" = "true"
  "notifications.extraEnv[0].name"  = "TZ"
  "notifications.extraEnv[0].value" = "Asia/Ho_Chi_Minh"
}
```

- Phân tích IRSA cho ArgoCD:

```hcl
# ArgoCD cần AssumeRole để quản lý multi-cluster
data "aws_iam_policy_document" "argocd" {
  statement {
    sid     = "AssumeRole"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    resources = ["*"]
  }
}
```

**Bài kiểm tra:** Giải thích tại sao ArgoCD cần `sts:AssumeRole` permission

---

### Ngày 43: ArgoCD Secrets & Git Integration

**Lý thuyết (2h)**
- ArgoCD secret types:
  - Repository credentials: SSH key, HTTPS token
  - Cluster credentials: kubeconfig, bearer token
  - Helm repository credentials: username/password
- Secret labels: `argocd.argoproj.io/secret-type`
- SSH key generation: `tls_private_key` resource
- Bitbucket webhook: push events trigger ArgoCD sync
- Multi-cluster management: cluster secrets

**Thực hành (3h)**
- Phân tích Git credentials setup:

```hcl
# catalogs/modules/eks-addons/argocd.tf

# SSH key cho Bitbucket access
resource "kubernetes_secret" "argocd_git_creds" {
  metadata {
    name      = "ssh-bitbucket-repo"
    namespace = "argo-cd"
    labels = {
      "argocd.argoproj.io/secret-type" = "repository"
    }
  }
  data = {
    type          = "git"
    name          = "ssh-bitbucket-repo"
    url           = "git@github.com:softwareOneHN/${lower(var.bitbucket_repo.name)}.git"
    sshPrivateKey = tls_private_key.repo_key.private_key_openssh
  }
}
```

- Phân tích cluster credentials:

```hcl
# In-cluster credentials (cluster hiện tại)
resource "kubernetes_secret" "argocd_cluster_creds" {
  metadata {
    name      = local.cluster_name
    namespace = "argo-cd"
    labels = {
      "argocd.argoproj.io/secret-type" = "cluster"
    }
    annotations = {
      "cluster-id"       = local.cluster_name
      "account-id"       = local.account_id
      "cluster-endpoint" = var.eks_cluster_endpoint
      "vpc-id"           = var.vpc_id
    }
  }
  data = {
    config = "{\"tlsClientConfig\":{\"insecure\":false}}"
    name   = local.cluster_name
    server = "https://kubernetes.default.svc"  # In-cluster
  }
}
```

- Phân tích Bitbucket webhook:

```hcl
# Webhook trigger ArgoCD sync khi có push event
resource "bitbucket_hook" "argocd" {
  repository  = lower(var.bitbucket_repo.name)
  owner       = var.bitbucket_workspace  # "softwareOneHN"
  description = "Argo CD webhook"
  url         = "${var.argocd.url}/api/webhook"
  secret      = random_string.secret_key[0].result
  active      = true
  events      = ["repo:push"]
}
```

- Trace luồng: Git Push → Bitbucket Webhook → ArgoCD API → Sync Application

**Bài kiểm tra:** Thiết kế secret management cho multi-cluster ArgoCD (3 clusters)

---

### Ngày 44: ArgoCD Apps — Bootstrap Pattern & ApplicationSets

**Lý thuyết (3h)**
- App of Apps pattern: một Application quản lý nhiều Applications
- ArgoCD Apps Helm chart: `argocd-apps` — bootstrap pattern
- ApplicationSet: template-based Application generation
  - Generators: Git, List, Cluster, Matrix, Merge
  - Templates: Application template với placeholders
- Sync waves: thứ tự sync Applications
- Sync options: `CreateNamespace`, `PruneLast`, `ServerSideApply`
- Health checks: custom health checks cho CRDs

**Thực hành (2h)**
- Phân tích ArgoCD Apps bootstrap trong project:

```hcl
# catalogs/modules/eks-addons/argocd_apps.tf
resource "helm_release" "argocd_app" {
  name       = "argocd-apps"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argocd-apps"
  version    = "2.0.2"
  namespace  = "argo-cd"
  
  values = [
    templatefile(".../argocd-apps.yaml", {
      repo      = "git@github.com:softwareOneHN/${lower(var.bitbucket_repo.name)}.git"
      namespace = "argo-cd"
      branch    = var.bitbucket_repo.branch  # "main"
    })
  ]
  
  depends_on = [
    helm_release.argocd  # ArgoCD phải install trước
  ]
}
```

- Hiểu bootstrap flow:

```
1. Terraform install ArgoCD Helm chart
2. Terraform install ArgoCD Apps Helm chart
   → Tạo "root" Application pointing to Bitbucket repo
3. Root Application scan Bitbucket repo
   → Discover default-charts/* directories
4. Mỗi directory = 1 Application (karpenter, cilium, crossplane...)
5. ArgoCD sync từng Application
```

- Thiết kế ApplicationSet cho multi-environment:

```yaml
# Ví dụ ApplicationSet với Git Generator
apiVersion: argoproj.io/v1alpha1
kind: ApplicationSet
metadata:
  name: cluster-addons
spec:
  generators:
    - git:
        repoURL: git@github.com:softwareOneHN/argo-cd.git
        revision: main
        directories:
          - path: default-charts/*
  template:
    metadata:
      name: '{{path.basename}}'
    spec:
      project: default
      source:
        repoURL: git@github.com:softwareOneHN/argo-cd.git
        targetRevision: main
        path: '{{path}}'
      destination:
        server: https://kubernetes.default.svc
        namespace: infra-tools
```

**Bài kiểm tra:** Thiết kế App of Apps cho 3 environments (dev, sit, uat) với shared base config

---

### Ngày 45: ArgoCD Ingress, Monitoring & Operations

**Lý thuyết (2h)**
- ArgoCD Ingress patterns:
  - ALB Ingress (project dùng): AWS ALB Controller annotations
  - NLB → ALB chaining: cho external access
  - Nginx Ingress: alternative
- ArgoCD monitoring: metrics, health checks, notifications
- ArgoCD CLI: `argocd app list`, `sync`, `diff`, `rollback`
- Disaster recovery: backup/restore Applications
- RBAC: projects, roles, policies

**Thực hành (3h)**
- Phân tích ALB Ingress configuration:

```hcl
# ArgoCD Server Ingress qua ALB
"server.ingressGrpc.enabled" = "true"
"server.ingressGrpc.annotations.alb\\.ingress\\.kubernetes\\.io/listen-ports"   = "[{\"HTTPS\": 443},{\"HTTP\": 80}]"
"server.ingressGrpc.annotations.alb\\.ingress\\.kubernetes\\.io/ssl-redirect"   = "443"
"server.ingressGrpc.annotations.alb\\.ingress\\.kubernetes\\.io/scheme"         = "internal"
"server.ingressGrpc.annotations.alb\\.ingress\\.kubernetes\\.io/target-type"    = "ip"
"server.ingressGrpc.annotations.alb\\.ingress\\.kubernetes\\.io/group\\.name"   = "<alb-group>"
"server.ingressGrpc.annotations.alb\\.ingress\\.kubernetes\\.io/certificate-arn" = "<acm-cert>"
"server.service.type" = "ClusterIP"
```

- Trace traffic flow:

```
User → Route53 (DNS) → NLB (TCP 443) → ALB (HTTPS) → ArgoCD Server Pod
                                                        ↓
                                                   ClusterIP Service
```

- ArgoCD CLI operations:

```bash
# Login
argocd login argocd.example.io --grpc-web

# List applications
argocd app list

# Sync specific app
argocd app sync karpenter

# Check diff
argocd app diff cilium

# Rollback
argocd app rollback karpenter 1

# Hard refresh (clear cache)
argocd app get karpenter --hard-refresh
```

- Thiết kế notification rules cho Slack/Teams

**Bài kiểm tra:** Troubleshoot scenario: Application stuck in "Progressing" state — liệt kê các bước debug

---

## Tổng kết Tuần 9

| Ngày | Chủ đề | Kỹ năng đạt được |
|------|--------|-------------------|
| 41 | GitOps Fundamentals | GitOps principles, push vs pull, repository patterns |
| 42 | ArgoCD Architecture | Components, Helm installation, IRSA, Helm values |
| 43 | Secrets & Git Integration | SSH credentials, cluster secrets, Bitbucket webhook |
| 44 | Apps & ApplicationSets | Bootstrap pattern, App of Apps, ApplicationSet generators |
| 45 | Ingress & Operations | ALB Ingress, CLI, monitoring, troubleshooting |
