variable "ARM_SUBSCRIPTION_ID" {
  type        = string
  description = "Azure RM sub ID"
}
variable "author" {
  type        = string
  description = "Author of the resources"
}
variable "resource_prefix" {
  type        = string
  description = "Resource prefix to add to the names"
}
variable "resource_group_location" {
  type        = string
  description = "Resource group location"
}
variable "resource_group_name" {
  type        = string
  description = "Resource group name"
}
variable "tenant_id" {
  type      = string
  sensitive = true
}
variable "secrets" {
  type      = map(string)
  sensitive = true
  default = {
    "example" = "secret"
  }
}
variable "admin_pswd" {
  type      = string
  sensitive = true
}
variable "db_admin" {
  type      = string
  sensitive = true
}
variable "db_password" {
  type      = string
  sensitive = true
}
