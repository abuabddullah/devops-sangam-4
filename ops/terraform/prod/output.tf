output "available_plans" {
  value = data.hostinger_vps_plans.all.plans
}

output "available_data_centers" {
  value = data.hostinger_vps_data_centers.all.data_centers
}

output "available_templates" {
  value = data.hostinger_vps_templates.all.templates
}


output "vps_id" {
  value       = hostinger_vps.prod.id
  description = "Hostinger vps id"

}

output "vps_ip" {
  value       = hostinger_vps.prod.ipv4_address
  description = "public ipv4 hostinger"

}
