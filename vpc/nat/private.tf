resource "aws_eip" "nat" {
  domain = "vpc"
  tags   = { Name = "${var.deployment_name}-nat-eip" }
}

resource "aws_nat_gateway" "nat" {
  count         = length(var.private_subnet_ids)
  allocation_id = aws_eip.nat.id
  subnet_id     = var.private_subnet_ids[count.index]
  tags          = { Name = "${var.deployment_name}-nat-${var.availability_zones[count.index]}" }
  depends_on    = [aws_internet_gateway.igw]
}