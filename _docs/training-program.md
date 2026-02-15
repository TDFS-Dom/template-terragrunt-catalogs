# Chương trình đào tạo Infrastructure as Code
## Terragrunt Multi-Tenant trên AWS

---

## Thông tin quan trọng

- `swohn` là prefix viết tắt của công ty, xuất hiện xuyên suốt trong tên resources (ví dụ: `nonprod-swohn-vpc`, `nonprod-dev-swohn-rds`)
- Tất cả source code infrastructure được lưu tại Bitbucket workspace công ty: `https://github.com/softwareOneHN/`
- Repository catalogs chính: `https://github.com/softwareOneHN/terragrunt-catalogs.git`

## Tổng quan chương trình

Chương trình đào tạo end-to-end dành cho DevOps Engineers, giúp nắm vững toàn bộ hệ thống infrastructure được quản lý bằng Terraform + Terragrunt theo mô hình multi-tenant, multi-account trên AWS.

### Đối tượng
- DevOps Engineers mới gia nhập team
- Backend Engineers muốn hiểu infrastructure
- Team leads cần review infrastructure changes

### Thời lượng
- Tổng: 5 tuần (25 ngày làm việc)
- Mỗi ngày: 2-3 giờ lý thuyết + 1-2 giờ thực hành

### Yêu cầu đầu vào
- Kiến thức cơ bản về Linux, networking (IP, subnet, DNS)
- Có AWS account hoặc quyền truy cập sandbox environment
- Đã cài đặt: Terraform >= 1.5, Terragrunt >= 0.77, AWS CLI v2, Git

---

## TUẦN 1: NỀN TẢNG — Terraform, Terragrunt & AWS Fundamentals

### Ngày 1: Terraform cơ bản

**Lý thuyết (2h)**
- Infrastructure as Code là gì và tại sao cần IaC
- Terraform core concepts: Provider, Resource, Data Source, Variable, Output
- Terraform workflow: `init` → `plan` → `apply` → `destroy`
- State file: vai trò, cấu trúc, tại sao không commit vào Git

**Thực hành (2h)**
- Cài đặt Terraform, cấu hình AWS CLI
- Viết module đầu tiên: tạo S3 bucket với encryption

```hcl
# main.tf
provider "aws" {
  region = "ap-southeast-1"
}

resource "aws_s3_bucket" "training" {
  bucket = "training-${var.name}-bucket"
  tags   = var.tags
}

resource "aws_s3_bucket_server_side_encryption_configuration" "training" {
  bucket = aws_s3_bucket.training.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
    }
  }
}
```

- Chạy `terraform init`, `plan`, `apply`, `destroy`
- Quan sát state file, hiểu cấu trúc JSON bên trong

**Bài kiểm tra:** Tự viết module tạo DynamoDB table với hash key và tags

---

### Ngày 2: Terraform nâng cao — Modules & State Management

**Lý thuyết (2h)**
- Terraform modules: root module vs child module
- Module structure: `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`
- Remote state: S3 backend + DynamoDB locking
- `terraform_remote_state` data source để đọc output từ module khác
- Terraform expressions: `try()`, `merge()`, `lookup()`, conditional expressions

**Thực hành (2h)**
- Tạo module VPC đơn giản (VPC + 2 subnets + Internet Gateway)
- Cấu hình S3 backend cho remote state
- Tạo module EC2 đọc VPC output qua `terraform_remote_state`

**Liên kết project:** Mở và đọc hiểu cấu trúc `catalogs/modules/vpc/`

```
catalogs/modules/vpc/
├── main.tf          # VPC resources
├── variables.tf     # Input: cidr, subnets, tags...
├── outputs.tf       # Output: vpc_id, subnet_ids...
├── versions.tf      # Provider constraints
└── locals.tf        # Computed values
```

**Bài kiểm tra:** Viết module KMS key, export `key_arn` qua output

---

### Ngày 3: Giới thiệu Terragrunt — DRY Infrastructure

**Lý thuyết (2h)**
- Terragrunt là gì: thin wrapper cho Terraform
- Vấn đề Terragrunt giải quyết: code duplication, remote state boilerplate, dependency management
- `terragrunt.hcl` cơ bản: `terraform {}`, `inputs {}`, `include {}`
- `find_in_parent_folders()` — cơ chế kế thừa cấu hình
- `read_terragrunt_config()` — đọc biến từ file khác

**Thực hành (2h)**
- Chuyển đổi Terraform module sang Terragrunt
- Tạo cấu trúc thư mục đơn giản:

```
training/
├── root.hcl              # Provider + remote state
├── dev/
│   ├── env.hcl           # Environment variables
│   └── vpc/
│       └── terragrunt.hcl
└── sit/
    ├── env.hcl
    └── vpc/
        └── terragrunt.hcl
```

**Liên kết project:** Đọc và phân tích `terragrunt-multi-tenant/root.hcl`

```hcl
# Hiểu cách root.hcl tự động load biến theo hierarchy
locals {
  account_vars     = read_terragrunt_config(find_in_parent_folders("account.hcl"))
  region_vars      = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
}
```

