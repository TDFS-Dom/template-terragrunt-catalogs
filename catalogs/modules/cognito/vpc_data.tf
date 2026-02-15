# VPC Data Sources and Security Group Creation for Lambda Triggers

# Data source to get VPC information
data "aws_vpc" "main" {
  count = var.enable_lambda_triggers && try(var.auto_detect_vpc, false) ? 1 : 0
  
  tags = var.vpc_filter_tags
}

# Data source to get private subnets from the VPC
data "aws_subnets" "private" {
  count = var.enable_lambda_triggers && try(var.auto_detect_vpc, false) ? 1 : 0
  
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.main[0].id]
  }
  
  # Filter for private subnets - you can customize these filters
  tags = merge(
    {
      Name = "*private*"  # Common naming pattern for private subnets
    },
    var.private_subnet_filter_tags
  )
}

# Create security group for Lambda functions if not provided
resource "aws_security_group" "cognito_lambda" {
  count = var.enable_lambda_triggers && var.create_lambda_security_group ? 1 : 0
  
  name_prefix = "${var.lambda_security_group_name_prefix}-"
  description = "Security group for Cognito Lambda triggers"
  vpc_id      = local.vpc_id
  
  # Egress rules for Lambda functions
  egress {
    description = "HTTPS outbound"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  egress {
    description = "HTTP outbound"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  # DNS resolution
  egress {
    description = "DNS"
    from_port   = 53
    to_port     = 53
    protocol    = "udp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  tags = merge(var.tags, {
    Name = "${var.lambda_security_group_name_prefix}-cognito-lambda-sg"
    Purpose = "Cognito Lambda Triggers"
  })
  
  lifecycle {
    create_before_destroy = true
  }
}

# Optional: Create additional security group rules if needed
resource "aws_security_group_rule" "lambda_additional_egress" {
  for_each = var.enable_lambda_triggers && var.create_lambda_security_group ? var.additional_security_group_rules : {}
  
  type              = each.value.type
  from_port         = each.value.from_port
  to_port           = each.value.to_port
  protocol          = each.value.protocol
  cidr_blocks       = try(each.value.cidr_blocks, null)
  source_security_group_id = try(each.value.source_security_group_id, null)
  description       = each.value.description
  
  security_group_id = aws_security_group.cognito_lambda[0].id
}