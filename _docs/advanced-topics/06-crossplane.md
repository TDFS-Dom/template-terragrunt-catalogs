# Chuyên đề 6: Crossplane
## Tuần 11 (5 ngày) — Từ cơ bản đến nâng cao

> `swohn` là prefix công ty. Bitbucket: `https://github.com/softwareOneHN/`

---

### Ngày 51: Infrastructure from Kubernetes — Concepts

**Lý thuyết (3h)**
- Vấn đề: Terraform quản lý infrastructure bên ngoài cluster, developers cần DevOps tạo resources
- Infrastructure from Kubernetes: quản lý AWS resources bằng Kubernetes manifests
- So sánh approaches:
  - Terraform/Terragrunt: declarative, external tool, state file
  - AWS CDK/CloudFormation: AWS-native, stack-based
  - Crossplane: Kubernetes-native, CRDs, reconciliation loop
  - AWS Controllers for Kubernetes (ACK): AWS-specific
- Khi nào dùng Crossplane vs Terraform:
  - Crossplane: self-service cho developers, dynamic resources, K8s-native workflow
  - Terraform: foundational infrastructure, complex dependencies, multi-provider
- Kubernetes Operator pattern: Custom Resources + Controller = automation
- Crossplane trong project: bổ sung Terraform, cho phép teams tự tạo resources

**Thực hành (2h)**
- Hiểu vị trí Crossplane trong architecture:

```
Infrastructure Layers:
┌─────────────────────────────────────────────┐
│ Layer 3: Application Resources              │
│ (Crossplane — developers self-service)      │
│ S3 buckets, ECR repos, IAM roles,           │
│ Route53 records, Secrets Manager             │
├─────────────────────────────────────────────┤
│ Layer 2: Platform Services                  │
│ (Terraform/Terragrunt — DevOps team)        │
│ EKS, RDS, ElastiCache, MSK, VPC            │
├─────────────────────────────────────────────┤
│ Layer 1: Foundation                         │
│ (Terraform/Terragrunt — DevOps team)        │
│ AWS Accounts, VPC, KMS, IAM baseline        │
└─────────────────────────────────────────────┘
```

- So sánh workflow:

```
Terraform workflow:
Developer → Jira ticket → DevOps review → PR → Plan → Apply

Crossplane workflow:
Developer → kubectl apply -f s3-bucket.yaml → Crossplane creates S3 bucket
(Self-service, no DevOps bottleneck)
```

**Bài kiểm tra:** Liệt kê 3 use cases phù hợp Crossplane và 3 use cases phù hợp Terraform

---

### Ngày 52: Crossplane Architecture & Core Concepts

**Lý thuyết (3h)**
- Crossplane core components:
  - Crossplane Pod: core controller, package manager
  - RBAC Manager: quản lý permissions cho providers
  - Provider: plugin kết nối cloud APIs (AWS, GCP, Azure)
  - ProviderConfig: authentication configuration
- Resource hierarchy:
  - Managed Resource (MR): 1:1 mapping với cloud resource (e.g., `Bucket`, `Role`)
  - Composite Resource (XR): abstract resource, combine nhiều MRs
  - Composition: template định nghĩa cách XR tạo MRs
  - Claim (XRC): namespace-scoped request cho XR
- Reconciliation loop: Crossplane liên tục đảm bảo actual = desired state
- Package management: Provider packages, Configuration packages
- IRSA cho Crossplane: cách authenticate với AWS

**Thực hành (2h)**
- Hiểu resource hierarchy qua ví dụ:

```
Claim (namespace-scoped)          Composite Resource (cluster-scoped)
┌──────────────────┐              ┌──────────────────────────┐
│ S3BucketClaim    │──creates──►  │ XS3Bucket                │
│ namespace: app   │              │ (Composite Resource)     │
│ spec:            │              │                          │
│   region: ap-se-1│              │ Composition template:    │
│   encryption: kms│              │ ├── aws_s3_bucket        │
└──────────────────┘              │ ├── aws_s3_bucket_policy │
                                  │ └── aws_s3_encryption    │
                                  └──────────────────────────┘
                                           │
                                           ▼
                                  Managed Resources (actual AWS resources)
                                  ├── Bucket (S3)
                                  ├── BucketPolicy
                                  └── BucketServerSideEncryptionConfiguration
```

