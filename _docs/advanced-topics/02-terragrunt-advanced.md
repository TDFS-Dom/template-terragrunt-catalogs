# Chuyên đề 2: Terragrunt chuyên sâu
## Tuần 7 (5 ngày) — Từ cơ bản đến nâng cao

> `swohn` là prefix công ty. Bitbucket: `https://github.com/softwareOneHN/`

---

### Ngày 31: Terragrunt cơ bản — Ôn tập & Nền tảng

**Lý thuyết (3h)**
- Terragrunt là gì: thin wrapper cho Terraform, giải quyết DRY, remote state, dependency
- Cấu trúc file `terragrunt.hcl`: `terraform {}`, `include {}`, `inputs {}`, `dependency {}`
- `find_in_parent_folders()`: tìm file theo thư mục cha, cơ chế kế thừa cấu hình
- `read_terragrunt_config()`: đọc và parse HCL file từ path khác
- `include` block: single include vs multiple includes
- `locals {}` block: computed values trong Terragrunt
- So sánh Terragrunt vs Terraform Workspaces vs Terraform Cloud

**Thực hành (2h)**
- Phân tích cấu trúc kế thừa trong project:

```
terragrunt-multi-tenant/
├── root.hcl                    # Provider + remote state (top-level)
├── nonprod/
│   ├── account.hcl             # account_name, aws_account_id, assume_role
│   └── ap-southeast-1/
│       ├── region.hcl          # aws_region = "ap-southeast-1"
│       ├── global/
│       │   ├── env.hcl         # master_prefix, project, tags
│       │   └── terragrunt.stack.hcl
│       └── dev/
│           ├── env.hcl
│           └── terragrunt.stack.hcl
```

- Trace cách `find_in_parent_folders()` hoạt động:

```hcl
# catalogs/units/eks-addons/terragrunt.hcl
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars      = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  account_vars     = read_terragrunt_config(find_in_parent_folders("account.hcl"))

  env          = local.environment_vars.locals
  account_id   = local.account_vars.locals.aws_account_id
  assume_role  = local.account_vars.locals.assume_role
}
```

- Phân tích `root.hcl` — cách merge inputs từ nhiều config files:

```hcl
# terragrunt-multi-tenant/root.hcl
inputs = merge(
  local.account_vars.locals,    # account_name, aws_account_id
  local.region_vars.locals,     # aws_region
  local.environment_vars.locals # master_prefix, project, tags
)
```

- Tự tạo cấu trúc Terragrunt đơn giản với 2 environments

**Bài kiểm tra:** Giải thích luồng kế thừa từ root.hcl → account.hcl → region.hcl → env.hcl

---

### Ngày 32: Dependency Management nâng cao

**Lý thuyết (2h)**
- `dependency {}` block: khai báo phụ thuộc giữa modules
- `mock_outputs`: giá trị giả cho `validate` và `plan` khi dependency chưa apply
- `mock_outputs_allowed_terraform_commands`: restrict mock usage
- `mock_outputs_merge_strategy_with_state`: `no_merge` vs `shallow` vs `deep`
- Cross-stack dependencies: reference resources từ stack khác
- Circular dependency detection và resolution
- Dependency types: explicit (`dependency {}`) vs implicit (path reference)

**Thực hành (3h)**
- Phân tích dependency chain phức tạp nhất trong project — EKS Addons:

```
EKS Addons unit có 3 dependencies:
├── dependency "eks"  → cluster_endpoint, cluster_name, oidc_provider_arn,
│                       cluster_certificate_authority_data,
│                       eks_managed_node_groups_autoscaling_group_names,
│                       karpenter_node_groups
├── dependency "kms"  → key_arn
└── dependency "vpc"  → private_subnets, vpc_id
```

- Phân tích mock_outputs strategy cho nested objects:

