resource "aws_iam_role" "api" {
  name_prefix = "${var.project_name}-api-"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "subir_fotos" {
  name = "subir-fotos"
  role = aws_iam_role.api.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "s3:PutObject"
      Resource = local.fotos_objetos
    }]
  })
}

resource "aws_iam_instance_profile" "api" {
  name_prefix = "${var.project_name}-api-"
  role        = aws_iam_role.api.name
}
