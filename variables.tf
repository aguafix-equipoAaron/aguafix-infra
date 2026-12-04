# ---------- Generales ----------
variable "aws_region" {
  description = "Región de AWS (la misma del parcial 2)"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefijo para nombrar recursos"
  type        = string
  default     = "aguafix"
}

variable "instance_type" {
  description = "Tipo de EC2. Debe ser x86 (amd64): la imagen Docker se construye para amd64"
  type        = string
  default     = "t3.micro"

  validation {
    condition     = !startswith(var.instance_type, "t4g")
    error_message = "No uses instancias t4g (ARM): la imagen es amd64."
  }
}

variable "public_key_path" {
  description = "Ruta a la llave pública SSH de despliegue (.pub)"
  type        = string
}

variable "bucket_name" {
  description = "Nombre global y en minúsculas del bucket de fotos"
  type        = string
  default     = "aguafix-amg-fotos"
}

variable "docker_image" {
  description = "Imagen de la API en Docker Hub"
  type        = string
  default     = "aaronmartinezg/aguafix-api:latest"
}

# ---------- Base de datos ----------
variable "db_name" {
  description = "Nombre de la base de datos de Postgres"
  type        = string
  default     = "leaksdb"
}

variable "db_user" {
  description = "Usuario de Postgres"
  type        = string
  default     = "postgres"
}

variable "db_password" {
  description = "Contraseña de Postgres en el servidor"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_password) >= 12
    error_message = "db_password debe tener al menos 12 caracteres."
  }
}

# ---------- Correo ----------
variable "mailer_service" {
  description = "Servicio de Nodemailer"
  type        = string
  default     = "gmail"
}

variable "mailer_user" {
  description = "Cuenta de Gmail que envía los avisos"
  type        = string
  sensitive   = true
}

variable "mailer_token" {
  description = "Contraseña de aplicación de Gmail"
  type        = string
  sensitive   = true
}

variable "maintenance_email" {
  description = "Correo de la cuadrilla que recibe los reportes"
  type        = string
  sensitive   = true
}

# ---------- No-IP ----------
variable "noip_username" {
  description = "Usuario de la DDNS Key de No-IP"
  type        = string
  sensitive   = true
}

variable "noip_password" {
  description = "Contraseña de la DDNS Key de No-IP"
  type        = string
  sensitive   = true
}

variable "noip_hostname" {
  description = "Hostname de No-IP, sin http:// (ej. aguafix-equipoN.ddns.net)"
  type        = string
  sensitive   = true
}