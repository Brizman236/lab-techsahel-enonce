variable "aws_region" {
  description = "AWS Region for TechSahel Lab"
  type        = string
  default     = "eu-west-3"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR range for the TechSahel Lab VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "project_name" {
  description = "Project Name used for resource naming"
  type        = string
  default     = "TechSahel"
}

variable "az_a" {
  description = "First Availability Zone for TechSahel"
  type        = string
  default     = "eu-west-3a"
}

variable "az_b" {
  description = "Second Availability Zone for TechSahel"
  type        = string
  default     = "eu-west-3b"
}

// ---------------------------------------------------------------------------
// À compléter : variables pour les ARNs des secrets et du chemin SSM.
// Tu les rempliras après avoir créé les secrets manuellement (étape 7).
// ---------------------------------------------------------------------------

variable "catalog_app_user_secret_arn" {
  description = "ARN du secret Secrets Manager contenant les identifiants PostgreSQL de l'application"
  type        = string
  default     = "TODO: ARN du secret techsahel/production/database"
}

variable "flask_signing_key_arn" {
  description = "ARN du secret Secrets Manager contenant la clé de signature Flask"
  type        = string
  default     = "TODO: ARN du secret techsahel/production/flask"
}

variable "app_config_params" {
  description = "ARN du chemin des paramètres SSM (ex: arn:aws:ssm:eu-west-3:<compte>:parameter/techsahel/production/*)"
  type        = string
  default     = "TODO: ARN du chemin SSM /techsahel/production/*"
}

// ---------------------------------------------------------------------------
// À compléter : d'autres variables si tu en as besoin (AMI, type d'instance, etc.)
// ---------------------------------------------------------------------------