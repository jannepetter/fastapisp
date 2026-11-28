
variable "app_name" {
  description = "The name of the application"
  type        = string
  default     = "mytestprjsp"
}

variable "environments" {
  description = "List of environment configurations with all required values"
  type = list(object({
    environment                  = string
    location                     = string
    vnet_address_space           = string
    cae_subnet_address_space     = string
    default_subnet_address_space = string
  }))
  default = [
    {
      environment                  = "testing"
      location                     = "swedencentral"
      vnet_address_space           = "10.99.0.0/16"
      cae_subnet_address_space     = "10.99.8.0/21"
      default_subnet_address_space = "10.99.0.0/24"
    }
  ]
}
module "base" {
  for_each                     = { for env in var.environments : env.environment => env }
  source                       = "../module_base"
  SUBSCRIPTION_ID              = var.SUBSCRIPTION_ID
  location                     = each.value.location
  app_name                     = var.app_name
  project_random               = "1122"
  vnet_address_space           = each.value.vnet_address_space
  cae_subnet_address_space     = each.value.cae_subnet_address_space
  default_subnet_address_space = each.value.default_subnet_address_space
  environment                  = each.value.environment
}