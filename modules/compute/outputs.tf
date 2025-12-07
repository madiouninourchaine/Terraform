# outputs.tf du module compute
output "instance_ids" {
  description = "Liste des IDs des instances EC2"
  value       = aws_instance.vm[*].id
}

output "public_ips" {
  description = "Liste des IP publiques des instances EC2"
  value       = aws_instance.vm[*].public_ip
}
