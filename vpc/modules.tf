module "nat" {
  source             = "./nat"
  deployment_name    = var.deployment_name
  vpc_id             = aws_vpc.main.id
  availability_zones = data.aws_availability_zones.available.names[*]
  private_subnet_ids = module.subnets.private_subnet_ids
}

module "route_tables" {
  source             = "./route_tables"
  deployment_name    = var.deployment_name
  vpc_id             = aws_vpc.main.id
  availability_zones = data.aws_availability_zones.available.names[*]
  public_subnet_ids  = module.subnets.public_subnet_ids
  private_subnet_ids = module.subnets.private_subnet_ids
  igw_id             = module.nat.igw_id
  nat_ids            = module.nat.nat_ids
}

module "subnets" {
  source               = "./subnets"
  deployment_name      = var.deployment_name
  vpc_id               = aws_vpc.main.id
  availability_zones   = data.aws_availability_zones.available.names[*]
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}
