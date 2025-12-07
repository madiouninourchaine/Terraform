resource "aws_efs_file_system" "this" {
  creation_token = var.name
  tags           = merge(var.tags, { Name = var.name })
}

resource "aws_efs_mount_target" "this" {
  for_each = { for idx, subnet_id in var.subnet_ids : idx => subnet_id }

  file_system_id  = aws_efs_file_system.this.id
  subnet_id       = each.value
  security_groups = var.security_group_ids   # <- passé depuis prod
}