```hcl
# catalogs/units/eks-addons/terragrunt.hcl
dependency "eks" {
  config_path = values.eks_config_path
  mock_outputs = {
    cluster_endpoint = "https://12345678901"
    cluster_name     = "example"
    oidc_provider_arn = "arn:aws:iam::634470980732:oidc-provider/..."
    cluster_version = "1.33"
    cluster_certificate_authority_data = "TUlJQy9qQ0NBZ..."
    eks_managed_node_groups_autoscaling_group_names = ["example"]
    # Nested object mock — phải match cấu trúc thực tế
    karpenter_node_groups = {
      karpenter = {
        instance_profile_name = "nonprod-shared-service-karpenter-eks-node-group"
      }
    }
  }
}
```

- So sánh mock_outputs đơn giản vs phức tạp:

```hcl
# Mock đơn giản — VPC
dependency "vpc" {
  config_path = values.vpc_config_path
  mock_outputs = {
    private_subnets = ["abc"]
    vpc_id          = "abc"
  }
}

# Mock phức tạp — KMS (phải đúng format ARN)
dependency "kms" {
  config_path = values.kms_config_path
  mock_outputs = {
    key_arn = "arn:aws:kms:ap-southeast-1:904233129339:key/12345678-..."
  }
}
```

- Thiết kế mock_outputs cho module mới có nested outputs

**Bài kiểm tra:** Tạo dependency chain 4 tầng với mock_outputs phức tạp, validate thành công

---

### Ngày 33: Code Generation, Hooks & Extra Arguments

**Lý thuyết (2h)**
- `generate {}` block: tạo files tự động (provider.tf, backend.tf)
- `before_hook` / `after_hook`: chạy commands trước/sau Terraform
- `extra_arguments`: thêm CLI flags cho Terraform commands
- `terraform.extra_arguments`: parallelism, var-files
- Remote state generation: S3 backend + DynamoDB locking
- `if_exists` strategies: `overwrite_terragrunt`, `skip`, `error`

**Thực hành (2h)**
- Phân tích code generation trong project:

```hcl
# root.hcl — Generate provider.tf
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "aws" {
  region = "${local.aws_region}"
  allowed_account_ids = ["${local.account_id}"]
}
EOF
}

# root.hcl — Generate backend.tf qua remote_state
remote_state {
  backend = "s3"
  config = {
    encrypt        = true
    bucket         = "${local.account_name}-terraform-state-${local.account_id}-${local.aws_region}"
    key            = "${path_relative_to_include()}/terraform.tfstate"
    dynamodb_table = "${local.account_name}-terraform-locks-${local.account_id}-${local.aws_region}"
  }
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
}
```

- Phân tích extra_arguments trong EKS Addons unit:

```hcl
# catalogs/units/eks-addons/terragrunt.hcl
terraform {
  extra_arguments "low_parallel" {
    commands  = ["apply"]
    arguments = ["-parallelism=1"]  # Serialize apply cho stability
  }
}
```

- Tạo hook chạy `terraform-docs` sau mỗi apply
- Tạo hook chạy `tflint` trước mỗi plan

**Bài kiểm tra:** Tạo Terragrunt config với generate block cho provider + backend, thêm hook validate

---

### Ngày 34: Catalogs Pattern — Units & Stacks

**Lý thuyết (3h)**
- Catalogs pattern: tại sao cần 3 lớp (Module → Unit → Stack)
- Module: Terraform thuần, không biết gì về Terragrunt
- Unit: Terragrunt wrapper — include root, khai báo dependency, map values → inputs
- Stack: `terragrunt.stack.hcl` — tổ hợp units cho một môi trường
- `values` keyword: cách stack truyền giá trị xuống unit
- `unit {}` block: `path`, `source`, `values`, `dependencies`
- Source strategies: Git URL vs local path

**Thực hành (2h)**
- Trace luồng dữ liệu end-to-end cho EKS Addons:

