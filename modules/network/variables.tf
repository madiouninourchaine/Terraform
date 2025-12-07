variable "region" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "Liste des CIDR des subnets publics"
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "Liste des CIDR des subnets privés"
}

variable "availability_zones" {
  type        = list(string)
  description = "Liste des AZ pour les subnets publics"
}

variable "allowed_ssh_cidr" {
  type = string
}

variable "project_name" {
  type = string
}

variable "env" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "vpc_id" {
  type        = string
  description = "ID of existing VPC (optional)"
  default     = null  # <- important pour prod
}
