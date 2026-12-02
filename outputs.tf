
# VPC ID
output "vpc_id" {
  description = "ID of the DevOps VPC"
  value       = aws_vpc.devops_vpc.id
}

# Public Subnet ID
output "subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.devops_subnet.id
}

# Manager EC2 Instance
output "manager_instance_id" {
  description = "ID of the Manager EC2 instance"
  value       = aws_instance.manager.id
}

output "manager_public_ip" {
  description = "Public IP address of the Manager EC2 instance"
  value       = aws_instance.manager.public_ip
}

output "manager_private_ip" {
  description = "Private IP address of the Manager EC2 instance"
  value       = aws_instance.manager.private_ip
}

# Web EC2 Instance
output "web_instance_id" {
  description = "ID of the Web EC2 instance"
  value       = aws_instance.web.id
}

output "web_public_ip" {
  description = "Public IP address of the Web EC2 instance"
  value       = aws_instance.web.public_ip
}

output "web_private_ip" {
  description = "Private IP address of the Web EC2 instance"
  value       = aws_instance.web.private_ip
}

# Security Groups
output "manager_security_group_id" {
  description = "Manager security group ID"
  value       = aws_security_group.manager_sg.id
}

output "web_security_group_id" {
  description = "Web server security group ID"
  value       = aws_security_group.web_sg.id
}
