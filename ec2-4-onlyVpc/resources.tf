# Define SSH key pair for our instances
resource "aws_key_pair" "default" {
  key_name = "mumbay21"
  public_key = "${file("${var.key_path}")}"

  tags = {
    Name        = "MyKeyPair"
    Environment = "Production"
    Owner       = "DevTeam"
  }
}

# Define webserver inside the public subnet
# Create the network interface
# Local variables for the VPC's attributes
locals {
  vpc_name    = "my-first-vpc"
}

data "terraform_remote_state" "vpc" {
  backend = "local"

  config = {
    path = "../onlyVpc/terraform.tfstate" # Relative path to the state file
  }
}

resource "aws_network_interface" "webserver" {
  count         = length(keys(local.ip_mapweb))

  subnet_id       = data.terraform_remote_state.vpc.outputs.public_subnet_id
  private_ips     = [local.ip_mapweb[count.index]]  # Use your IP mapping
  security_groups = [data.terraform_remote_state.vpc.outputs.default_security_group_id]

  # You can add multiple private IPs if needed
  private_ips_count = 1

  tags = {
    Name = "network-interface-${local.vpc_name}"
  }
}
# Update your EC2 instance to use the network interface
resource "aws_instance" "webserver" {
  count         = length(keys(local.ip_mapweb))

  ami           = var.ami
  instance_type = "t2.micro"
  key_name      = aws_key_pair.default.id
  user_data     = "${file("userdata.sh")},${file("userdata1.sh")}"

  # Use network_interface block instead of subnet_id and vpc_security_group_ids
  network_interface {
    network_interface_id = aws_network_interface.webserver[count.index].id
    device_index         = 0
  }

   tags = {
    Name = "webserver-${local.vpc_name}"
  }
}