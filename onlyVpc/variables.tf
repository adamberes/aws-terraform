
variable "aws_region" {
  description = "Region for the VPC"
  default = "eu-central-1"
}
variable "aws_availability_zone" {
  description = "Available Zone in Region for the VPC"
  default = "eu-central-1a"
}

variable "vpc_cidr" {
  description = "CIDR for the VPC"
  default = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR for the public subnet"
  default = "10.0.1.0/24"
}

