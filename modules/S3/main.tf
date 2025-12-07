resource "random_id" "bucket_suffix" {
  byte_length = 4  # longueur de 4 octets, génère un hex aléatoire
}

resource "aws_s3_bucket" "bucket" {
  bucket = lower(replace("${var.name}-${random_id.bucket_suffix.hex}", "_", "-"))

  tags = merge(var.tags, { Name = var.name })
}
