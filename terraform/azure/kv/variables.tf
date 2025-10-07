variable "rg_name" {
  type = string
}
variable "rg_location" {
  type = string
}
variable "tenant_id" {
  type      = string
  sensitive = true
}
variable "subnet_ids" {
  type = map(string)
}
variable "secrets" {
  type      = map(string)
  sensitive = true
}
variable "pe_subnet_id" {
  type = string
}
variable "vnet_ids" {
  type = map(string)
}
variable "author" {
  type        = string
  description = "Author of the resources"
}
variable "resource_prefix" {
  type        = string
  description = "Resource prefix to add to the names"
}
