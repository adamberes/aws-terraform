# Output the VPC ID
output "vpc_id" {
  description = "The ID of the VPC"
  value       = local.vpc_id
}

# Output the ALB DNS name
output "alb_dns_name" {
  description = "The DNS name of the Application Load Balancer"
  value       = aws_lb.web_alb.dns_name
}

# Output the instance IDs
output "instance_ids" {
  description = "The IDs of the EC2 instances"
  value       = concat(
    [for inst in aws_instance.web_instances_a : inst.id],
    [for inst in aws_instance.web_instances_b : inst.id]
  )
}