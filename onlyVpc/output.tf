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
