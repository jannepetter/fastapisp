variable "SUBSCRIPTION_ID" {
  type      = string
  sensitive = true
}

variable "location" {
  type      = string
  sensitive = true
}
variable "project_random" {
  type      = string
  sensitive = false
}
variable "app_name" {
  type      = string
  sensitive = false
}

variable "environment" {
  type      = string
  sensitive = false
}
variable "cae_subnet_address_space" {
  type      = string
  sensitive = false
}
variable "vnet_address_space" {
  type      = string
  sensitive = false
}
variable "cae_subnet_address_space" {
  type      = string
  sensitive = false
}
variable "default_subnet_address_space" {
  type      = string
  sensitive = false
}