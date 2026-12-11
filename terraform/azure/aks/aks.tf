variable "aks_nodes" {
	description = "number of worker nodes"
	type 		= number
}

variable "aks_version" {
	description ="AKS K8S Version"
  type		= string
}

variable "run_everywhere" {
   description = "content of run_everywhere"
   type = string
   default = "echo \"no run_everywhere set\""
}

variable "aksclusters" {
	description = "map of clusternumber & machine_type"
	type 		= map
}

data "azurerm_kubernetes_service_versions" "current" {
  location = azurerm_resource_group.rg.location
  version_prefix = var.aks_version
}

resource "azurerm_kubernetes_cluster" "aks" {
  for_each            = var.aksclusters
  name                = format("%s-%s-%s",var.name_prefix,var.config_name, each.key)
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  dns_prefix          = format("aks-%s",each.key)
  kubernetes_version  = data.azurerm_kubernetes_service_versions.current.latest_version

  default_node_pool {
    name       = "default"
    node_count = var.aks_nodes
    vm_size    = each.value
    tags       = var.azure_tags
    node_labels = {
      "portworx.io/provision-storage-node"="unsafe"
    }
  }

  node_provisioning_profile {
    default_node_pools = "Auto"
  }

  identity {
    type = "SystemAssigned"
  }

  tags                = var.azure_tags
}

//output "client_certificate" {
//  value     = azurerm_kubernetes_cluster.example.kube_config.0.client_certificate
//  sensitive = true
//}

/*
output "kube_config" {
  for_each            = var.aksclusters
  value = azurerm_kubernetes_cluster.aks[each.key].kube_config_raw
  //sensitive = true
}
*/