```
Stack (terragrunt.stack.hcl)
  └── unit "eks-addons" {
        source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/eks-addons"
        values = {
          eks_config_path = "../nonprod-swohn-eks-cluster"
          kms_config_path = "../nonprod-swohn-kms"
          vpc_config_path = "../nonprod-swohn-vpc"
          create_karpenter_controller = true
          create_argocd = true
          create_cilium = true
          ...
        }
      }
        └── Unit (catalogs/units/eks-addons/terragrunt.hcl)
              └── inputs = {
                    cluster_name = dependency.eks.outputs.cluster_name
                    create_karpenter_controller = values.create_karpenter_controller
                    ...
                  }
                    └── Module (catalogs/modules/eks-addons/)
```

- So sánh 2 cách reference source:

```hcl
# Git URL (production — dùng trong stack)
source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/vpc"

# Local path (development — dùng khi debug)
# source = "../../../../../../catalogs/units/vpc"
```

- Phân tích unit pattern chung: include → locals → dependencies → inputs

**Bài kiểm tra:** Tạo unit mới cho module WAF, thêm vào stack với đúng values mapping

---

### Ngày 35: run-all Operations & Stacks Deep Dive

**Lý thuyết (2h)**
- `terragrunt run-all`: plan, apply, destroy, validate, output
- Execution order: Terragrunt tự resolve dependency graph
- `--terragrunt-parallelism`: control concurrent executions
- `--terragrunt-exclude-dir`: skip specific modules
- `--terragrunt-include-dir`: chỉ chạy modules cụ thể
- Stack composition: stack chứa stacks (nesting)
- `terragrunt stack plan`, `stack apply`: stack-level operations
- Error handling: `--terragrunt-ignore-dependency-errors`

**Thực hành (3h)**
- Phân tích execution order cho nonprod/global stack:

```
Dependency graph (run-all apply order):
1. VPC (không dependency)
2. KMS (không dependency)
3. Security Groups (phụ thuộc VPC)
4. EKS Cluster (phụ thuộc VPC + KMS)
5. EKS Addons (phụ thuộc EKS + KMS + VPC)
6. NLB (phụ thuộc VPC + EKS)
```

- Thực hành run-all commands:

```bash
# Validate toàn bộ stack
terragrunt run-all validate

# Plan với parallelism giới hạn
terragrunt run-all plan --terragrunt-parallelism 3

# Apply chỉ VPC và KMS
terragrunt run-all apply \
  --terragrunt-include-dir "*vpc*" \
  --terragrunt-include-dir "*kms*"

# Destroy ngược thứ tự (Terragrunt tự xử lý)
terragrunt run-all destroy
```

- Phân tích stack file structure:

```hcl
# nonprod/ap-southeast-1/global/terragrunt.stack.hcl
# "swohn" là prefix công ty
unit "vpc" {
  path   = "${local.env.master_prefix}-swohn-vpc"
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/vpc"
  values = { ... }
}

unit "kms" {
  path   = "${local.env.master_prefix}-swohn-kms"
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/kms"
  values = { ... }
}

unit "eks-cluster" {
  path   = "${local.env.master_prefix}-swohn-eks-cluster"
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/eks-cluster"
  values = {
    vpc_config_path = "../${local.env.master_prefix}-swohn-vpc"
    kms_config_path = "../${local.env.master_prefix}-swohn-kms"
    ...
  }
}
```

- So sánh global stack (shared resources) vs dev stack (env-specific resources)

**Bài kiểm tra:** Viết stack file cho staging environment mới, đảm bảo dependency order đúng

---

## Tổng kết Tuần 7

| Ngày | Chủ đề | Kỹ năng đạt được |
|------|--------|-------------------|
| 31 | Terragrunt cơ bản | Hiểu cấu trúc kế thừa, find_in_parent_folders, read_terragrunt_config |
| 32 | Dependency Management | Mock outputs, dependency chain, cross-stack references |
| 33 | Code Generation & Hooks | Generate blocks, extra_arguments, hooks |
| 34 | Catalogs Pattern | Module → Unit → Stack, values mapping, source strategies |
| 35 | run-all & Stacks | run-all operations, stack composition, execution order |
