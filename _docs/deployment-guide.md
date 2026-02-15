# Quy trình triển khai

> **Lưu ý:** `swohn` là prefix công ty. Bitbucket workspace công ty: `https://github.com/softwareOneHN/`.

## Yêu cầu

- Terraform >= 1.5
- Terragrunt >= 0.77
- AWS CLI v2 đã cấu hình credentials
- Git access đến Bitbucket repository công ty (`https://github.com/softwareOneHN/terragrunt-catalogs`)

## Cấu hình AWS Credentials

Mỗi account sử dụng assume role. Đảm bảo AWS profile được cấu hình:

```bash
# ~/.aws/config
[profile devops]
role_arn = arn:aws:iam::<devops_account_id>:role/terraform-execute-role
source_profile = default

[profile nonprod]
role_arn = arn:aws:iam::<nonprod_account_id>:role/terraform-execution-role
source_profile = default
```

## Triển khai toàn bộ Stack

```bash
# 1. Di chuyển đến thư mục environment
cd terragrunt-multi-tenant/nonprod/ap-southeast-1/global

# 2. Xem plan
terragrunt run-all plan

# 3. Apply (Terragrunt tự resolve dependency order)
terragrunt run-all apply
```

## Triển khai một Unit cụ thể

```bash
cd terragrunt-multi-tenant/nonprod/ap-southeast-1/global

# Plan cho một unit ("swohn" là prefix công ty)
terragrunt plan --terragrunt-stack-unit nonprod-swohn-vpc

# Apply cho một unit
terragrunt apply --terragrunt-stack-unit nonprod-swohn-vpc
```

## Thứ tự triển khai khuyến nghị

Khi triển khai lần đầu cho một môi trường mới:

```
1. Global resources (VPC, KMS)
   cd nonprod/ap-southeast-1/global
   terragrunt run-all apply

2. Environment-specific resources (dev/sit/uat)
   cd nonprod/ap-southeast-1/dev
   terragrunt run-all apply
```

Terragrunt sẽ tự động xử lý dependency order trong mỗi stack, nhưng global resources cần được tạo trước vì các environment stacks phụ thuộc vào chúng (VPC, KMS).

## Destroy resources

```bash
# Destroy toàn bộ stack (ngược thứ tự dependency)
terragrunt run-all destroy

# Destroy một unit cụ thể ("swohn" là prefix công ty)
terragrunt destroy --terragrunt-stack-unit nonprod-dev-swohn-rds
```

## Xử lý sự cố thường gặp

### State lock bị kẹt

```bash
# Xem lock info
terragrunt force-unlock <LOCK_ID>
```

### Module source không tải được

Kiểm tra Git credentials và quyền truy cập Bitbucket workspace công ty:

```bash
git ls-remote https://github.com/softwareOneHN/terragrunt-catalogs.git
```

### Dependency output chưa có

Khi unit phụ thuộc vào unit khác chưa được apply, Terragrunt sẽ dùng `mock_outputs`. Đảm bảo apply dependency trước:

```bash
# Apply VPC trước, rồi mới apply EKS ("swohn" là prefix công ty)
terragrunt apply --terragrunt-stack-unit nonprod-swohn-vpc
terragrunt apply --terragrunt-stack-unit nonprod-swohn-eks-cluster
```

## CI/CD

Khuyến nghị sử dụng pipeline với các bước:

1. `terragrunt run-all validate` - Kiểm tra cú pháp
2. `terragrunt run-all plan` - Xem thay đổi
3. Manual approval
4. `terragrunt run-all apply` - Áp dụng thay đổi
