variable "aws_region" {
  type        = string
  description = "AWS region to deploy resources in"
  default     = "ap-south-1"
}

variable "project_name" {
  type        = string
  description = "Project name used for tagging and naming resources"
  default     = "statusboard"
}

variable "ami_id" {
  type        = string
  description = "AMI ID for the EC2 instance (Ubuntu 24.04 LTS recommended)"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type"
  default     = "t3.micro"
}

variable "root_volume_size" {
  type        = number
  description = "Root EBS volume size in GB"
  default     = 30
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key content to add to the EC2 instance"
}
