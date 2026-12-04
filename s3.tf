resource "aws_s3_bucket" "fotos" {
  bucket        = var.bucket_name
  force_destroy = true
}

resource "aws_s3_bucket_ownership_controls" "fotos" {
  bucket = aws_s3_bucket.fotos.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "fotos" {
  bucket                  = aws_s3_bucket.fotos.id
  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = false
  restrict_public_buckets = false
}

locals {
  fotos_objetos = [for carpeta in ["reports", "repairs"] : "${aws_s3_bucket.fotos.arn}/${carpeta}/*"]
}

resource "aws_s3_bucket_policy" "lectura_fotos" {
  bucket = aws_s3_bucket.fotos.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = "*"
      Action    = "s3:GetObject"
      Resource  = local.fotos_objetos
    }]
  })
  depends_on = [aws_s3_bucket_public_access_block.fotos]
}
