# aguafix-infra

Infraestructura de AguaFix en AWS con Terraform: EC2 con Docker, security group,
key pair, bucket S3 de fotos y rol IAM. El user_data instala Docker, levanta la
API con Postgres y actualiza el dominio de No-IP.