**Bài kiểm tra:** Tạo 2 environments (dev, sit) dùng chung 1 VPC module qua Terragrunt

---

### Ngày 4: Terragrunt Dependencies & run-all

**Lý thuyết (2h)**
- `dependency {}` block: khai báo phụ thuộc giữa modules
- `mock_outputs`: giá trị giả cho `validate` và `plan` khi dependency chưa apply
- `run-all plan/apply/destroy`: chạy nhiều modules theo dependency order
- Dependency graph: Terragrunt tự resolve thứ tự

**Thực hành (2h)**
- Tạo dependency chain: VPC → Security Group → EC2
- Sử dụng `mock_outputs` cho mỗi dependency
- Chạy `terragrunt run-all plan` và quan sát execution order

**Liên kết project:** Phân tích dependency trong `catalogs/units/eks-cluster/terragrunt.hcl`

```hcl
# EKS phụ thuộc vào VPC và KMS
dependency "vpc" {
  config_path = values.vpc_config_path
  mock_outputs = {
    private_subnets = ["abc"]
    vpc_id          = "abc"
  }
}

dependency "kms" {
  config_path = values.kms_config_path
  mock_outputs = {
    key_arn = "arn:aws:kms:..."
  }
}
```

**Bài kiểm tra:** Vẽ dependency graph cho nonprod/global stack

---

### Ngày 5: Terragrunt Catalogs — Modules, Units, Stacks

**Lý thuyết (3h)**
- Catalogs pattern: tại sao cần 3 lớp (Module → Unit → Stack)
- Module: Terraform thuần, không biết gì về Terragrunt
- Unit: Terragrunt wrapper — include root, khai báo dependency, map values → inputs
- Stack: `terragrunt.stack.hcl` — tổ hợp units cho một môi trường
- `values` keyword: cách stack truyền giá trị xuống unit

**Thực hành (2h)**
- Đọc và trace luồng dữ liệu end-to-end:

```
Stack (terragrunt.stack.hcl)
  └── unit "vpc" { values = { cidr = "10.0.0.0/16" } }
        └── Unit (catalogs/units/vpc/terragrunt.hcl)
              └── inputs = { cidr = values.cidr }
                    └── Module (catalogs/modules/vpc/)
                          └── variable "cidr" {}
```

- So sánh 3 unit files: `vpc`, `kms`, `s3` — nhận diện pattern chung

**Liên kết project:** Đọc `terragrunt-multi-tenant/nonprod/ap-southeast-1/global/terragrunt.stack.hcl`

**Bài kiểm tra:** Giải thích bằng lời luồng dữ liệu từ stack → unit → module cho VPC resource

---

## TUẦN 2: AWS NETWORKING & COMPUTE

### Ngày 6: VPC — Nền tảng networking

**Lý thuyết (2h)**
- VPC concepts: CIDR, Subnets (public/private/database), Route Tables
- NAT Gateway: single vs multi-AZ, cost implications
- Internet Gateway, VPN Gateway
- Subnet sizing: cách tính IP available, planning cho growth
- VPC trong project: shared VPC cho nhiều environments

**Thực hành (2h)**
- Phân tích VPC configuration trong project:

```hcl
# nonprod/global stack
unit "vpc" {
  values = {
    cidr            = "10.0.0.0/16"
    azs             = ["ap-southeast-1a", "ap-southeast-1b", "ap-southeast-1c"]
    private_subnets = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24",
                       "10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24"]
    public_subnets  = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
    database_subnets = ["10.0.201.0/24", "10.0.202.0/24", "10.0.203.0/24"]
    single_nat_gateway = true  # Cost optimization cho nonprod
  }
}
```

- Vẽ sơ đồ mạng từ cấu hình trên
- Giải thích tại sao có 6 private subnets (3 cho workload + 3 cho Karpenter)
- Tính tổng số IP available cho mỗi loại subnet

**Bài kiểm tra:** Thiết kế VPC cho production với multi-AZ NAT Gateway

---

### Ngày 7: Security Groups & KMS

**Lý thuyết (2h)**
- Security Groups: stateful firewall, ingress/egress rules
- Security Group patterns: per-service vs shared
- KMS: Customer Managed Keys, key rotation, key policies
- Encryption at rest: S3, EBS, RDS, ElastiCache

**Thực hành (2h)**
- Đọc KMS unit và hiểu key policy:

```hcl
# catalogs/units/kms/terragrunt.hcl
# Key policy cho phép:
# 1. Root account full access
# 2. AutoScaling service role encrypt/decrypt
# 3. CloudWatch Logs service encrypt
```

- Phân tích Security Group patterns trong project:
  - `catalogs/units/sg/share/` — shared SG cho EKS nodes
  - `catalogs/units/sg/rds/` — dedicated SG cho RDS
- Trace cách KMS key được sử dụng: EKS (EBS encryption) → RDS → ElastiCache → ECR

**Bài kiểm tra:** Viết KMS key policy cho phép EKS service role và RDS service sử dụng

---

### Ngày 8: EKS Cluster — Kubernetes trên AWS

