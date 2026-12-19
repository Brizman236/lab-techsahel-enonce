# ---------------------------------------------------------------------------
# TechSahel Lab — Squelette Terraform à compléter
#
# Ce fichier est volontairement incomplet. À toi de déclarer (ou de répartir
# dans plusieurs fichiers .tf) l'ensemble des ressources de l'architecture
# décrite dans docs/architecture-cible.md.
#
# Tu peux créer des fichiers séparés par domaine :
#   network.tf, security-groups.tf, iam.tf, ec2.tf, rds.tf, s3.tf
# ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// 1 — Réseau
// TODO : aws_vpc, aws_subnet (public + 2 privés), aws_internet_gateway,
//        aws_route_table (public et privé), aws_route_table_association
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// 2 — Groupes de sécurité
// TODO : aws_security_group pour l'EC2 (HTTP entrant, pas de SSH)
//        aws_security_group pour RDS (PostgreSQL depuis SG EC2 uniquement)
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// 3 — IAM
// TODO : aws_iam_role (assumable par ec2.amazonaws.com),
//        aws_iam_instance_profile,
//        aws_iam_role_policy_attachment (AmazonSSMManagedInstanceCore),
//        aws_iam_role_policy pour la lecture des secrets,
//        aws_iam_role_policy pour la lecture des paramètres SSM
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// 4 — Compute EC2
// TODO : aws_instance (t3.small, subnet public, IP publique, profil IAM,
//        IMDSv2, volume racine chiffré gp3 8 Go)
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// 5 — Base de données RDS
// TODO : aws_db_subnet_group (2 subnets privés),
//        aws_db_instance (postgres, db.t3.micro, privé, Single-AZ, chiffré)
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// 6 — Stockage S3
// TODO : aws_s3_bucket, aws_s3_bucket_public_access_block,
//        aws_s3_bucket_policy (lecture publique sur images/* uniquement),
//        aws_s3_bucket_server_side_encryption_configuration
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// TODO : Utilise les variables déclarées dans variables.tf pour les ARNs
//        des secrets et du chemin SSM dans tes politiques IAM.
// ---------------------------------------------------------------------------