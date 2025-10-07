variable "rg_name" {
  type = string
}
variable "admin_pswd" {
  type      = string
  sensitive = true
}
variable "rg_location" {
  type = string
}
variable "author" {
  type        = string
  description = "Author of the resources"
}
variable "resource_prefix" {
  type        = string
  description = "Resource prefix to add to the names"
}
variable "subnet_ppln_id" {
  type = string
}
variable "registry_name" {
  type = string
}
variable "ansible_repo_url" {
  type = string
}
variable "backend_url" {
  type = string
}
variable "DB_PORT" {
  type = string
}
variable "DB_HOST" {
  type = string
}
variable "kvault_name" {
  type = string
}
variable "subnet_ids" {
  type = map(string)
}
variable "vnet_ids" {
  type = map(string)
}
