variable "aws_region" {
  description = "Region for the VPC"
  default = "eu-central-1"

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

locals {
  ip_mapweb = { for i in range(0, var.instance_configweb.num_instances) : tostring(i) => format("${var.instance_configweb.base_ip}.%d", var.instance_configweb.base_ipaddress + i) }
}

variable "ami" {
  description = "Amazon Linux AMI"
  default = "ami-05a2d2d0a1020fecd"
}

variable "key_path" {
  description = "SSH Public Key path"
  default = "C:\\Users\\info\\.ssh/mumbay21.pub"
}
