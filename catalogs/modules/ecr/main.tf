resource "aws_ecr_repository" "name" {
  for_each             = toset(var.create_ecr ? local.image_names : [])
  name                 = each.value
  image_tag_mutability = var.image_tag_mutability

  dynamic "encryption_configuration" {
    for_each = var.encryption_configuration == null ? [] : [var.encryption_configuration]
    content {
      encryption_type = encryption_configuration.value.encryption_type
      kms_key         = coalesce(encryption_configuration.value.kms_key_id, try(data.aws_kms_alias.ecr[0].arn, null))
    }
  }

  image_scanning_configuration {
    scan_on_push = var.scan_images_on_push
  }
}

resource "aws_ecr_lifecycle_policy" "name" {
  for_each   = toset(var.create_ecr && var.enable_lifecycle_policy ? local.image_names : [])
  repository = aws_ecr_repository.name[each.value].name

  policy = jsonencode({
    rules = concat(local.protected_tag_rules, local.untagged_image_rule, local.remove_old_image_rule)
  })
}

resource "aws_ecr_repository_policy" "name" {
  for_each   = toset(var.create_ecr ? local.image_names : [])
  repository = aws_ecr_repository.name[each.value].name
  policy     = data.aws_iam_policy_document.repository[0].json
}
