resource "aws_db_subnet_group" "this" {
  name       = lower("${var.name}-subnet-group")
  subnet_ids = var.subnet_ids

  tags = merge(var.tags, { Name = "${var.name}-subnet-group" })
}

resource "aws_db_instance" "this" {
  identifier             = lower(replace(var.name, "_", "-"))
  engine                 = "postgres"
  instance_class         = var.instance_class
  allocated_storage      = var.allocated_storage
  username               = var.username
  password               = var.password
  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = var.security_group_ids  # <- passé depuis prod
  skip_final_snapshot    = true

  tags = merge(var.tags, { Name = var.name })
}
