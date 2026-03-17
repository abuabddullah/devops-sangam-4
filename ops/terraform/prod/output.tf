output "instance_id" {
  value       = data.aws_instance.prod.id
  description = "EC2 instance ID"
}

output "public_ip" {
  value       = data.aws_instance.prod.public_ip
  description = "Public IPv4 address of the EC2 instance"
}

output "public_dns" {
  value       = data.aws_instance.prod.public_dns
  description = "Public DNS name of the EC2 instance"
}
