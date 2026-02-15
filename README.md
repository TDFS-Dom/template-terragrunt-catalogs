# Terragrunt Multi-Tenant Infrastructure

Hạ tầng AWS multi-tenant được quản lý bằng Terragrunt Catalogs pattern, hỗ trợ triển khai nhiều môi trường (dev, sit, uat) trên nhiều AWS account.

## Thông tin chung

- `swohn` là prefix viết tắt của công ty, được sử dụng trong tên tất cả resources (ví dụ: `nonprod-swohn-vpc`)
- Source code được lưu tại Bitbucket workspace công ty: `https://github.com/softwareOneHN/`
- Repository catalogs: `https://github.com/softwareOneHN/terragrunt-catalogs.git`

## Tổng quan kiến trúc

```
.
├── catalogs/                          # Terraform modules & Terragrunt units tái sử dụng
│   ├── modules/                       # Terraform modules gốc (VPC, EKS, RDS, S3, ...)
│   └── units/                         # Terragrunt units - wrapper cấu hình cho modules
├── terragrunt-multi-tenant/           # Cấu hình triển khai theo account/region/environment
│   ├── devops/                        # Account DevOps (shared services)
│   ├── nonprod/                       # Account Non-Production
│   ├── region/                        # Cấu hình region dùng chung
│   └── root.hcl                       # Cấu hình Terragrunt gốc (provider, remote state)
```

## Catalogs Pattern

Dự án sử dụng [Terragrunt Catalogs](https://terragrunt.gruntwork.io/docs/features/catalog/) pattern gồm 3 lớp:

| Lớp | Mô tả | Vị trí |
|-----|--------|--------|
| Modules | Terraform modules thuần, chứa resource definitions | `catalogs/modules/` |
| Units | Terragrunt wrapper, khai báo dependency và input mapping | `catalogs/units/` |
| Stacks | Tổ hợp nhiều units cho một môi trường cụ thể | `terragrunt-multi-tenant/<account>/<region>/<env>/` |

## AWS Services được hỗ trợ

| Module | Mô tả |
|--------|--------|
| `vpc` | VPC, Subnets, NAT Gateway, Route Tables |
| `eks` | EKS Cluster, Managed Node Groups, Karpenter |
| `eks-addons` | ArgoCD, Cilium, AWS LB Controller, External Secrets, Karpenter, Crossplane |
| `rds` | RDS PostgreSQL/MySQL instances |
| `rds-aurora` | Aurora clusters |
| `elasticache` | Redis (ElastiCache) |
| `s3` | S3 Buckets với encryption, lifecycle, replication |
| `ecr` | ECR repositories với lifecycle policies |
| `cloudfront` | CloudFront distributions |
| `dynamodb` | DynamoDB tables |
| `kms` | KMS keys |
| `msk` | Amazon MSK (Kafka) clusters |
| `lambda` | Lambda functions |
| `cognito` | Cognito User Pools |
| `route53` | DNS zones và records |
| `elb` / `nlb` / `alb` | Load Balancers (NLB, ALB) |
| `sns` / `sqs` | SNS Topics và SQS Queues |
| `security-groups` | Security Groups |
| `openvpn-ec2` | OpenVPN trên EC2 |

## Cấu trúc môi trường

### Accounts

| Account | Mục đích | Account ID |
|---------|----------|------------|
| `devops` | Shared services (ECR, CI/CD, DevOps tools) | Xem `devops/account.hcl` |
| `nonprod` | Môi trường dev, sit, uat | Xem `nonprod/account.hcl` |

### Environments (nonprod account)

```
nonprod/ap-southeast-1/
├── global/                  # Resources dùng chung: VPC, KMS, EKS clusters
├── dev/                     # Environment dev: app-specific resources
├── sit/                     # Environment SIT
└── uat/                     # Environment UAT
```

### Phân cấp biến (Variable Hierarchy)

```
root.hcl          → Provider, Remote State (S3 + DynamoDB)
├── account.hcl   → account_name, aws_account_id, assume_role
├── region.hcl    → aws_region
└── env.hcl       → master_prefix, project, tags
```

Tất cả biến được tự động merge qua `root.hcl` và truyền xuống child modules.

## Bắt đầu nhanh

### Yêu cầu

- [Terraform](https://www.terraform.io/downloads) >= 1.5
- [Terragrunt](https://terragrunt.gruntwork.io/docs/getting-started/install/) >= 0.77
- AWS CLI đã cấu hình với quyền truy cập phù hợp
- Git (để pull modules từ Bitbucket — repo công ty: `https://github.com/softwareOneHN/`)

### Triển khai một môi trường

```bash
# Di chuyển đến thư mục môi trường
cd terragrunt-multi-tenant/nonprod/ap-southeast-1/dev

# Xem plan cho toàn bộ stack
terragrunt run-all plan

# Apply toàn bộ stack
terragrunt run-all apply

# Hoặc apply một unit cụ thể
cd terragrunt-multi-tenant/nonprod/ap-southeast-1/global
# "swohn" là prefix công ty, được dùng xuyên suốt trong naming
terragrunt plan --terragrunt-stack-unit nonprod-swohn-vpc
terragrunt apply --terragrunt-stack-unit nonprod-swohn-vpc
```

### Thêm resource mới

1. Nếu module chưa tồn tại, tạo Terraform module trong `catalogs/modules/<service>/`
2. Tạo Terragrunt unit trong `catalogs/units/<service>/terragrunt.hcl`
3. Thêm `unit` block vào file `terragrunt.stack.hcl` của môi trường tương ứng

## Remote State

State được lưu trữ trên S3 với DynamoDB locking:

- S3 Bucket: `<account_name>-terraform-state-<account_id>-<region>`
- DynamoDB Table: `<account_name>-terraform-locks-<account_id>-<region>`
- Encryption: Enabled
- State key: `<relative_path>/terraform.tfstate`

## Tài liệu chi tiết

Xem thư mục [`_docs/`](./_docs/) để biết thêm:

- [Kiến trúc tổng quan](./_docs/architecture.md)
- [Hướng dẫn thêm module mới](./_docs/adding-new-module.md)
- [Quy ước đặt tên](./_docs/naming-conventions.md)
- [Quy trình triển khai](./_docs/deployment-guide.md)
