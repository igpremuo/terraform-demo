resource "aws_internet_gateway" "igw" {
  vpc_id = var.vpc_id
  tags   = { Name = "${var.deployment_name}-igw" }
}
