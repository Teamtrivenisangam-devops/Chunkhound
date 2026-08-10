output "vm_public_ip" {
  description = "SSH into the ChunkHound VM using this IP"
  value       = azurerm_public_ip.vm.ip_address
}

output "vm_private_ip" {
  value = azurerm_network_interface.vm.private_ip_address
}

output "resource_group_name" {
  value = azurerm_resource_group.this.name
}

output "storage_account_name" {
  description = "Feed this into ansible group_vars / Jenkins env as ARTIFACT_STORAGE_ACCOUNT"
  value       = azurerm_storage_account.artifacts.name
}

output "artifact_container_name" {
  value = azurerm_storage_container.artifacts.name
}

output "log_analytics_workspace_id" {
  value = azurerm_log_analytics_workspace.this.workspace_id
}

