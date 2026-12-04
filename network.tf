# VPC por defecto de la región (no se crea, solo se lee)
data "aws_vpc" "default" {
  default = true
}

resource "aws_security_group" "api" {
  name        = "${var.project_name}-api-sg"
  description = "SSH y HTTP para la API de AguaFix"
  vpc_id      = data.aws_vpc.default.id

  # SSH abierto: los runners de GitHub Actions cambian de IP en cada ejecución.
  # Ubuntu en EC2 solo acepta llave, no contraseña.
  ingress {
    description = "SSH (GitHub Actions y equipo)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP de la API"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Salida libre: Docker Hub, No-IP, S3 y Gmail
  egress {
    description = "Todo el trafico de salida"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-api-sg"
  }
}