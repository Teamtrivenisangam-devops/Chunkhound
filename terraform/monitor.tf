
resource "azurerm_log_analytics_workspace" "this" {
  name                = "${var.project_name}-${var.environment}-law"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

resource "azurerm_virtual_machine_extension" "monitor_agent" {
  name                       = "AzureMonitorLinuxAgent"
  virtual_machine_id         = azurerm_linux_virtual_machine.this.id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorLinuxAgent"
  type_handler_version       = "1.21"
  auto_upgrade_minor_version = true
  tags                       = var.tags
}

resource "azurerm_monitor_action_group" "this" {
  name                = "${var.project_name}-${var.environment}-ag"
  resource_group_name = azurerm_resource_group.this.name
  short_name          = "chalerts"
  tags                = var.tags

  email_receiver {
    name                    = "devops-team"
    
    email_address           = "suvisuvarna66@gmail.com" # replace with real distro list
  }
}

resource "azurerm_monitor_metric_alert" "vm_cpu" {
  name                = "${var.project_name}-${var.environment}-high-cpu"
  resource_group_name = azurerm_resource_group.this.name
  scopes              = [azurerm_linux_virtual_machine.this.id]
  description         = "Fires when the indexing VM is in trubel"
  severity            = 3

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 90
  }

  action {
    action_group_id = azurerm_monitor_action_group.this.id
  }

  tags = var.tags
}

