# EC2 Configuration
![](ec2.png)  

This configuration creating a EC2 instance based on the configuration in "onlyVpc" directory.

# Terraform Code Description

Below is a structured breakdown of the provided Terraform code, organized by file and component.

---

## 📄 [output.tf](./output.tf)

**Purpose**: Outputs the IP addresses of the webserver instances.

### Code
```hcl
output "instance_ipsweb" {
  value = local.ip_mapweb
}
```

### Explanation
- **`output` Block**: Defines an output variable named `instance_ipsweb`.
- **`value`**: References the local variable `ip_mapweb`, which contains a map of instance IP addresses.

---
## 📄 [provider.tf](./provider.tf)

**Purpose**: Configures the AWS provider.

### Code
```hcl
provider "aws" {
  region = "${var.aws_region}"
}
```

### Explanation
- **`provider` Block**: Specifies AWS as the cloud provider.
- **`region`**: Dynamically set using the `aws_region` variable, defaulting to `eu-central-1`.

---

## 📄 [resources.tf](./resources.tf)

**Purpose**: Defines AWS resources (key pair, network interface, EC2 instance) and local variables.

### Key Components

#### 🔐 `aws_key_pair` Resource
```hcl
resource "aws_key_pair" "default" {
  key_name = "mumbay21"
  public_key = "${file("${var.key_path}")}"
  tags = {
    Name        = "MyKeyPair"
    Environment = "Production"
    Owner       = "DevTeam"
  }
}
```

- **`key_name`**: Name of the SSH key pair.
- **`public_key`**: Reads the public key from the file path specified in `var.key_path`.
- **Tags**: Metadata for the key pair.

#### 🌐 `locals` Block
```hcl
locals {
  vpc_name    = "my-first-vpc"
  ip_mapweb = { for i in range(0, var.instance_configweb.num_instances) : tostring(i) =>
format("${var.instance_configweb.base_ip}.%d", var.instance_configweb.base_ipaddress + i) }
}
```

- **`vpc_name`**: Local variable for the VPC name.
- **`ip_mapweb`**: Dynamically generates a map of IP addresses for instances:
  - Base IP: `var.instance_configweb.base_ip` (e.g., `10.0.1`).
  - Starts from `var.instance_configweb.base_ipaddress` (e.g., `50`) and increments by the number of instances.

#### 📦 `data` Block (VPC State)
```hcl
data "terraform_remote_state" "vpc" {
  backend = "local"
  config = {
    path = "../onlyVpc/terraform.tfstate"
  }
}
```

- **`terraform_remote_state`**: Retrieves VPC-related outputs (e.g., `public_subnet_id`,
`default_security_group_id`) from a remote state file.

#### 🛠️ `aws_network_interface` Resource
```hcl
resource "aws_network_interface" "webserver" {
  count         = length(keys(local.ip_mapweb))
  subnet_id     = data.terraform_remote_state.vpc.outputs.public_subnet_id
  private_ips   = [local.ip_mapweb[count.index]]
  security_groups = [data.terraform_remote_state.vpc.outputs.default_security_group_id]
  tags = {
    Name = "network-interface-${local.vpc_name}"
  }
}
```

- **`count`**: Creates one network interface per instance defined in `ip_mapweb`.
- **`subnet_id`**: Uses the public subnet from the VPC state.
- **`private_ips`**: Assigns a private IP from the `ip_mapweb` map.
- **Tags**: Adds metadata to the network interface.

#### 💻 `aws_instance` Resource
```hcl
resource "aws_instance" "webserver" {
  count         = length(keys(local.ip_mapweb))
  ami           = var.ami
  instance_type = "t2.micro"
  key_name      = aws_key_pair.default.id
  user_data     = "${file("userdata.sh")},${file("userdata1.sh")}"
  network_interface {
    network_interface_id = aws_network_interface.webserver[count.index].id
    device_index         = 0
  }
  tags = {
    Name = "webserver-${local.vpc_name}"
  }
}
```

- **`count`**: Creates one instance per entry in `ip_mapweb`.
- **`ami`**: Uses the AMI specified in `var.ami`.
- **`key_name`**: Uses the `aws_key_pair` resource.
- **`user_data`**: Combines two scripts (`userdata.sh` and `userdata1.sh`) for instance initialization.
- **`network_interface`**: Attaches the previously created network interface.
- **Tags**: Adds metadata to the EC2 instance.

---

## 📄 [variable.tf](./variable.tf)

**Purpose**: Defines input variables and their defaults.

### Code
```hcl
variable "aws_region" {
  description = "Region for the VPC"
  default = "eu-central-1"
}

variable "vpc_cidr" {
  description = "CIDR for the VPC"
  default = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR for the public subnet"
  default = "10.0.1.0/24"
}

variable "ami" {
  description = "Amazon Linux AMI"
  default = "ami-05a2d2d0a1020fecd"
}

variable "key_path" {
  description = "SSH Public Key path"
  default = "/home/beres/.ssh/mumbay21.pub"
}

variable "instance_configweb" {
  type    = object({
    num_instances = number
    base_ip       = string
    base_ipaddress = number
  })
  default = {
    num_instances = 1
    base_ip       = "10.0.1"
    base_ipaddress = 50
  }
}
```

### Explanation
- **`aws_region`**: Default AWS region.
- **`vpc_cidr` / `public_subnet_cidr`**: CIDR blocks for the VPC and public subnet.
- **`ami`**: Default Amazon Linux AMI.
- **`key_path`**: Path to the SSH public key.
- **`instance_configweb`**: Object defining:
  - Number of instances.
  - Base IP address (e.g., `10.0.1.50`).

---

## 📄 [userdata.sh](./userdata.sh) and [userdata1.sh](./userdata1.sh)

**Purpose**: Custom scripts executed during instance initialization.

### [userdata.sh](./userdata.sh)
```bash
#!/bin/bash
# Installs Nginx, sets up time synchronization, and configures the web server.
```

### [userdata1.sh](./userdata1.sh)
```bash
#!/bin/bash
# Creates a user `beres`, sets up SSH keys, and configures passwordless sudo.
```

### Key Actions
- **`userdata.sh`**:
  - Installs and configures Nginx.
  - Sets up time synchronization using `chrony`.
- **`userdata1.sh`**:
  - Creates a user `beres` with password `beres`.
  - Adds an SSH private key and authorized keys.
  - Enables passwordless sudo for the `beres` user.

---

## 📌 Summary

| Component             | Purpose                                                                 |
|----------------------|--------------------------------------------------------------------------|
| `provider.tf`        | Configures AWS provider with region.                                     |
| `variables.tf`       | Defines input variables for region, AMI, SSH key, and IP configuration. |
| `resources.tf`       | Creates key pairs, network interfaces, and EC2 instances.               |
| `output.tf`          | Outputs the IP addresses of created instances.                          |
| `userdata.sh`/`.sh`  | Custom scripts for post-creation setup (Nginx, SSH, user permissions).  |

---

## 🚨 Notes
- **Dependencies**: The VPC state is pulled from `../onlyVpc/terraform.tfstate`, which must exist for the code to
work.
- **IP Allocation**: IPs are dynamically generated using the `base_ip` and `base_ipaddress` variables.
- **User Data**: Combines two scripts using a comma (`${file("userdata.sh")},${file("userdata1.sh")}`), which may
not be valid syntax in some Terraform versions. Ensure compatibility.