- Phân tích IRSA setup cho Crossplane trong project:

```hcl
# catalogs/modules/eks-addons/crossplane.tf

# Trust policy — StringLike cho wildcard service accounts
data "aws_iam_policy_document" "irsa_crossplane" {
  dynamic "statement" {
    for_each = var.eks_provider_arn
    content {
      effect  = "Allow"
      actions = ["sts:AssumeRoleWithWebIdentity"]
      principals {
        type        = "Federated"
        identifiers = [statement.value]
      }
      condition {
        test     = "StringLike"  # ← StringLike (không phải StringEquals)
        variable = "...oidc...:sub"
        values   = [
          "system:serviceaccount:infra-tools:crossplane",
          "system:serviceaccount:infra-tools:upbound-provider-aws-*"
          # Wildcard cho tất cả AWS provider SAs
        ]
      }
    }
  }
}
```

- Giải thích tại sao dùng `StringLike` thay vì `StringEquals`:
  - Crossplane tạo dynamic ServiceAccounts cho mỗi Provider
  - Pattern `upbound-provider-aws-*` match tất cả AWS provider SAs

**Bài kiểm tra:** Vẽ sơ đồ Crossplane architecture với IRSA trust chain

---

### Ngày 53: Crossplane IAM Permissions & Provider Setup

**Lý thuyết (2h)**
- Crossplane Provider types:
  - `upbound/provider-aws-*`: family providers (modular, recommended)
  - `crossplane-contrib/provider-aws`: monolithic provider (legacy)
- ProviderConfig: cách configure authentication
  - IRSA: recommended cho EKS
  - Access keys: không recommended (security risk)
  - AssumeRole: cross-account access
- Permission scoping: least privilege cho Crossplane

**Thực hành (3h)**
- Phân tích IAM permissions trong project:

```hcl
# catalogs/modules/eks-addons/crossplane.tf
data "aws_iam_policy_document" "crossplane" {
  # ECR — full access
  statement {
    sid       = "ECRPermissions"
    actions   = ["ecr:*"]
    resources = ["*"]
  }

  # S3 — full access
  statement {
    sid       = "S3Permissions"
    actions   = ["s3:*"]
    resources = ["*"]
  }

  # Route53 — full access
  statement {
    sid       = "Route53Permissions"
    actions   = ["route53:*"]
    resources = ["*"]
  }

  # IAM — granular permissions
  statement {
    sid = "IAMPermissions"
    actions = [
      "iam:CreateRole", "iam:DeleteRole", "iam:GetRole",
      "iam:UpdateRole", "iam:AttachRolePolicy", "iam:DetachRolePolicy",
      "iam:CreatePolicy", "iam:DeletePolicy", "iam:GetPolicy",
      "iam:CreateInstanceProfile", "iam:DeleteInstanceProfile",
      "iam:TagRole", "iam:UntagRole",
      ...
    ]
    resources = ["*"]
  }

  # STS — cross-account và identity
  statement {
    sid     = "CrossplaneAdditionalPermissions"
    actions = ["sts:AssumeRole", "sts:GetCallerIdentity", "sts:TagSession"]
    resources = ["*"]
  }

  # Secrets Manager — full access
  statement {
    sid       = "SecretmanagerReadWrite"
    actions   = ["secretsmanager:*"]
    resources = ["*"]
  }

  # KMS — conditional (nếu có custom KMS)
  dynamic "statement" {
    for_each = var.custom_kms_arn != null ? [1] : []
    content {
      sid = "KMSPermissions"
      actions = [
        "kms:Encrypt", "kms:Decrypt", "kms:ReEncrypt*",
        "kms:GenerateDataKey*", "kms:DescribeKey",
        "kms:CreateGrant", "kms:ListGrants"
      ]
      resources = [var.custom_kms_arn]
    }
  }
}
```

- Tổng hợp Crossplane permissions trong project:

