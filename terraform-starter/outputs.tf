# ---------------------------------------------------------------------------
# TechSahel Lab — Outputs à compléter
#
# Ajoute les outputs qui te semblent utiles pour vérifier le déploiement.
# Par exemple : ID du VPC, des sous-réseaux, de l'EC2, endpoint RDS, nom du bucket S3.
# ---------------------------------------------------------------------------

// Exemple de squelette :

// output "vpc_id" {
//   description = "ID of the TechSahel VPC"
//   value       = aws_vpc.techsahel.id
// }

// output "app_server_id" {
//   description = "ID of TechSahel App Server"
//   value       = aws_instance.techsahel.id
// }

// output "rds_endpoint" {
//   description = "TechSahel RDS endpoint hostname"
//   value       = aws_db_instance.techsahel.address
// }

// output "s3_bucket" {
//   description = "S3 bucket containing TechSahel product images"
//   value       = aws_s3_bucket.techsahel.bucket
// }