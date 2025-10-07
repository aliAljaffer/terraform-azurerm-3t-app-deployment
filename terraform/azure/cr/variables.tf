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
variable "secrets" {
  type = map(string)
}
variable "subnet_cidrs" {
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
