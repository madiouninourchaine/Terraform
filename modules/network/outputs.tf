output "vpc_id" {
  value       = local.vpc
  description = "ID du VPC utilisé"
}

output "public_subnet_ids" {
  value       = aws_subnet.public[*].id
  description = "Liste des subnets publics"
}

output "private_subnet_ids" {
  value       = values(aws_subnet.private)[*].id
  description = "Liste des subnets privés"
}


output "main_sg_id" {
  value       = aws_security_group.main.id
  description = "ID du security group principal"
}