**Lý thuyết (3h)**
- EKS architecture: Control Plane (managed) + Data Plane (node groups)
- Node types: Managed Node Groups vs Self-Managed vs Fargate
- Bottlerocket OS: tại sao chọn thay vì Amazon Linux
- EKS Addons: kube-proxy, CoreDNS, VPC-CNI, EBS CSI, EFS CSI
- Access management: aws-auth ConfigMap vs Access Entries
- Karpenter: auto-scaling thay thế Cluster Autoscaler

**Thực hành (2h)**
- Phân tích EKS cluster configuration:

```hcl
# catalogs/units/eks-cluster/terragrunt.hcl
inputs = {
  cluster_version = "1.33"
  
  # Bottlerocket với custom bootstrap
  eks_managed_node_group_defaults = {
    ami_type = "BOTTLEROCKET_x86_64"
    platform = "bottlerocket"
    capacity_type = "SPOT"  # Cost optimization
    instance_types = ["c5a.xlarge", "c6i.xlarge", "m5.xlarge"]
  }
  
  # Infra node group cho system workloads
  eks_managed_node_groups = {
    infra-node = {
      desired_size = 1
      min_size = 0
      max_size = 2
      taints = {
        dedicated = {
          key    = "CriticalAddonsOnly"
          effect = "NO_SCHEDULE"
        }
      }
      labels = { type = "infra" }
    }
  }
  
  # Karpenter node group cho application workloads
  karpenter_node_group = {
    karpenter = { create = true }
  }
}
```

- Giải thích node strategy: infra nodes (tainted) + Karpenter (application scaling)
- Hiểu EBS encryption qua KMS dependency
- Phân tích access_entries vs aws_auth_roles

**Bài kiểm tra:** Giải thích tại sao infra-node có taint `CriticalAddonsOnly` và ảnh hưởng đến pod scheduling

---

### Ngày 9: EKS Addons — Kubernetes Ecosystem

**Lý thuyết (3h)**
- ArgoCD: GitOps deployment, Application Sets
- AWS Load Balancer Controller: ALB Ingress, NLB
- External Secrets Operator: sync AWS Secrets Manager → K8s Secrets
- Karpenter: NodePool, EC2NodeClass, consolidation
- Cilium: eBPF-based CNI (thay thế VPC-CNI)
- Crossplane: Infrastructure provisioning từ Kubernetes
- Metrics Server: HPA/VPA resource metrics

**Thực hành (2h)**
- Phân tích EKS addons unit — đây là unit phức tạp nhất trong project:

```hcl
# catalogs/units/eks-addons/terragrunt.hcl
# Dependencies: EKS cluster + KMS + VPC
# Cài đặt: ArgoCD, Cilium, AWS LB Controller, External Secrets,
#           Karpenter, Crossplane, Metrics Server, Node Termination Handler

# ArgoCD Helm values analysis:
# - Controller: 1 replica
# - Server: autoscaling 1-4 replicas
# - Redis HA: disabled (nonprod)
# - Ingress: ALB with HTTPS
# - Timezone: Asia/Ho_Chi_Minh
```

- Trace ArgoCD ingress flow: Route53 → NLB → ALB (via Ingress) → ArgoCD Server
- Hiểu Karpenter configuration: node IAM role, subnet discovery, KMS encryption

**Bài kiểm tra:** Vẽ sơ đồ traffic flow từ internet đến ArgoCD UI

---

### Ngày 10: Load Balancers — ALB & NLB

**Lý thuyết (2h)**
- ALB vs NLB: Layer 7 vs Layer 4, use cases
- ALB Ingress Controller: annotation-based configuration
- NLB → ALB chaining: tại sao cần pattern này
- Target types: instance, ip, alb
- Access logs: S3 bucket configuration

**Thực hành (2h)**
- Phân tích NLB configuration trong project:

```hcl
# catalogs/units/nlb/terragrunt.hcl
# NLB → ALB pattern cho ArgoCD
inputs = {
  load_balancer_type = "network"
  http_tcp_listeners = {
    "https-443" = {
      port             = 443
      protocol         = "TCP"
      target_group_key = "nlb-to-alb"
    }
  }
  target_groups = {
    "nlb-to-alb" = {
      backend_protocol = "TCP"
      backend_port     = 443
      target_type      = "alb"  # NLB forwards to ALB
    }
  }
}
```

- So sánh ALB unit (`catalogs/units/alb/`) — HTTPS listener + HTTP redirect
- Hiểu Security Group rules cho NLB

**Bài kiểm tra:** Giải thích khi nào dùng NLB→ALB chain vs ALB trực tiếp

---

## TUẦN 3: DATA SERVICES & MESSAGING

### Ngày 11: RDS — Relational Database Service

**Lý thuyết (2h)**
- RDS PostgreSQL: instance classes, storage types (gp3, io1)
- Multi-AZ: standby replica, automatic failover
- Backup: automated backups, retention period, snapshot
- Encryption: KMS at rest, SSL in transit
- Password management: AWS Secrets Manager integration
- Performance Insights, CloudWatch Logs

