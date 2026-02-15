# Kiến trúc tổng quan

## Thông tin chung

- `swohn` là prefix viết tắt của công ty, xuất hiện trong tên resources (ví dụ: `nonprod-swohn-vpc`)
- Source code Terraform/Terragrunt được lưu tại Bitbucket công ty: `https://github.com/softwareOneHN/`
- Modules và units được pull từ repository: `https://github.com/softwareOneHN/terragrunt-catalogs.git`

## Mô hình Catalogs

Dự án áp dụng Terragrunt Catalogs pattern, chia infrastructure code thành 3 lớp rõ ràng:

```
┌─────────────────────────────────────────────────────┐
│                    STACKS                            │
│  terragrunt-multi-tenant/<account>/<region>/<env>/   │
│  terragrunt.stack.hcl                                │
│  → Tổ hợp units cho một môi trường cụ thể           │
├─────────────────────────────────────────────────────┤
│                    UNITS                             │
│  catalogs/units/<service>/terragrunt.hcl             │
│  → Wrapper: dependency, input mapping, root include  │
├─────────────────────────────────────────────────────┤
│                    MODULES                           │
│  catalogs/modules/<service>/*.tf                     │
│  → Terraform modules thuần (resources, variables)    │
└─────────────────────────────────────────────────────┘
```

### Modules (`catalogs/modules/`)

Terraform modules tiêu chuẩn, mỗi module chứa:
- `main.tf` - Resource definitions
- `variables.tf` - Input variables
- `outputs.tf` - Output values
- `versions.tf` - Provider version constraints
- `locals.tf` - Local values (nếu cần)

Modules không chứa bất kỳ cấu hình Terragrunt nào. Chúng có thể được sử dụng độc lập với Terraform thuần.

### Units (`catalogs/units/`)

Mỗi unit là một file `terragrunt.hcl` đóng vai trò:
- Include `root.hcl` để kế thừa provider và remote state
- Khai báo `terraform.source` trỏ đến module tương ứng
- Định nghĩa `dependency` blocks cho cross-module references
- Map `values` (từ stack) sang `inputs` (cho module)

```hcl
# Ví dụ: catalogs/units/eks-cluster/terragrunt.hcl
include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/eks"
}

dependency "vpc" {
  config_path = values.vpc_config_path
  mock_outputs = { ... }
}

inputs = {
  cluster_name = values.cluster_name
  vpc_id       = dependency.vpc.outputs.vpc_id
  ...
}
```

### Stacks (`terragrunt-multi-tenant/`)

File `terragrunt.stack.hcl` tại mỗi môi trường khai báo tập hợp units cần triển khai:

```hcl
unit "vpc" {
  path   = "${local.env.master_prefix}-swohn-vpc"
  source = "git::https://bitbucket.org/.../catalogs/units/vpc"
  values = {
    name            = "nonprod-swohn-vpc"
    cidr            = "10.0.0.0/16"
    private_subnets = ["10.0.1.0/24", ...]
    ...
  }
}

unit "eks-cluster" {
  path   = "${local.env.master_prefix}-swohn-eks-cluster"
  source = "git::https://bitbucket.org/.../catalogs/units/eks-cluster"
  values = {
    cluster_name    = "nonprod-ac"
    vpc_config_path = "../nonprod-swohn-vpc"
    ...
  }
}
```

## Mô hình Multi-Account

```
┌──────────────────┐     ┌──────────────────┐
│   DevOps Account │     │  NonProd Account  │
│                  │     │                   │
│  ┌────────────┐  │     │  ┌─────────────┐ │
│  │ ECR Repos  │  │     │  │ VPC (shared) │ │
│  │ S3 (logs)  │  │     │  │ KMS (shared) │ │
│  │ EKS DevOps │  │     │  │ EKS Clusters │ │
│  │ NLB        │  │     │  │ RDS / Redis  │ │
│  │ KMS        │  │     │  │ SNS / SQS    │ │
│  └────────────┘  │     │  └─────────────┘ │
└──────────────────┘     └──────────────────┘
```

- DevOps Account: Chứa shared services (ECR, CI/CD tooling, ArgoCD DevOps)
- NonProd Account: Chứa workload environments (dev, sit, uat) chia sẻ VPC và KMS chung

## Dependency Graph (ví dụ nonprod/global)

```
VPC ──────┬──► EKS Cluster ──► EKS Addons
          │        ▲
KMS ──────┤        │
          │    Security Groups
          ├──► RDS
          ├──► Redis
          └──► MSK
```

Terragrunt tự động resolve dependency order khi chạy `run-all plan/apply`.

## Remote State

Mỗi unit có state file riêng trên S3, path dựa trên vị trí tương đối:

```
s3://<account>-terraform-state-<id>-<region>/
  └── nonprod-swohn-vpc/terraform.tfstate
  └── nonprod-swohn-kms/terraform.tfstate
  └── nonprod-swohn-eks-cluster/terraform.tfstate
  └── ...
```

DynamoDB table được sử dụng cho state locking, đảm bảo không có concurrent modifications.
