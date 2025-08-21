resource "aws_subnet" "private" {
  for_each = {
    a = { cidr = var.private_subnet_cidrs[0], az = var.availability_zones[0] }
    b = { cidr = var.private_subnet_cidrs[1], az = var.availability_zones[1] }
    c = { cidr = var.private_subnet_cidrs[2], az = var.availability_zones[2] }
  }
  vpc_id            = var.vpc_id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az
  tags              = { Name = "${var.deployment_name}-private-${each.key}" }
}