variable "aws_region" {
  type        = string
  description = "AWS region where the instance is running"
  default     = "us-east-1"
}

variable "instance_id" {
  type        = string
  description = "Existing EC2 instance ID to reference"
}
