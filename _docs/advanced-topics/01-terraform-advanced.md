# Chuyên đề 1: Terraform chuyên sâu
## Tuần 6 (5 ngày) — Từ cơ bản đến nâng cao

> `swohn` là prefix công ty. Bitbucket: `https://github.com/softwareOneHN/`

---

### Ngày 26: Ôn tập & State Management nâng cao

**Lý thuyết (2h)**
- Ôn tập nhanh: Provider, Resource, Variable, Output, Module
- State file internals: resource addressing, serial number, lineage
- State operations: `list`, `show`, `mv`, `rm`, `pull`, `push`
- State migration: đổi backend, split/merge state
- Sensitive data trong state: tại sao state phải encrypted
- State locking: DynamoDB conditional writes

**Thực hành (2h)**

```bash
# Liệt kê resources trong state
terraform state list

# Xem chi tiết resource
terraform state show aws_vpc.main

# Di chuyển resource sang module (refactoring)
terraform state mv aws_vpc.main module.vpc.aws_vpc.main

# Xóa resource khỏi state (không destroy thực tế)
terraform state rm aws_s3_bucket.old

# Import resource đã tồn tại
terraform import aws_vpc.main vpc-0123456789abcdef0
```

**Liên kết project:** Remote state config trong `root.hcl`

```hcl
remote_state {
  backend = "s3"
  config = {
    encrypt        = true
    bucket         = "${local.account_name}-terraform-state-${local.account_id}-${local.aws_region}"
    key            = "${path_relative_to_include()}/terraform.tfstate"
    dynamodb_table = "${local.account_name}-terraform-locks-${local.account_id}-${local.aws_region}"
  }
}
```

**Bài kiểm tra:** Import 3 resources vào state, chạy plan verify zero diff

---

### Ngày 27: Dynamic Blocks, Expressions & Meta-Arguments

**Lý thuyết (2h)**
- `dynamic` blocks: generate repeated nested blocks
- `for_each` vs `count`: khi nào dùng cái nào
- Complex expressions: `for`, `flatten`, `merge`, `lookup`, `coalesce`, `try`
- `lifecycle`: `create_before_destroy`, `prevent_destroy`, `ignore_changes`
- `moved` blocks: refactoring không gây destroy

**Thực hành (2h)**

Phân tích dynamic blocks trong project:

```hcl
# catalogs/modules/eks-addons/karpenter_controller.tf
dynamic "statement" {
  for_each = var.karpenter_controller.enable_spot_termination ? [1] : []
  content {
    actions   = ["sqs:DeleteMessage", "sqs:GetQueueUrl", ...]
    resources = ["arn:${local.partition}:sqs:*:${local.account_id}:*"]
  }
}
```

Phân tích `try()` pattern trong units:

```hcl
# catalogs/units/s3/terragrunt.hcl — optional values với defaults
inputs = {
  s3_bucket_name = try(values.s3_bucket_name, try(values.name, ""))
  s3_versioning  = try(values.s3_versioning, { status = true })
  s3_cors_rule   = try(values.s3_cors_rule, [])
}
```

**Bài kiểm tra:** Refactor module dùng `count` sang `for_each`, sử dụng `moved` block

---

### Ngày 28: Provider Configuration & Data Sources

**Lý thuyết (2h)**
- Multiple providers: `alias`, cross-region, cross-account
- Provider `assume_role` cho multi-account
- Data sources: `aws_caller_identity`, `aws_partition`, `aws_region`
- `templatefile()`: render templates với variables
- `yamlencode()`, `jsonencode()`, `replace()` — string manipulation

**Thực hành (2h)**

Phân tích provider generation:

```hcl
# root.hcl — Terragrunt generate provider block
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "aws" {
  region              = "${local.aws_region}"
  allowed_account_ids = ["${local.account_id}"]
}
EOF
}
```

Phân tích `templatefile()` cho Helm values:

```hcl
# catalogs/modules/eks-addons/argocd.tf
values = [
  templatefile("${path.module}/templates/default-charts/argocd.yaml", {
    container_registry = coalesce(var.container_registry_default, "null")
    role               = try(aws_iam_role.argocd[0].arn, var.argocd.irsa_role_arn)
    tolerations        = replace(yamlencode(...), "/((?:^|\n)[\\s-]*)\"([\\w-]+)\":/", "$1$2:")
  })
]
```

**Bài kiểm tra:** Tạo module cross-account provider đọc ECR images từ DevOps account

---

### Ngày 29: Custom Module Design Patterns

**Lý thuyết (2h)**
- Module composition: flat vs nested
- Input validation: `validation` blocks
- Backward compatibility: `try()` defaults, optional attributes
- Module versioning: Git tags, version constraints
- Output design: expose đủ nhưng không thừa

**Thực hành (2h)**

Phân tích validation patterns:

```hcl
# catalogs/modules/eks-addons/variable.tf
variable "master_prefix" {
  type = string
  validation {
    condition     = can(regex("^[a-zA-Z0-9-]+$", var.master_prefix))
    error_message = "master_prefix must be alphanumeric with dashes."
  }
}

variable "custom_kms_arn" {
  type    = string
  default = null
  validation {
    condition     = var.custom_kms_arn != null ? can(regex("^arn:aws:kms:", var.custom_kms_arn)) : true
    error_message = "Must be a valid KMS ARN."
  }
}
```

Phân tích backward compatibility:

```hcl
# catalogs/units/dynamodb — hỗ trợ cả legacy single table và new multi-table
inputs = {
  table_name      = try(values.table_name, try(values.name, ""))  # Legacy
  dynamodb_tables = try(values.dynamodb_tables, {})                # New
}
```

**Bài kiểm tra:** Tạo module với 3+ validations và backward-compatible interface

---

### Ngày 30: Testing, Linting & CI/CD cho Terraform

**Lý thuyết (2h)**
- `terraform validate`: syntax checking
- `terraform test` (native HCL testing)
- Linting: `tflint`, `checkov`, `tfsec`
- Cost estimation: `infracost`
- Documentation: `terraform-docs`

**Thực hành (2h)**

```bash
# Linting
tflint --init && tflint catalogs/modules/vpc/

# Security scanning
checkov -d catalogs/modules/rds/

# Auto-generate docs
terraform-docs markdown catalogs/modules/s3/ > catalogs/modules/s3/README.md

# Native test
cat > tests/vpc_test.tftest.hcl << 'EOF'
run "vpc_plan" {
  command = plan
  variables {
    name = "test-vpc"
    cidr = "10.0.0.0/16"
  }
  assert {
    condition     = aws_vpc.this[0].cidr_block == "10.0.0.0/16"
    error_message = "VPC CIDR mismatch"
  }
}
EOF
terraform test
```

**Bài kiểm tra:** Viết 3 test cases, chạy tflint + checkov, fix tất cả warnings
