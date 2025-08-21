resource "aws_subnet" "public" {
  for_each = {
    a = { cidr = var.public_subnet_cidrs[0], az = var.availability_zones[0] }
    b = { cidr = var.public_subnet_cidrs[1], az = var.availability_zones[1] }
    c = { cidr = var.public_subnet_cidrs[2], az = var.availability_zones[2] }
  }
  vpc_id                  = var.vpc_id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = true
  tags                    = { Name = "${var.deployment_name}-public-${each.key}" }
}