**Thực hành (2h)**
- Phân tích RDS unit configuration:

```hcl
# catalogs/units/rds/terragrunt.hcl
# Dependencies: KMS (encryption) + VPC (subnet group)
inputs = {
  engine         = "postgres"
  engine_version = "17.5"
  instance_class = "db.t4g.medium"
  
  # AWS-managed password (no manual password handling)
  manage_master_user_password = true
  manage_master_user_password_rotation = false
  
  # Security
  storage_encrypted = true
  kms_key_id       = dependency.kms.outputs.key_arn
  
  # Network
  db_subnet_group_name = dependency.vpc.outputs.database_subnet_group_name
  publicly_accessible  = false
  
  # Auto-created Security Group
  create_db_security_group = true
}
```

- Hiểu tại sao dùng `database_subnets` riêng (isolated subnet group)
- Trace password flow: RDS → Secrets Manager → External Secrets → K8s Secret
- Phân tích backup strategy: retention 7 days, skip final snapshot (nonprod)

**Bài kiểm tra:** Thiết kế RDS configuration cho production (Multi-AZ, Performance Insights, longer retention)

---

### Ngày 12: ElastiCache Redis & DynamoDB

**Lý thuyết (2h)**
- ElastiCache Redis: cluster mode, replication groups
- Redis use cases: caching, session store, pub/sub
- DynamoDB: partition key, sort key, GSI, billing modes
- DynamoDB PAY_PER_REQUEST vs PROVISIONED

**Thực hành (2h)**
- Phân tích Redis unit:

```hcl
# catalogs/units/redis/terragrunt.hcl
# Dependencies: KMS + VPC + EKS (SG) + RDS-SG
inputs = {
  engine_version = "7.1"
  node_type      = "cache.t4g.small"
  
  # Single node cho nonprod (cost optimization)
  num_node_groups            = 1
  replicas_per_node_group    = 1
  automatic_failover_enabled = false
  
  # Reuse database subnet group từ VPC
  subnet_group_name = dependency.vpc.outputs.database_subnet_group_name
  
  # Security: cho phép từ EKS nodes và RDS SG
  security_group_id = [
    dependency.rds-sg.outputs.security_group_id,
    dependency.eks.outputs.node_security_group_id,
  ]
}
```

- Phân tích DynamoDB unit — multi-table support:

```hcl
# catalogs/units/dynamodb/terragrunt.hcl
# Hỗ trợ cả single table (legacy) và multiple tables
inputs = {
  dynamodb_tables = try(values.dynamodb_tables, {})  # New multi-table
  table_name      = try(values.table_name, "")       # Legacy single table
  billing_mode    = try(values.billing_mode, "PAY_PER_REQUEST")
}
```

**Bài kiểm tra:** So sánh Redis configuration cho nonprod vs production (cluster mode, Multi-AZ, replicas)

---

### Ngày 13: SNS & SQS — Event-Driven Architecture

**Lý thuyết (2h)**
- SNS: pub/sub messaging, topics, subscriptions
- SQS: message queues, visibility timeout, dead letter queues
- SNS → SQS fan-out pattern
- Message flow: Producer → SNS Topic → SQS Queue → Consumer
- IAM policies: SNS publish to SQS, SQS allow from SNS

**Thực hành (3h)**
- Phân tích SNS/SQS pattern trong project (dev stack):

```
Ví dụ: Purchase Request flow
┌──────────┐     ┌─────────────────────────┐     ┌──────────────────────────────────┐
│ Producer │────►│ purchase-request-topic  │────►│ purchase-request-sub-to-bpm     │
└──────────┘     └─────────────────────────┘     └──────────────────────────────────┘

Ví dụ: Order Stage Update fan-out
┌──────────┐     ┌──────────────────────────┐     ┌─────────────────────────────────────┐
│ Producer │────►│ order-stage-update-topic │──┬─►│ order-stage-update-sub-to-garage   │
└──────────┘     └──────────────────────────┘  ├─►│ order-stage-update-sub-to-bpm      │
                                                └─►│ order-stage-update-sub-to-vendor   │
```

- Đọc SQS unit — hiểu `allow_sns_topics` auto-generate IAM policy
- Đọc SNS unit — hiểu `allow_sqs_queues` và subscription configuration
- Dependency: SNS unit phụ thuộc SQS unit (`sqs_config_path`)

**Bài kiểm tra:** Thiết kế SNS/SQS topology cho một business flow mới (vẽ diagram + viết config)

---

### Ngày 14: MSK (Kafka) & S3

**Lý thuyết (2h)**
- Amazon MSK: managed Kafka, broker types, storage
- MSK vs SNS/SQS: khi nào dùng Kafka vs message queue
- S3: bucket policies, encryption, lifecycle rules, versioning
- S3 access patterns: public access block, ACL, bucket policy

**Thực hành (2h)**
- Phân tích MSK unit — multi-cluster support:

```hcl
# catalogs/units/msk/terragrunt.hcl
# Hỗ trợ multiple Kafka clusters
inputs = {
  msk_clusters = {
    "cluster" = {
      kafka_version          = "3.9.x"
      number_of_broker_nodes = 2
      instance_type          = "kafka.t3.small"  # Dev sizing
      ebs_volume_size        = 100
      client_authentication = {
        sasl_scram_enabled      = true
        unauthenticated_enabled = false
      }
    }
  }
}
```

- Phân tích S3 unit — multi-bucket support, KMS encryption, lifecycle rules
- Hiểu S3 trong context: ECR image storage, ALB/NLB access logs, Terraform state

**Bài kiểm tra:** Thiết kế S3 bucket cho application logs với lifecycle (30 ngày → Glacier → 90 ngày delete)

---

### Ngày 15: ECR, CloudFront & Cognito

**Lý thuyết (2h)**
- ECR: container registry, lifecycle policies, cross-account access
- CloudFront: CDN, origins (S3, custom), cache behaviors
- Cognito: User Pools, App Clients, Lambda triggers

**Thực hành (2h)**
- Phân tích ECR unit — cross-account image sharing:

```hcl
# ECR nằm ở DevOps account, nonprod account pull images
inputs = {
  image_tag_mutability = "IMMUTABLE"  # Security best practice
  max_image_count      = 50           # Lifecycle policy
  
  # Cross-account access
  iam_principal_read_write_access = [
    "arn:aws:iam::<nonprod_account_id>:root"
  ]
  
  # Repository naming: <domain>/<env>/<service>
  image_names = [
    "iam/dev/sec-iam-service",
    "oca/dev/agg-sso-graph",
    "bpm/dev/cp-bpm-workflow-m",
    ...
  ]
}
```

- Phân tích CloudFront unit — S3 origin, custom origin, SSL, cache policies
- Phân tích Cognito unit — Lambda triggers, VPC integration

**Bài kiểm tra:** Thêm 3 ECR repositories mới cho một microservice team

---

## TUẦN 4: MULTI-TENANT ARCHITECTURE & THỰC HÀNH

### Ngày 16: Multi-Account Strategy

**Lý thuyết (2h)**
- AWS multi-account strategy: tại sao tách account
- Account types trong project: DevOps (shared services) vs NonProd (workloads)
- Cross-account access: IAM assume role
- Shared resources vs environment-specific resources
- Cost allocation: per-account billing

**Thực hành (2h)**
- So sánh 2 account configurations:

```hcl
# devops/account.hcl
locals {
  account_name = "acjsc"
  assume_role  = "arn:aws:iam::<id>:role/terraform-execute-role"
}

# nonprod/account.hcl
locals {
  account_name = "swohn-dev"
  assume_role  = "arn:aws:iam::<id>:role/terraform-execution-role"
}
```

- Trace cross-account flow: DevOps ECR → NonProd EKS pull images
- Hiểu remote state isolation: mỗi account có S3 bucket riêng

**Bài kiểm tra:** Thiết kế account strategy cho production (thêm prod account)

---

### Ngày 17: Variable Hierarchy & Environment Management

**Lý thuyết (2h)**
- Terragrunt variable hierarchy: root.hcl → account.hcl → region.hcl → env.hcl
- `find_in_parent_folders()`: cơ chế tìm kiếm file theo thư mục cha
- `read_terragrunt_config()`: đọc và parse HCL file
- `inputs = merge()`: cách biến được merge và override
- Global vs environment-specific stacks

**Thực hành (2h)**
- Trace biến từ root đến module:

```
root.hcl
  inputs = merge(
    account_vars.locals,    # account_name, aws_account_id
    region_vars.locals,     # aws_region
    environment_vars.locals # master_prefix, project, tags
  )
```

- So sánh global stack vs dev stack:
  - `global/terragrunt.stack.hcl` → VPC, KMS, EKS clusters (shared)
  - `dev/terragrunt.stack.hcl` → DynamoDB, SNS, SQS (env-specific)

- Hiểu naming pattern (`swohn` là prefix công ty):
  - Global: `nonprod-swohn-vpc` (không có sub_env)
  - Dev: `nonprod-dev-swohn-rds` (có sub_env)

**Bài kiểm tra:** Tạo file `env.hcl` và `account.hcl` cho production account mới

---

### Ngày 18: Hands-on Lab 1 — Thêm Module mới (Route53)

**Thực hành trọn ngày (4h)**

Bài tập: Thêm Route53 hosted zone cho một domain mới

1. Kiểm tra module có sẵn: `catalogs/modules/route53/`
2. Kiểm tra unit có sẵn: `catalogs/units/route53/`
3. Thêm unit vào global stack:

```hcl
# "swohn" là prefix công ty, source trỏ đến Bitbucket workspace công ty
unit "route53" {
  path   = "${local.env.master_prefix}-swohn-route53"
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/route53"
  values = {
    # Cấu hình domain mới
    zone_name = "example.com"
    records   = [...]
    tags      = local.env.tags
  }
}
```

4. Chạy `terragrunt validate` (dùng mock_outputs)
5. Review plan output