```
Crossplane có thể quản lý:
├── ECR: tạo/xóa repositories
├── S3: tạo/xóa buckets, policies, encryption
├── Route53: tạo/xóa hosted zones, records
├── IAM: tạo/xóa roles, policies, instance profiles
├── Secrets Manager: tạo/xóa secrets
├── KMS: encrypt/decrypt (nếu configured)
└── STS: assume roles (cross-account)
```

- Setup ProviderConfig:

```yaml
# ProviderConfig cho AWS (IRSA)
apiVersion: aws.upbound.io/v1beta1
kind: ProviderConfig
metadata:
  name: default
spec:
  credentials:
    source: IRSA  # Sử dụng IRSA từ EKS
```

**Bài kiểm tra:** Đề xuất cách restrict Crossplane permissions cho production (least privilege)

---

### Ngày 54: Crossplane Managed Resources & Compositions

**Lý thuyết (3h)**
- Managed Resources (MR):
  - 1:1 mapping với cloud resource
  - Declarative: define desired state
  - Reconciled: Crossplane ensures actual = desired
  - Status: Ready, Synced conditions
- Compositions:
  - Template cho Composite Resources
  - Patches: map fields từ XR → MR
  - Patch types: FromCompositeFieldPath, ToCompositeFieldPath, CombineFromComposite
- CompositeResourceDefinition (XRD):
  - Schema cho Composite Resource
  - OpenAPI v3 schema validation
  - Claim namespace scoping

**Thực hành (2h)**
- Tạo Managed Resource trực tiếp:

```yaml
# Tạo S3 Bucket qua Crossplane
apiVersion: s3.aws.upbound.io/v1beta1
kind: Bucket
metadata:
  name: app-data-bucket
spec:
  forProvider:
    region: ap-southeast-1
    tags:
      Environment: dev
      ManagedBy: crossplane
  providerConfigRef:
    name: default
```

- Tạo Composition cho S3 bucket với encryption:

```yaml
# CompositeResourceDefinition
apiVersion: apiextensions.crossplane.io/v1
kind: CompositeResourceDefinition
metadata:
  name: xs3buckets.custom.example.com
spec:
  group: custom.example.com
  names:
    kind: XS3Bucket
    plural: xs3buckets
  claimNames:
    kind: S3BucketClaim
    plural: s3bucketclaims
  versions:
    - name: v1alpha1
      served: true
      referenceable: true
      schema:
        openAPIV3Schema:
          type: object
          properties:
            spec:
              type: object
              properties:
                region:
                  type: string
                  default: ap-southeast-1
                encryption:
                  type: string
                  enum: [AES256, aws:kms]
                  default: aws:kms

---
# Composition
apiVersion: apiextensions.crossplane.io/v1
kind: Composition
metadata:
  name: s3bucket-with-encryption
spec:
  compositeTypeRef:
    apiVersion: custom.example.com/v1alpha1
    kind: XS3Bucket
  resources:
    - name: bucket
      base:
        apiVersion: s3.aws.upbound.io/v1beta1
        kind: Bucket
        spec:
          forProvider:
            region: ap-southeast-1
      patches:
        - fromFieldPath: spec.region
          toFieldPath: spec.forProvider.region
    - name: encryption
      base:
        apiVersion: s3.aws.upbound.io/v1beta1
        kind: BucketServerSideEncryptionConfiguration
        spec:
          forProvider:
            bucketSelector:
              matchControllerRef: true
            rule:
              - applyServerSideEncryptionByDefault:
                  - sseAlgorithm: aws:kms
      patches:
        - fromFieldPath: spec.encryption
          toFieldPath: spec.forProvider.rule[0].applyServerSideEncryptionByDefault[0].sseAlgorithm
```

- Tạo Claim:

```yaml
# Developer tạo Claim (namespace-scoped)
apiVersion: custom.example.com/v1alpha1
kind: S3BucketClaim
metadata:
  name: my-app-data
  namespace: app-team
spec:
  region: ap-southeast-1
  encryption: aws:kms
```

**Bài kiểm tra:** Tạo Composition cho ECR repository với lifecycle policy và cross-account access

---

### Ngày 55: Crossplane Helm Deployment, Operations & Best Practices

