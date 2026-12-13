variable "location" {
  type = string
}

variable "environment" {
  type = string
}

variable "gitbranch" {
  type = string
}

variable "tfstate_resource_group_name" {
  type = string
}

variable "tfstate_storage_account_name" {
  type = string
}

variable "tfstate_container_name" {
  type = string
}

variable "enable_storage_shared_key" {
  type    = bool
  default = false
}

variable "enable_resource_locks" {
  type    = bool
  default = false
}

variable "azdo_organization_name" {
  type = string
}

variable "azdo_organization_guid" {
  type = string
}

variable "azdo_project_name" {
  type = string
}

variable "azdo_service_connections" {
  type = map(string)
}
