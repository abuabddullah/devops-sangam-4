output "instance_id" {
  value       = aws_instance.prod.id
  description = "EC2 instance ID"
}

output "public_ip" {
  value       = aws_instance.prod.public_ip
  description = "Public IPv4 address of the EC2 instance"
}

output "public_dns" {
  value       = aws_instance.prod.public_dns
  description = "Public DNS name of the EC2 instance"
}

output "security_group_id" {
  value       = aws_security_group.prod.id
  description = "Security group ID"
}
