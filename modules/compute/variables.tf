variable "subnet_id" {
  type = string
  description = "The subnet where the EC2 instance will be launched"
}


variable "ami" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "vpc_id" {
  type = string
  description = "ID of the VPC"
}
variable "project_name" {
  type        = string
  description = "Name of the project used for tagging"
}

variable "env" {
  type        = string
  description = "Environment (dev, staging, prod)"
}
variable "tags" {
  type = map(string)
}
variable "instance_count" {
  description = "Nombre d'instances EC2 à créer"
  type        = number
  default     = 2
}

variable "vpc_security_group_ids" {
  description = "Liste des IDs des security groups à attacher aux instances"
  type        = list(string)
}
