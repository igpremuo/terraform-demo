resource "aws_route_table" "private" {
  count  = length(var.nat_ids)
  vpc_id = var.vpc_id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = var.nat_ids[count.index]
  }

  tags = { Name = "${var.deployment_name}-private-rt-${var.availability_zones[count.index]}" }
}

resource "aws_route_table_association" "private_assoc" {
  count          = length(var.private_subnet_ids)
  subnet_id      = var.private_subnet_ids[count.index]
  route_table_id = aws_route_table.private[count.index].id
}