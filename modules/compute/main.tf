#provider "aws" {}
# Security Group
# resource "aws_security_group" "ec2_sg" {
#   name        = "ec2-sg"
#   description = "Allow SSH and HTTP"
#   vpc_id      = var.vpc_id
#
#   ingress {
#     from_port   = 22
#     to_port     = 22
#     protocol    = "tcp"
#     cidr_blocks = ["0.0.0.0/0"]
#   }
#
#   ingress {
#     from_port   = 80
#     to_port     = 80
#     protocol    = "tcp"
#     cidr_blocks = ["0.0.0.0/0"]
#   }
#
#   egress {
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#   }
#
#   tags = {
#     Name = "ec2-sg"
#   }
# }


resource "aws_instance" "vm" {
  count                     = var.instance_count
  ami                       = var.ami
  instance_type             = var.instance_type
  subnet_id                 = var.subnet_id
  vpc_security_group_ids    = var.vpc_security_group_ids
  associate_public_ip_address = true

  tags = merge(var.tags, {
    Name    = "${var.project_name}-ec2-${count.index + 1}"
    project = var.project_name
    env     = var.env
  })

  lifecycle {
    ignore_changes = [vpc_security_group_ids]
  }
}


