# Quy ước đặt tên

## Prefix công ty

- `swohn` là prefix viết tắt của công ty, được sử dụng xuyên suốt trong tên resources
- Tất cả Terraform modules được lưu trữ tại Git repository công ty: `https://github.com/softwareOneHN/`
- Repository chính cho catalogs: `https://github.com/softwareOneHN/terragrunt-catalogs.git`

## Nguyên tắc chung

Tất cả resource names tuân theo pattern:

```
<master_prefix>-<sub_env>-<project>-<service>
```

| Thành phần | Mô tả | Ví dụ |
|------------|--------|-------|
| `master_prefix` | Prefix môi trường chính | `nonprod`, `prod` |
| `sub_env` | Sub-environment (nếu có) | `dev`, `sit`, `uat` |
| `project` | Tên project (prefix công ty) | `swohn` |
| `service` | Tên service/resource | `vpc`, `eks-cluster`, `rds` |

Ví dụ: `nonprod-dev-swohn-rds`, `nonprod-sit-swohn-eks-cluster` (trong đó `swohn` là prefix công ty)

## Resources dùng chung (global)

Resources chia sẻ giữa các sub-environments bỏ phần `sub_env`:

```
<master_prefix>-<project>-<service>
```

Ví dụ: `nonprod-swohn-vpc`, `nonprod-swohn-kms` (trong đó `swohn` là prefix công ty)

## Terraform Module directories

```
catalogs/modules/<service>/     # lowercase, dùng dấu gạch ngang
```

Ví dụ: `eks`, `eks-addons`, `rds-aurora`, `security-groups`

## Terragrunt Unit directories

```
catalogs/units/<service>/       # Khớp tên với module tương ứng
```

## Stack Unit paths

```hcl
unit "<short-name>" {
  path = "<master_prefix>-<sub_env>-<project>-<service>"
  # hoặc cho global resources:
  path = "<master_prefix>-<project>-<service>"
}
```

## File cấu hình

| File | Vị trí | Mục đích |
|------|--------|----------|
| `root.hcl` | Root của terragrunt-multi-tenant | Provider, remote state |
| `account.hcl` | Mỗi account folder | account_name, account_id, assume_role |
| `region.hcl` | Mỗi region folder | aws_region |
| `env.hcl` | Mỗi region folder | master_prefix, project, tags |
| `terragrunt.stack.hcl` | Mỗi environment folder | Stack definition |

## S3 State Bucket

```
<account_name>-terraform-state-<account_id>-<region>
```

## DynamoDB Lock Table

```
<account_name>-terraform-locks-<account_id>-<region>
```

## ECR Repository names

```
<domain>/<env>/<service-name>
```

Ví dụ: `iam/dev/sec-iam-service`, `oca/sit/agg-sso-graph`

## Tags bắt buộc

Mọi resource phải có các tags sau:

```hcl
tags = {
  Environment = "Non-Production"  # hoặc "Production"
  ManagedBy   = "DevOps"
  Owner       = "<team>"
  Project     = "<project>"
  Terraform   = "True"
}
```
