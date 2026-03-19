terraform {
  required_version = ">= 1.6.0, <2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# --- Reference existing EC2 instance (no new resource created) ---
data "aws_instance" "prod" {
  instance_id = var.instance_id
}
