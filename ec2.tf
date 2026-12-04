# AMI más reciente de Ubuntu 24.04 (Noble) amd64, publicada por Canonical.
# Así nunca escribes un ID de AMI a mano y funciona en cualquier región.
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_key_pair" "deploy" {
  key_name   = "${var.project_name}-deploy"
  public_key = file(pathexpand(var.public_key_path))
}

resource "aws_instance" "api" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.deploy.key_name
  vpc_security_group_ids      = [aws_security_group.api.id]
  associate_public_ip_address = true

  # Rol de I4 (iam.tf): la API sube fotos a S3 sin llaves de AWS
  iam_instance_profile = aws_iam_instance_profile.api.name

  # IMDSv2 obligatorio y hop limit 2: sin el 2, el contenedor de Docker
  # no alcanza el servicio de metadatos y la API no encuentra las credenciales del rol.
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  # 8 GB se llenan con imágenes de Docker
  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    delete_on_termination = true
  }

  # Script de arranque de I4. Las llaves deben coincidir EXACTAMENTE con el contrato.

  user_data = templatefile("${path.module}/templates/user_data.sh.tftpl", {
    docker_image      = var.docker_image
    db_name           = var.db_name
    db_user           = var.db_user
    db_password       = var.db_password
    mailer_service    = var.mailer_service
    mailer_user       = var.mailer_user
    mailer_token      = var.mailer_token
    maintenance_email = var.maintenance_email
    aws_region        = var.aws_region
    bucket_name       = aws_s3_bucket.fotos.bucket # recurso de I4, no la variable
    noip_username     = var.noip_username
    noip_password     = var.noip_password
    noip_hostname     = var.noip_hostname
  })


  # El user_data solo corre en el primer arranque: si cambia, se recrea la instancia
  user_data_replace_on_change = true

  tags = {
    Name = "aguafix-api"
  }
}