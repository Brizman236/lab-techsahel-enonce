# Démarche suggérée

Voici un ordre dans lequel tu peux construire l'infrastructure. C'est une suggestion, pas une contrainte : fais comme tu le sens.

## 1. Réseau (VPC, sous-réseaux, passerelle Internet)

Crée :
- Un VPC `10.0.0.0/16` avec DNS activé.
- Un sous-réseau public `10.0.1.0/24` (`eu-west-3a`) avec IP publique automatique.
- Deux sous-réseaux privés `10.0.2.0/24` et `10.0.4.0/24` (AZ différentes).
- Une Internet Gateway attachée au VPC.
- Une table de routage publique avec `0.0.0.0/0` vers l'IGW, associée au subnet public.
- Une table de routage privée sans route Internet, associée aux subnets privés.

## 2. Groupes de sécurité

- **SG EC2** : HTTP (TCP 80) entrant depuis `0.0.0.0/0`. Pas de SSH depuis Internet.
- **SG RDS** : PostgreSQL (TCP 5432) uniquement depuis le SG de l'EC2.

## 3. IAM (rôle EC2)

- Un rôle assumable par EC2 (`ec2.amazonaws.com`).
- Une instance profile associée.
- La politique gérée `AmazonSSMManagedInstanceCore` (pour Session Manager).
- Une politique inline pour lire les deux secrets dans Secrets Manager.
- Une politique inline pour lire les paramètres sous `/techsahel/production/*` dans SSM.

## 4. Instance EC2

- `t3.small` dans le subnet public, IP publique.
- AMI de ton choix (à paramétrer via une variable si tu veux).
- Groupe de sécurité EC2, instance profile IAM.
- IMDSv2 activé (`http_tokens = "required"`).
- Volume racine gp3, 8 Go, chiffré.

## 5. Base de données RDS

- Un `aws_db_subnet_group` avec les deux sous-réseaux privés.
- Une instance PostgreSQL `db.t3.micro`, base `product_catalog`, utilisateur `catalog_admin`.
- Mot de passe master géré par AWS (`manage_master_user_password = true`).
- Stockage gp3 chiffré, `publicly_accessible = false`, Single-AZ.
- Groupe de sécurité RDS.

## 6. Stockage S3

- Un bucket pour les images de produits.
- Chiffrement SSE-AES256 par défaut.
- Bucket policy : lecture publique (`s3:GetObject`) uniquement sur le préfixe `images/*`.

## 7. Secrets et paramètres (avant le `terraform apply`)

1. Lance le script `scripts/create-secrets.sh` pour créer dans **Secrets Manager** :
   - `techsahel/production/database`
   - `techsahel/production/flask`
2. Crée manuellement dans **SSM Parameter Store** sous `/techsahel/production/` :
   - `APP_ENV`, `APP_NAME`, `ASSET_BASE_URL`, `LOG_LEVEL`, `STORAGE_BACKEND`, `ITEMS_PER_PAGE`, `DB_HOST`, `DB_NAME`, `DB_PORT`, `DB_USER`.
3. Dans `variables.tf`, remplace les valeurs `TODO` par les ARNs réels des deux secrets et du chemin SSM (ton numéro de compte AWS est nécessaire).

## 8. Déploie

```bash
terraform init
terraform validate
terraform plan
terraform apply
```

Récupère les outputs : ID de l'EC2, endpoint RDS, nom du bucket S3.

## 9. Vérifie

- L'EC2 a une IP publique et tourne.
- RDS est privé (pas d'adresse IP publique).
- Tu peux ouvrir une session Session Manager vers l'EC2 (`aws ssm start-session`).
- Le bucket S3 est lisible en public sur `images/*` depuis un navigateur.
- Aucun fichier sensible n'est commité (pas de `.tfstate`, `.tfvars`, `.env`, mots de passe).

## Nettoyage (quand tu en as fini)

```bash
terraform plan -destroy
terraform destroy
```

⚠️ Cela supprime tout, y compris la base de données et ses données.