**Checklist hoàn thành:**
- [ ] Hiểu module Route53 inputs/outputs
- [ ] Unit khai báo đúng dependency (nếu có)
- [ ] Stack unit path đúng naming convention
- [ ] `terragrunt validate` pass

---

### Ngày 19: Hands-on Lab 2 — Tạo Module mới từ đầu

**Thực hành trọn ngày (4h)**

Bài tập: Tạo module AWS WAF cho CloudFront

1. Tạo Terraform module `catalogs/modules/waf/`:

```
catalogs/modules/waf/
├── main.tf          # aws_wafv2_web_acl resource
├── variables.tf     # name, rules, scope (CLOUDFRONT/REGIONAL)
├── outputs.tf       # web_acl_arn, web_acl_id
└── versions.tf
```

2. Tạo Terragrunt unit `catalogs/units/waf/terragrunt.hcl`:
   - Include root.hcl
   - Source trỏ Git URL
   - Map values → inputs

3. Thêm vào stack, kết nối với CloudFront unit qua dependency

4. Validate toàn bộ

**Tiêu chí đánh giá:**
- Module có đầy đủ variables với description
- Unit có mock_outputs cho dependencies
- Naming convention đúng
- Code clean, có comments

---

### Ngày 20: Hands-on Lab 3 — Tạo Environment mới

**Thực hành trọn ngày (4h)**

Bài tập: Tạo môi trường staging hoàn chỉnh

1. Tạo thư mục `nonprod/ap-southeast-1/staging/`
2. Tạo `terragrunt.stack.hcl` với các units:
   - SQS queues (copy từ dev, đổi prefix)
   - SNS topics
   - DynamoDB tables
3. Đảm bảo reference đúng global resources (VPC, KMS, EKS)
4. Validate toàn bộ stack

```
nonprod/ap-southeast-1/
├── global/                    # Shared resources (đã có)
├── dev/                       # Dev environment (đã có)
├── sit/                       # SIT environment (đã có)
├── uat/                       # UAT environment (đã có)
└── staging/                   # ← MỚI
    └── terragrunt.stack.hcl
```

**Tiêu chí đánh giá:**
- Stack file có locals đúng (sub_env = "staging")
- Tất cả unit paths đúng naming convention
- Dependencies trỏ đúng global resources
- Không duplicate resource names với environments khác

---

## TUẦN 5: VẬN HÀNH, BẢO MẬT & BEST PRACTICES

### Ngày 21: Security Best Practices

**Lý thuyết (3h)**
- Encryption everywhere: KMS at rest, TLS in transit
- Least privilege IAM: assume roles, service-linked roles
- Network security: private subnets, Security Groups, NACLs
- Secrets management: AWS Secrets Manager → External Secrets → K8s
- ECR image scanning, immutable tags
- S3 public access block, bucket policies
- EKS security: RBAC, Pod Security Standards, network policies (Cilium)

**Thực hành (2h)**
- Security audit checklist cho project:

```
✅ KMS encryption cho: EBS, RDS, ElastiCache, ECR, S3
✅ RDS: publicly_accessible = false
✅ RDS: manage_master_user_password = true (AWS-managed)
✅ S3: block_public_acls = true, block_public_policy = true
✅ ECR: image_tag_mutability = "IMMUTABLE"
✅ ECR: scan_images_on_push = true
✅ EKS: cluster_endpoint_private_access = true
✅ EKS: Bottlerocket OS (minimal attack surface)
✅ EKS: lockdown = "integrity" (kernel lockdown)
✅ EKS: admin host container disabled
⚠️ RDS SG: cidr_blocks = ["0.0.0.0/0"] → nên restrict
⚠️ NLB: allow-all-inbound → nên restrict cho production
```

- Đề xuất cải thiện security cho production environment

**Bài kiểm tra:** Viết security review report cho nonprod stack

---

### Ngày 22: Cost Optimization

**Lý thuyết (2h)**
- AWS cost drivers: compute, storage, data transfer, NAT Gateway
- EKS cost optimization: Spot instances, Karpenter consolidation, right-sizing
- RDS: instance sizing, reserved instances
- NAT Gateway: single vs multi-AZ trade-off
- S3: lifecycle policies, storage classes
- Monitoring costs: CloudWatch, Performance Insights

**Thực hành (2h)**
- Phân tích cost decisions trong project:

```
NonProd cost optimizations:
├── VPC: single_nat_gateway = true (save ~$90/month per extra NAT)
├── EKS: capacity_type = "SPOT" (save 60-90% compute)
├── EKS: Karpenter consolidation (auto right-sizing)
├── RDS: db.t4g.medium (burstable, cost-effective)
├── Redis: cache.t4g.small, single node (no replication)
├── MSK: kafka.t3.small, 2 brokers (minimum)
├── DynamoDB: PAY_PER_REQUEST (no idle cost)
├── CloudWatch: minimal logging enabled
└── Performance Insights: disabled
```

- Tính estimated monthly cost cho nonprod stack
- So sánh với production sizing recommendations

**Bài kiểm tra:** Lập bảng so sánh cost nonprod vs production cho mỗi service

