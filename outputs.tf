output "public_ip" {
  description = "IP pública de la EC2 (cambia en cada apply)"
  value       = aws_instance.api.public_ip
}

# noip_hostname es sensitive, pero el hostname no es un secreto real:
# nonsensitive() deja que se imprima. Lo único sensible es la contraseña de No-IP.
output "api_url" {
  description = "URL raíz de la API con el dominio de No-IP"
  value       = nonsensitive("http://${var.noip_hostname}/")
}

output "api_base_url" {
  description = "URL base que usa el front"
  value       = nonsensitive("http://${var.noip_hostname}/api")
}

output "ssh_command" {
  description = "Comando para entrar al servidor"
  value       = nonsensitive("ssh -i ~/.ssh/aguafix_deploy ubuntu@${var.noip_hostname}")
}

output "bucket_name" {
  description = "Bucket de fotos creado por Terraform"
  value       = aws_s3_bucket.fotos.bucket
}