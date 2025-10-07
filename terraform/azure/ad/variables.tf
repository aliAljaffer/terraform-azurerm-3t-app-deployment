variable "rg_name" {
  type = string
}
variable "rg_location" {
  type = string
}
variable "kv_id" {
  type      = string
  sensitive = true
}
variable "cr_id" {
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
