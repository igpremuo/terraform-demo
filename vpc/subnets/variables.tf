variable "deployment_name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "availability_zones" {
  type = list(string)
}

variable "public_subnet_cidrs" {
  description = "Public subnets in different AZs"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "Private subnets in different AZs"
  type        = list(string)
}