---

### Ngày 23: Troubleshooting & Operations

**Lý thuyết (2h)**
- Terraform state issues: state lock, state drift, import
- Terragrunt common errors: dependency not found, source not accessible
- EKS troubleshooting: node not joining, pod scheduling failures
- RDS: connection issues, storage full, failover
- Rollback strategies: `terraform state rm`, `terraform import`

**Thực hành (2h)**
- Xử lý các tình huống thực tế:

**Tình huống 1: State lock bị kẹt**
```bash
# Kiểm tra lock
aws dynamodb scan --table-name <lock-table> --filter-expression "attribute_exists(LockID)"

# Force unlock
terragrunt force-unlock <LOCK_ID>
```

**Tình huống 2: Module source không tải được**
```bash
# Kiểm tra Git access (Bitbucket workspace công ty)
git ls-remote https://github.com/softwareOneHN/terragrunt-catalogs.git

# Clear Terragrunt cache
rm -rf ~/.terragrunt-cache
terragrunt run-all init
```

**Tình huống 3: Dependency output thay đổi**
```bash
# Refresh state của dependency trước ("swohn" là prefix công ty)
cd nonprod-swohn-vpc
terragrunt refresh

# Sau đó plan lại module phụ thuộc
cd ../nonprod-swohn-eks-cluster
terragrunt plan
```

**Tình huống 4: Resource bị drift (thay đổi ngoài Terraform)**
```bash
# Detect drift
terragrunt plan  # Sẽ hiển thị changes

# Option 1: Apply lại để sync
terragrunt apply

# Option 2: Import state hiện tại
terraform import aws_instance.example i-1234567890abcdef0
```

**Bài kiểm tra:** Xử lý 3 tình huống troubleshooting (được cung cấp scenario)

---

### Ngày 24: CI/CD cho Infrastructure

**Lý thuyết (2h)**
- GitOps workflow cho infrastructure: PR → Review → Plan → Approve → Apply
- Pipeline stages: validate → plan → manual approval → apply
- Branch strategy: feature branch → PR → main
- Drift detection: scheduled plan
- Blast radius: limit changes per PR

**Thực hành (2h)**
- Thiết kế CI/CD pipeline cho project:

```yaml
# Ví dụ Bitbucket Pipeline (Bitbucket workspace công ty: https://github.com/softwareOneHN/)
pipelines:
  pull-requests:
    '**':
      - step:
          name: Validate
          script:
            - terragrunt run-all validate
      - step:
          name: Plan
          script:
            - terragrunt run-all plan --terragrunt-out-dir /tmp/plans
          artifacts:
            - /tmp/plans/**

  branches:
    main:
      - step:
          name: Plan
          script:
            - terragrunt run-all plan --terragrunt-out-dir /tmp/plans
          artifacts:
            - /tmp/plans/**
      - step:
          name: Apply
          trigger: manual
          script:
            - terragrunt run-all apply --terragrunt-out-dir /tmp/plans
```

- Thiết kế approval workflow
- Cấu hình notifications (Slack/Teams) cho plan results

**Bài kiểm tra:** Viết pipeline definition cho một environment cụ thể

---

### Ngày 25: Tổng kết & Đánh giá cuối khóa

**Phần 1: Bài kiểm tra lý thuyết (1h)**

20 câu hỏi trắc nghiệm + tự luận:

1. Giải thích sự khác biệt giữa Module, Unit, và Stack trong Catalogs pattern
2. Tại sao cần `mock_outputs` trong dependency block?
3. Vẽ dependency graph cho nonprod/global stack
4. Giải thích luồng dữ liệu: stack values → unit inputs → module variables
5. So sánh Karpenter vs Cluster Autoscaler
6. Khi nào dùng SNS/SQS vs MSK (Kafka)?
7. Giải thích cross-account ECR access flow
8. Tại sao chọn Bottlerocket thay vì Amazon Linux cho EKS nodes?
9. Liệt kê 5 security best practices được áp dụng trong project
10. Giải thích remote state strategy (S3 + DynamoDB)

**Phần 2: Bài tập thực hành cuối khóa (3h)**

Đề bài: Thêm một microservice stack hoàn chỉnh cho team mới

Yêu cầu:
1. Tạo Terraform module mới cho AWS SES (Simple Email Service)
2. Tạo Terragrunt unit tương ứng
3. Tạo environment stack cho team mới bao gồm:
   - SES (module mới)
   - DynamoDB (1 table)
   - SQS (2 queues)
   - SNS (1 topic với fan-out đến 2 SQS queues)
   - S3 (1 bucket cho email templates)
4. Đảm bảo:
   - Đúng naming convention
   - Dependencies khai báo đúng
   - Security best practices (encryption, least privilege)
   - `terragrunt validate` pass

**Tiêu chí đánh giá:**

| Tiêu chí | Điểm |
|----------|------|
| Module structure đúng chuẩn | 15 |
| Unit configuration chính xác | 15 |
| Stack composition hợp lý | 20 |
| Naming convention nhất quán | 10 |
| Dependencies đúng và đủ | 15 |
| Security best practices | 15 |
| Code quality & comments | 10 |
| **Tổng** | **100** |

