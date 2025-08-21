output "igw_id" {
  value = aws_internet_gateway.igw.id
}

output "nat_ids" {
  value = aws_nat_gateway.nat[*].id
}
