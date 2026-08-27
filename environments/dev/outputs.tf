output "vpc_id" {
  description = "Dev VPC ID"
  value       = module.vpc.vpc_id
}

output "public_subnet_id" {
  description = "Dev public subnet ID"
  value       = module.vpc.public_subnet_id
}

output "private_subnet_id" {
  description = "Dev private subnet ID"
  value       = module.vpc.private_subnet_id
}

output "ec2_instance_id" {
  description = "Dev EC2 instance ID"
  value       = module.ec2.instance_id
}

output "ec2_public_ip" {
  description = "Dev EC2 public IP"
  value       = module.ec2.public_ip
}

output "ec2_public_dns" {
  description = "Dev EC2 public DNS"
  value       = module.ec2.public_dns
}

output "iam_role_name" {
  description = "Dev IAM role"
  value       = module.iam.role_name
}