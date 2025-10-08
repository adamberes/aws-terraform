# Define AWS as our provider
provider "aws" {
  region = "${var.aws_region}"

}
#https://jee-appy.blogspot.com/2018/07/create-aws-infrastructure-with-terraform.html