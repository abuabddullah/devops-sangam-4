terraform {
  required_version = ">= 1.6.0, <2.0.0"

  required_providers {
    hostinger = {
      source  = "hostinger/hostinger"
      version = "0.1.22"
    }
  }
}

provider "hostinger" {
  api_token = var.hostinger_api_token
}


data "hostinger_vps_data_centers" "all" {}
data "hostinger_vps_plans" "all" {}
data "hostinger_vps_templates" "all" {}


resource "hostinger_vps" "prod" {
  plan           = var.plan
  data_center_id = var.data_center_id
  template_id    = var.template_id
  hostname       = var.hostname
  password       = var.root_password

}