Đạt: >= 70 điểm

---

## PHỤ LỤC

### A. Tài liệu tham khảo

| Chủ đề | Link |
|--------|------|
| Terraform Documentation | https://developer.hashicorp.com/terraform/docs |
| Terragrunt Documentation | https://terragrunt.gruntwork.io/docs/ |
| Terragrunt Catalogs | https://terragrunt.gruntwork.io/docs/features/catalog/ |
| Terragrunt Stacks | https://terragrunt.gruntwork.io/docs/features/stacks/ |
| AWS EKS Best Practices | https://aws.github.io/aws-eks-best-practices/ |
| Karpenter Documentation | https://karpenter.sh/docs/ |
| ArgoCD Documentation | https://argo-cd.readthedocs.io/ |
| Bottlerocket OS | https://bottlerocket.dev/ |

### B. Cấu trúc project tham chiếu nhanh

```
.
├── catalogs/
│   ├── modules/                    # Terraform modules
│   │   ├── cloudfront/
│   │   ├── cognito/
│   │   ├── dynamodb/
│   │   ├── ecr/
│   │   ├── eks/
│   │   ├── eks-addons/
│   │   ├── eks-role-services/
│   │   ├── elasticache/
│   │   ├── elb/
│   │   ├── kms/
│   │   ├── lambda/
│   │   ├── msk/
│   │   ├── openvpn-ec2/
│   │   ├── rds/
│   │   ├── rds-aurora/
│   │   ├── route53/
│   │   ├── s3/
│   │   ├── security-groups/
│   │   ├── sns/
│   │   ├── sqs/
│   │   └── vpc/
│   └── units/                      # Terragrunt units
│       ├── alb/
│       ├── cloudfront/
│       ├── cognito/
│       ├── dynamodb/
│       ├── ecr/
│       ├── eks-addons/
│       ├── eks-cluster/
│       ├── kms/
│       ├── lambda/
│       ├── msk/
│       ├── nlb/
│       ├── openvpn-ec2/
│       ├── rds/
│       ├── rds-aurora/
│       ├── redis/
│       ├── route53/
│       ├── s3/
│       ├── sg/ (share/, rds/)
│       ├── sns/
│       ├── sqs/
│       └── vpc/
├── terragrunt-multi-tenant/
│   ├── root.hcl                    # Provider + Remote State
│   ├── region/
│   │   └── ap-southeast-1.hcl     # Region config
│   ├── devops/                     # DevOps account
│   │   ├── account.hcl
│   │   └── ap-southeast-1/
│   │       ├── env.hcl
│   │       ├── region.hcl
│   │       ├── Infra-testing/
│   │       │   └── terragrunt.stack.hcl
│   │       └── nonprod/
│   │           └── terragrunt.stack.hcl
│   └── nonprod/                    # NonProd account
│       ├── account.hcl
│       └── ap-southeast-1/
│           ├── env.hcl
│           ├── region.hcl
│           ├── global/             # Shared resources
│           │   └── terragrunt.stack.hcl
│           ├── dev/
│           │   └── terragrunt.stack.hcl
│           ├── sit/
│           │   └── terragrunt.stack.hcl
│           └── uat/
│               └── terragrunt.stack.hcl
└── _docs/                          # Tài liệu
```

### C. Glossary

| Thuật ngữ | Giải thích |
|-----------|------------|
| IaC | Infrastructure as Code — quản lý hạ tầng bằng code |
| HCL | HashiCorp Configuration Language — ngôn ngữ cấu hình của Terraform |
| Module | Terraform module — tập hợp resources có thể tái sử dụng |
| Unit | Terragrunt unit — wrapper cấu hình cho một module |
| Stack | Tổ hợp nhiều units triển khai cùng nhau |
| Catalog | Thư viện modules và units tái sử dụng |
| Remote State | Terraform state lưu trữ trên S3 (không local) |
| Dependency | Quan hệ phụ thuộc giữa các modules/units |
| Mock Outputs | Giá trị giả cho dependency khi chưa apply |
| Assume Role | IAM mechanism cho cross-account access |
| GitOps | Quản lý deployment qua Git repository |
| Karpenter | Kubernetes node auto-provisioner |
| ArgoCD | GitOps continuous delivery tool cho Kubernetes |
| Cilium | eBPF-based networking và security cho Kubernetes |
| Crossplane | Kubernetes-native infrastructure provisioning |

### D. Lịch trình tóm tắt

| Tuần | Chủ đề | Ngày |
|------|--------|------|
| 1 | Nền tảng Terraform & Terragrunt | 1-5 |
| 2 | AWS Networking & Compute (VPC, EKS, LB) | 6-10 |
| 3 | Data Services & Messaging (RDS, Redis, SNS/SQS, MSK) | 11-15 |
| 4 | Multi-Tenant Architecture & Hands-on Labs | 16-20 |
| 5 | Vận hành, Bảo mật & Đánh giá cuối khóa | 21-25 |
