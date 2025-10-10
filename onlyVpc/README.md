# VPC Configuration
![](vpc.png)  

This Terraform setup creates a comprehensive VPC configuration, including a custom DHCP Options Set, public subnet, internet gateway, default route table, and security group. The outputs allow easy access to important resource IDs after applying the configuration.

## [provider.tf](./provider.tf)
This file defines the AWS provider settings for Terraform.

```hcl
provider "aws" {
  region = "${var.aws_region}"
}
```

- It specifies that the code will interact with Amazon Web Services (AWS).
- The region is defined by a variable aws_region, which defaults to "eu-central-1" if not set.

## [variable.tf](./variable.tf)

This file contains variables used in the Terraform configuration.
```hcl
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
```

- Each variable is described and has a default value, allowing flexibility in configuration.

## [vpc.tf](./vpc.tf)
This file defines the resources within the VPC (Virtual Private Cloud).
- A VPC is created with a specified CIDR block and DNS hostname enabled
- Local variables store values used within the configuration, like the VPC name
- DHCP Options Set and associates it with the VPC will be created
- The public subnet within the VPC will be defined
- The internet gateway for connectivity to the internet will be defined
- The default route table for the VPC to allow outbound traffic through the internet gateway will be defined
- And finaly the security group for the VPC, allowing incoming HTTP, ICMP, and SSH traffic will be also definde.

```hcl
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
```

## [output.tf](./output.tf)
This file defines outputs that provide information about the VPC and related resources after Terraform has applied the configuration.

```hcl
# Output the VPC ID
output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.my-first-vpc.id
}

output "public_subnet_id" {
  value = aws_subnet.public-subnet.id
}

output "default_security_group_id" {
  value = aws_default_security_group.websec_default.id
}
```
- Outputs provide access to important resource IDs after the configuration is applied.

## [set-variable.tf](./set-variable.tf)
This script **set-variable.sh** is a shell script used to replace or change variables in Terraform files based on specific rules defined in an associative array. It's useful for scenarios where you need to manage multiple VPCs and want to easily switch between them.

- The script handles replacing old VPC names with new ones, as well as updating regions and availability zones.
- It searches through specified files (vpc.tf, variables.tf, output.tf) for occurrences of keys in the associative array and replaces them with their corresponding values.