**Lý thuyết (2h)**
- Crossplane Helm chart configuration
- Crossplane upgrade strategies
- Monitoring: health checks, metrics, events
- Troubleshooting: resource not syncing, permission errors, provider crashes
- Best practices:
  - Composition versioning
  - RBAC cho Claims (namespace isolation)
  - Resource limits cho providers
  - Drift detection và remediation

**Thực hành (3h)**
- Phân tích Crossplane Helm values trong project:

```yaml
# catalogs/modules/eks-addons/templates/default-charts/crossplane.yaml
crossplane:
  replicas: 1
  deploymentStrategy: RollingUpdate
  
  # Node placement — chạy trên infra nodes
  nodeSelector:
    type: infra
  tolerations:
    - key: CriticalAddonsOnly
      operator: Exists
  
  # RBAC Manager
  rbacManager:
    deploy: true
    managementPolicy: Basic
    replicas: 1
  
  # Resources
  resourcesCrossplane:
    limits:
      cpu: 100m
      memory: 512Mi
    requests:
      cpu: 100m
      memory: 256Mi
  
  # Security
  securityContextCrossplane:
    runAsUser: 65532
    runAsGroup: 65532
    allowPrivilegeEscalation: false
    readOnlyRootFilesystem: true
  
  # Webhooks
  webhooks:
    enabled: true
  
  # Metrics
  metrics:
    enabled: true
  
  # Package cache
  packageCache:
    sizeLimit: 20Mi
```

- Troubleshooting commands:

```bash
# Kiểm tra Crossplane status
kubectl get crossplane

# Kiểm tra Providers
kubectl get providers
kubectl describe provider upbound-provider-aws-s3

# Kiểm tra ProviderConfig
kubectl get providerconfig

# Kiểm tra Managed Resources
kubectl get managed
kubectl describe bucket my-bucket

# Kiểm tra Composite Resources
kubectl get composite
kubectl get claim --all-namespaces

# Debug resource không sync
kubectl describe bucket my-bucket
# → Xem Events và Status.Conditions

# Kiểm tra provider logs
kubectl logs -n infra-tools -l pkg.crossplane.io/revision -f
```

- Operations scenarios:

```bash
# Scenario 1: Resource stuck in "Creating"
kubectl describe bucket my-bucket
# → Check: IAM permissions, region, naming conflicts

# Scenario 2: Provider CrashLoopBackOff
kubectl logs -n infra-tools upbound-provider-aws-s3-xxxxx
# → Check: IRSA configuration, ProviderConfig

# Scenario 3: Drift detected
kubectl get bucket my-bucket -o yaml
# → Compare spec.forProvider vs status.atProvider
# Crossplane sẽ tự reconcile về desired state
```

- Best practices checklist:

```
✅ IRSA authentication (không dùng access keys)
✅ Least privilege IAM permissions
✅ Resource limits cho providers
✅ Namespace isolation qua Claims
✅ Composition versioning (v1alpha1 → v1beta1 → v1)
✅ Monitoring: Prometheus metrics enabled
✅ Security context: non-root, read-only filesystem
✅ Package cache sizing phù hợp
```

**Bài kiểm tra cuối chuyên đề:** Thiết kế Crossplane platform cho team mới:
1. Tạo XRD + Composition cho S3 bucket (encrypted, tagged)
2. Tạo XRD + Composition cho ECR repository (lifecycle policy)
3. Setup RBAC cho phép team chỉ tạo Claims trong namespace của họ
4. Viết troubleshooting runbook cho 3 common issues

---

## Tổng kết Tuần 11

| Ngày | Chủ đề | Kỹ năng đạt được |
|------|--------|-------------------|
| 51 | Infrastructure from K8s | Crossplane vs Terraform, use cases, architecture layers |
| 52 | Crossplane Architecture | Core concepts, resource hierarchy, IRSA setup |
| 53 | IAM & Provider Setup | Permissions analysis, ProviderConfig, authentication |
| 54 | MRs & Compositions | Managed Resources, XRD, Composition, Claims |
| 55 | Helm & Operations | Helm config, troubleshooting, monitoring, best practices |
