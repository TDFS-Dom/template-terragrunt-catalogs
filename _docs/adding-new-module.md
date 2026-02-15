# Hướng dẫn thêm Module mới

> **Lưu ý:** `swohn` là prefix công ty. Tất cả Git source URLs trỏ đến Bitbucket workspace công ty tại `https://github.com/softwareOneHN/`.

## Quy trình 3 bước

### Bước 1: Tạo Terraform Module

Tạo thư mục mới trong `catalogs/modules/<service>/` với cấu trúc:

```
catalogs/modules/<service>/
├── main.tf          # Resource definitions
├── variables.tf     # Input variables
├── outputs.tf       # Output values
├── versions.tf      # Provider constraints
├── locals.tf        # Local values (tùy chọn)
└── README.md        # Tài liệu module
```

Ví dụ `catalogs/modules/my-service/main.tf`:

```hcl
resource "aws_example" "this" {
  name = var.name
  tags = var.tags
}
```

`variables.tf`:

```hcl
variable "name" {
  type        = string
  description = "Tên resource"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Tags cho resource"
}
```

`outputs.tf`:

```hcl
output "id" {
  value       = aws_example.this.id
  description = "ID của resource"
}
```

`versions.tf`:

```hcl
terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}
```

### Bước 2: Tạo Terragrunt Unit

Tạo `catalogs/units/<service>/terragrunt.hcl`:

```hcl
include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/<service>"
}

# Khai báo dependency nếu cần
dependency "vpc" {
  config_path = values.vpc_config_path
  mock_outputs = {
    vpc_id = "vpc-mock"
  }
}

inputs = {
  name   = values.name
  vpc_id = dependency.vpc.outputs.vpc_id
  tags   = try(values.tags, {})
}
```

Lưu ý:
- Luôn include `root.hcl`
- Source trỏ đến Git URL (không dùng local path) vì units được consume dưới dạng shallow directories
- Sử dụng `mock_outputs` cho mọi dependency để hỗ trợ `terragrunt validate`
- Dùng `try()` cho optional values

### Bước 3: Thêm Unit vào Stack

Trong file `terragrunt.stack.hcl` của môi trường:

```hcl
unit "my-service" {
  path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-my-service"
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/<service>"

  values = {
    name            = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-my-service"
    vpc_config_path = "../${local.env.master_prefix}-swohn-vpc"
    tags            = local.env.tags
  }
}
```

## Checklist

- [ ] Module có `variables.tf` với description cho mọi variable
- [ ] Module có `outputs.tf` export các giá trị cần thiết cho dependency
- [ ] Unit có `mock_outputs` cho tất cả dependencies
- [ ] Unit sử dụng Git URL cho `terraform.source`
- [ ] Stack unit path tuân theo naming convention: `<prefix>-<env>-<project>-<service>`
- [ ] Đã test với `terragrunt validate` trước khi commit

## Sử dụng local source khi phát triển

Trong quá trình phát triển, có thể tạm dùng local path:

```hcl
terraform {
  # source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/<service>"
  source = "../../../../catalogs/modules/<service>"
}
```

Nhớ chuyển lại Git URL trước khi merge vào main branch.
