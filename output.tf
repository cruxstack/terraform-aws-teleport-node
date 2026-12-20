# ================================================================= teleport ===

output "teleport_version" {
  value       = module.this.enabled ? local.tp_version : ""
  description = "Teleport version on the cluster's stable upgrade channel."
}

output "teleport_config" {
  value       = local.tp_config
  description = "Teleport config written to the nodes."
}

output "security_group_id" {
  value       = module.security_group.id
  description = "ID of the nodes' security group."
}

output "security_group_name" {
  value       = module.security_group.name
  description = "Name of the nodes' security group."
}

