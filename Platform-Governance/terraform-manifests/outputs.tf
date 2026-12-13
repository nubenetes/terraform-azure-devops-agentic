output "management_group_ids" {
  description = "CAF-2026 Enterprise-Scale Management Group resource IDs"
  value       = module.caf_enterprise_scale.management_group_ids
}

output "management_group_names" {
  description = "CAF-2026 Enterprise-Scale Management Group canonical names"
  value       = module.caf_enterprise_scale.management_group_names
}

output "assigned_policy_ids" {
  description = "Management Group scoped Azure Policy assignment IDs"
  value       = module.caf_enterprise_scale.assigned_policy_ids
}
