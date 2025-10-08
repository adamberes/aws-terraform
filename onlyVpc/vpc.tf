# Define our VPC
resource "aws_vpc" "my-first-vpc" {
  cidr_block = var.vpc_cidr
  enable_dns_hostnames = true
  tags = {
    Name = local.vpc_name
  }
}

# Local variables for the VPC's attributes
locals {
  vpc_name    = "my-first-vpc"
}

# Create the custom DHCP Options Set
resource "aws_vpc_dhcp_options" "custom_dns" {
  domain_name = "your-custom-domain.com"          # Set your custom domain here
  domain_name_servers = ["8.8.8.8", "8.8.4.4"]  # Google DNS
  ntp_servers         = ["169.254.169.123"]     # Amazon Time Sync
  tags = {
    Name = "DHCP-options-${local.vpc_name}"
  }
}

# Associate the custom DHCP Options Set with your VPC
resource "aws_vpc_dhcp_options_association" "custom_dhcp_association" {
  vpc_id          = aws_vpc.my-first-vpc.id
  dhcp_options_id = aws_vpc_dhcp_options.custom_dns.id
  lifecycle {
    ignore_changes = [dhcp_options_id]
  }
}

# Define the public subnet
resource "aws_subnet" "public-subnet" {
  vpc_id = aws_vpc.my-first-vpc.id
  cidr_block = var.public_subnet_cidr
  availability_zone = var.aws_availability_zone
  map_public_ip_on_launch = true
  tags = {
    Name = "WebPublicSubnet-${local.vpc_name}"
  }
}

# Define the internet gateway
resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.my-first-vpc.id
  tags = {
    Name = "VPCInternetGateWay-${local.vpc_name}"
  }
}

# Configure the DEFAULT route table
resource "aws_default_route_table" "default" {
  default_route_table_id = aws_vpc.my-first-vpc.default_route_table_id
  
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }
  
  tags = {
    Name = "DefaultPublicRouteTable-${local.vpc_name}"
  }
}

# Manage the DEFAULT security group for the VPC
resource "aws_default_security_group" "websec_default" {
  vpc_id = aws_vpc.my-first-vpc.id

  ingress {
    from_port = 80
    to_port = 80
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port = -1
    to_port = -1
    protocol = "icmp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  tags = {
    Name = "SecurityGroup-${local.vpc_name}"
  }
}

