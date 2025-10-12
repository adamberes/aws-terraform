# VPC Configuration
![](vpc.png)  

This Terraform setup creates a comprehensive VPC configuration, including a custom DHCP Options Set, public subnet, internet gateway, default route table, and security group. The outputs allow easy access to important resource IDs after applying the configuration.


## 📄 [output.tf](output.tf)

**Purpose**: Outputs the IDs of the VPC, public subnet, and default security group.

### Code
```hcl
output "vpc_id" {
  value       = aws_vpc.my-first-vpc.id
  description = "The ID of the created VPC"
}

output "public_subnet_id" {
  value       = aws_subnet.public-subnet.id
  description = "The ID of the created public subnet"
}

output "default_security_group_id" {
  value       = aws_default_security_group.websec_default.id
  description = "The ID of the default security group"
}
```

### Description
- Outputs the IDs of key resources (VPC, public subnet, and security group) for reference after infrastructure
deployment.
- Each `output` block defines a value and a description to clarify its purpose.

---

## 📄 [provider.tf](provider.tf)

**Purpose**: Configures the AWS provider with a dynamic region.

### Code
```hcl
provider "aws" {
  region = var.aws_region
}
```

### Description
- Sets the AWS region for the provider using the `aws_region` variable.
- Ensures all resources are created in the specified region.

---

## 📄 [variable.tf](variable.tf)

**Purpose**: Defines variables with default values used across the Terraform configuration.

### Code
```hcl
variable "aws_region" {
  description = "AWS region where the VPC will be created"
  default     = "eu-central-1"
}

variable "aws_availability_zone" {
  description = "AWS availability zone for the subnet"
  default     = "eu-central-1a"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  default     = "10.0.1.0/24"
}
```

### Description
- Declares variables for region, availability zone, and CIDR blocks.
- Provides default values to simplify configuration and reduce repetition.

---

## 📄 [vpc.tf](vpc.tf)

**Purpose**: Creates the VPC infrastructure, including subnets, route tables, and security groups.

### Code
```hcl
resource "aws_vpc" "my-first-vpc" {
  cidr_block = var.vpc_cidr
  enable_dns_hostnames = true
  tags = {
    Name = local.vpc_name
  }
}

locals {
  vpc_name = "my-first-vpc"
}

resource "aws_vpc_dhcp_options" "custom_dns" {
  domain_name = "your-custom-domain.com"
  domain_name_servers = ["8.8.8.8", "8.8.4.4"]
  ntp_servers         = ["169.254.169.123"]
  tags = {
    Name = "DHCP-options-${local.vpc_name}"
  }
}

resource "aws_vpc_dhcp_options_association" "custom_dhcp_association" {
  vpc_id          = aws_vpc.my-first-vpc.id
  dhcp_options_id = aws_vpc_dhcp_options.custom_dns.id
  lifecycle {
    ignore_changes = [dhcp_options_id]
  }
}

resource "aws_subnet" "public-subnet" {
  vpc_id = aws_vpc.my-first-vpc.id
  cidr_block = var.public_subnet_cidr
  availability_zone = var.aws_availability_zone
  map_public_ip_on_launch = true
  tags = {
    Name = "WebPublicSubnet-${local.vpc_name}"
  }
}

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.my-first-vpc.id
  tags = {
    Name = "VPCInternetGateWay-${local.vpc_name}"
  }
}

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

### Description
- **VPC**: Creates a VPC with a custom CIDR block and enables DNS hostnames.
- **DHCP Options**: Sets up custom DNS and NTP servers for the VPC.
- **Subnet**: Creates a public subnet with a specific CIDR block and availability zone.
- **Internet Gateway**: Connects the VPC to the internet.
- **Route Table**: Configures a default route to the internet gateway.
- **Security Group**: Allows HTTP, ICMP, and SSH traffic to the VPC.

---

## 📄 [set-variable.sh](set-variable.sh)

**Purpose**: A bash script to dynamically replace variable values in Terraform files (e.g., renaming a VPC).

### Code
```bash
#!/bin/bash
set -euo pipefail
# Define your variables in ONE place
OLD_VPC="my-first-vpc2"
NEW_VPC="my-first-vpc"
REGION="eu-central-1"
AZ="${REGION}a"

# Configuration
declare -A replacements=(
  ["default = \"${REGION}\""]="default = \"${REGION}\""
  ["default = \"${REGION}a\""]="default = \"${AZ}\""
  ["resource \"aws_vpc\" \"${OLD_VPC}\""]="resource \"aws_vpc\" \"${NEW_VPC}\""
  ["vpc_id = aws_vpc.${OLD_VPC}"]="vpc_id = aws_vpc.${NEW_VPC}"
  ["default_route_table_id = aws_vpc.${OLD_VPC}.default_route_table_id"]="default_route_table_id =
aws_vpc.${NEW_VPC}.default_route_table_id"
  ["value       = aws_vpc.${OLD_VPC}.id"]="value       = aws_vpc.${NEW_VPC}.id"
  ["value       = aws_vpc.${OLD_VPC}"]="value       = aws_vpc.${NEW_VPC}"
  ["vpc_name    = \"${OLD_VPC}\""]="vpc_name    = \"${NEW_VPC}\""
)

files=("vpc.tf" "variables.tf" "output.tf" "../ec2-4-onlyVpc/resources.tf")

for file in "${files[@]}"; do
  if [[ ! -f "$file" ]]; then
    echo "Warning: $file not found, skipping" >&2
    continue
  fi
  for search in "${!replacements[@]}"; do
    replace="${replacements[$search]}"
    if grep -q "$search" "$file"; then
      sed -i "s/$search/$replace/" "$file"
      printf "Replaced '%s' with '%s' in %s\n" "$search" "$replace" "$file"
    fi
  done
done
```

### Description
- A bash script that replaces hardcoded values in Terraform files (e.g., renaming a VPC from `my-first-vpc2` to
`my-first-vpc`).
- Uses `sed` to perform search-and-replace operations on specified files.
- **Use Case**: Useful for renaming resources or updating configurations without manually editing files.

---

## Summary Table

| Component         | Purpose                                                                 |
|------------------|--------------------------------------------------------------------------|
| `output.tf`      | Outputs IDs of created VPC, subnet, and security group.                 |
| `provider.tf`    | Configures AWS provider with a dynamic region.                          |
| `variables.tf`   | Declares variables with default values for reuse across the project.    |
| `vpc.tf`         | Creates VPC infrastructure, including subnets, route tables, and security groups. |
| `set-variable.sh`| Script to dynamically replace variable values in Terraform files.       |

---

## Notes
- **Dependencies**: `output.tf` relies on resources defined in `vpc.tf`.
- **Customization**: The `set-variable.sh` script allows for flexible updates to infrastructure configurations.
- **Security**: The default security group allows HTTP (80), SSH (22), and ICMP traffic. Adjust as needed for
production environments.
