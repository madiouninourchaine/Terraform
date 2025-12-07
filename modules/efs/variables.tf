# modules/efs/variables.tf
variable "subnet_ids" {
  type        = list(string)
  description = "Liste des subnets privés pour monter EFS"
}

variable "security_group_ids" {
  type        = list(string)
  description = "Liste des security groups pour les mount targets"
}

variable "name" {
  type        = string
  description = "Nom de l'EFS"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Tags pour l'EFS"
}
