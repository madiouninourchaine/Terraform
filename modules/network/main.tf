data "aws_availability_zones" "available" {}
# Crée un VPC uniquement si vpc_id n'est pas fourni
resource "aws_vpc" "main" {
  count      = var.vpc_id == null ? 1 : 0
  cidr_block = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(var.tags, {
    Name = "${var.project_name}-vpc-${var.env}"
  })
}

# Local pour vpc_id réel à utiliser
locals {
  vpc = var.vpc_id != null ? var.vpc_id : aws_vpc.main[0].id
}


# Public Subnets
resource "aws_subnet" "public" {
  count                   = length(var.public_subnet_cidrs)
  vpc_id                  = local.vpc  # ← utiliser local.vpc à la place
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = merge(var.tags, {
    Name = "${var.project_name}-public-${count.index}"
  })
}


# Private Subnets
resource "aws_subnet" "private" {
  for_each = { for idx, cidr in var.private_subnet_cidrs : idx => cidr }

  vpc_id            = local.vpc  # ← utiliser local.vpc
  cidr_block        = each.value
  availability_zone = element(data.aws_availability_zones.available.names, each.key)

  tags = merge(var.tags, {
    Name = "${var.project_name}-private-${each.key}"
  })
}


# Internet Gateway
resource "aws_internet_gateway" "gw" {
  vpc_id = local.vpc  # ← utiliser local.vpc

  tags = merge(var.tags, {
    Name = "${var.project_name}-igw"
  })
}


# Public Route Table
resource "aws_route_table" "public_rt" {
  vpc_id = local.vpc  # ← utiliser local.vpc

  tags = merge(var.tags, {
    Name = "${var.project_name}-public-rt"
  })
}


resource "aws_route" "public_route" {
  route_table_id         = aws_route_table.public_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.gw.id
}

resource "aws_route_table_association" "public_assoc" {
  count          = length(aws_subnet.public)
  route_table_id = aws_route_table.public_rt.id
  subnet_id      = aws_subnet.public[count.index].id
}

# Security Group
resource "aws_security_group" "main" {
  name        = "MyProject-sg"
  description = "Main security group"
  vpc_id      = local.vpc

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "MyProject-sg"
    env     = var.env
    project = var.project_name
  }

  lifecycle {
    # prevent_destroy = true  # <-- temporairement commenté pour éviter l'erreur
    ignore_changes  = [ingress, egress]
  }
}  # <-- Fermeture finale du resource block
