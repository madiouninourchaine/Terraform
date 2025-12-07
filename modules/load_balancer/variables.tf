variable "vpc_id" {
  type        = string
  description = "VPC ID where the load balancer and target group will be created"
}

variable "subnet_ids" {
  type        = list(string)
  description = "List of public subnet IDs for the ALB"
}

variable "security_group_ids" {
  type        = list(string)
  description = "Security groups for the ALB"
}

variable "name" {
  type        = string
  description = "Name of the load balancer"
}

variable "tags" {
  type        = map(string)
  description = "Tags for the resources"
}
