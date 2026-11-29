data "azurerm_resource_group" "rg" {
  name = "rg-${var.app_name}-${var.environment}-${var.location}"
}

data "azurerm_container_registry" "acr" {
  name                = "acr${var.app_name}${var.project_random}"
  resource_group_name = data.azurerm_resource_group.rg.name
}
data "azurerm_subscription" "current" {
  subscription_id = var.SUBSCRIPTION_ID
}

data "azurerm_subnet" "cae_subnet" {
  name                 = "cae-subnet"
  virtual_network_name = "vnet-${var.app_name}-${var.environment}-${var.location}"
  resource_group_name  = data.azurerm_resource_group.rg.name
}

data "azuread_application_published_app_ids" "well_known" {}

data "azuread_service_principal" "msgraph" {
  client_id = data.azuread_application_published_app_ids.well_known.result["MicrosoftGraph"]
}

resource "azurerm_container_app_environment" "cont_app_env" {
  name                     = "cae-${var.app_name}-${var.environment}-${var.location}"
  location                 = var.location
  resource_group_name      = data.azurerm_resource_group.rg.name
  infrastructure_subnet_id = data.azurerm_subnet.cae_subnet.id

  lifecycle {
    ignore_changes = [infrastructure_subnet_id]
  }
}
resource "azurerm_user_assigned_identity" "containerapp" {
  location            = var.location
  name                = "containerappidentity-${var.app_name}-${var.environment}-${var.location}"
  resource_group_name = data.azurerm_resource_group.rg.name
}
resource "azurerm_role_assignment" "containerapp" {
  scope                = data.azurerm_container_registry.acr.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_user_assigned_identity.containerapp.principal_id
}

resource "azurerm_container_app" "ca" {
  name                         = "ca-${var.app_name}-${var.environment}"
  container_app_environment_id = azurerm_container_app_environment.cont_app_env.id
  resource_group_name          = data.azurerm_resource_group.rg.name
  revision_mode                = "Single"
  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.containerapp.id]
  }

  registry {
    server   = data.azurerm_container_registry.acr.login_server
    identity = azurerm_user_assigned_identity.containerapp.id
  }

  template {
    container {
      name   = "${var.app_name}-${var.environment}-${var.location}"
      image  = "${data.azurerm_container_registry.acr.login_server}/server:test"
      cpu    = var.cpu
      memory = var.memory
      env {
        name  = "AZURE_CLIENT_ID"
        value = azurerm_user_assigned_identity.containerapp.client_id
      }
      env {
        name  = "TENANT_ID"
        value = data.azurerm_subscription.current.tenant_id
      }
    }
    min_replicas = var.min_replicas
    max_replicas = var.max_replicas
  }
  depends_on = [
    azurerm_user_assigned_identity.containerapp
  ]
  ingress {
    external_enabled = true
    target_port      = 5000
    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }
}

output "container_app_url" {
  value       = azurerm_container_app.ca.ingress[0].fqdn
  description = "The URL of the Azure Container App"
}

resource "azuread_application" "my_app" {
  display_name     = "app-${var.app_name}-${var.environment}-${var.location}"
  sign_in_audience = "AzureADMyOrg"

# not needed if the identity is assigned the role instead of the app sp. The option 1 conf
  # required_resource_access {
  #   resource_app_id = data.azuread_service_principal.msgraph.client_id

  #   resource_access {
  #     id   = data.azuread_service_principal.msgraph.app_role_ids["Sites.Selected"]
  #     type = "Role"
  #   }
  # }

  web {
    redirect_uris = ["https://${azurerm_container_app.ca.ingress[0].fqdn}/.auth/login/aad/callback"]

    implicit_grant {
      access_token_issuance_enabled = false
      id_token_issuance_enabled     = true
    }
  }
}

resource "azuread_service_principal" "my_app" {
  client_id = azuread_application.my_app.client_id
  app_role_assignment_required = true
  feature_tags {
    enterprise = true
  }
}

# Option1: The app sp assingment for site
# resource "azuread_app_role_assignment" "sites_selected" {
#   app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["Sites.Selected"]
#   principal_object_id = azuread_service_principal.my_app.object_id
#   resource_object_id  = data.azuread_service_principal.msgraph.object_id
# }

# Option2: Entire site. Still better than accepting all sites.
# resource "azuread_app_role_assignment" "managed_identity_sites_selected" {
#   app_role_id = data.azuread_service_principal.msgraph.app_role_ids["Sites.Selected"]

#   # Managed Identity's service principal object ID
#   principal_object_id = azurerm_user_assigned_identity.containerapp.principal_id
#   resource_object_id = data.azuread_service_principal.msgraph.object_id
# }

# Option3: Only selected files and folders
resource "azuread_app_role_assignment" "managed_identity_files_selected" {
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["Files.SelectedOperations.Selected"]
  principal_object_id = azurerm_user_assigned_identity.containerapp.principal_id
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}

resource "azapi_resource_action" "my_app_auth" {
  type        = "Microsoft.App/containerApps/authConfigs@2024-03-01"
  resource_id = "${azurerm_container_app.ca.id}/authConfigs/current"
  method      = "PUT"
  body = {
    location = var.location
    properties = {
      globalValidation = {
        redirectToProvider          = "azureactivedirectory"
        unauthenticatedClientAction = "RedirectToLoginPage"
      }
      identityProviders = {
        azureActiveDirectory = {
          registration = {
            clientId     = azuread_application.my_app.client_id
            openIdIssuer = "https://sts.windows.net/${data.azurerm_subscription.current.tenant_id}/v2.0"
          }
          validation = {
            defaultAuthorizationPolicy = {
              allowedApplications = [
                azuread_application.my_app.client_id
              ]
            }
          }
        }
      }
      platform = {
        enabled = true
      }
    }
  }
}