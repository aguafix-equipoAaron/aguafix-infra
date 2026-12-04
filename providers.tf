terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  # Todo lo que cree Terraform lleva estas etiquetas.
  # Sirven para comprobar que no hay infraestructura hecha a mano.
  default_tags {
    tags = {
      Project   = "AguaFix"
      Team      = "equipoAaron"
      ManagedBy = "Terraform"
    }
  }
}