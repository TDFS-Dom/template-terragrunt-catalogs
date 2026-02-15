data "aws_subnets" "selected" {
  count = local.create ? 1 : 0
  filter {
    name = "vpc-id"
    values = [
      var.vpc_id
    ]
  }
  tags = {
    Name = var.subnet_by_tag
  }
}

data "aws_subnet" "eks" {
  for_each = local.create ? toset(var.subnet_ids) : []
  id       = each.value
}
