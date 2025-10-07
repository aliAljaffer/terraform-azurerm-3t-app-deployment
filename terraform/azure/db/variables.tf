variable "rg_name" {
  type = string
}
variable "rg_location" {
  type = string
}
variable "pe_subnet_id" {
  type = string
}
variable "vnet_ids" {
  type = map(string)
}
variable "db_password" {
  type        = string
  sensitive   = true
  description = "resource group location"
}
variable "db_admin" {
  type        = string
  sensitive   = true
  description = "resource group location"
}
variable "author" {
  type        = string
  description = "Name of the author"
  default     = "terraform"
}
variable "resource_prefix" {
  type        = string
  description = "Prefix for resources"
  default     = "devops-tf"
}
