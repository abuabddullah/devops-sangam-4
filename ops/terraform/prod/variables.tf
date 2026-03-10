variable "hostinger_api_token" {
  type        = string
  description = "Hostinger API token"
  sensitive   = true

}

variable "plan" {
  type        = string
  description = "Hostinger VPS Plan"

}

variable "data_center_id" {
  type        = number
  description = "Hostinger data center that we want to use in this project"
}

variable "template_id" {
  type        = number
  description = "Hostinger template id that we want to use in this project"
}

variable "hostname" {
  type        = string
  description = "VPS hostname"
}

variable "root_password" {
  type        = string
  description = "Initial password"
  sensitive   = true
}
