# Checklist communautaire

Ce n'est pas une grille de notation, juste une liste de points pour t'auto-évaluer ou pour que quelqu'un de la communauté puisse jeter un œil à ton déploiement.

## Réseau
- [ ] VPC, sous-réseaux public/privés, Internet Gateway créés.
- [ ] Le subnet public a une route vers Internet, les privés non.
- [ ] Tu sais pourquoi l'EC2 est en public et RDS en privé.

## Sécurité réseau
- [ ] SG EC2 : HTTP (80) ouvert, pas de SSH depuis Internet.
- [ ] SG RDS : PostgreSQL (5432) uniquement depuis le SG EC2.
- [ ] RDS n'est pas accessible publiquement.

## IAM
- [ ] Rôle IAM sur l'EC2 avec instance profile.
- [ ] Politique SSM Managed Instance Core attachée.
- [ ] Politiques inline ciblées sur les ARNs des secrets et du chemin SSM.
- [ ] Pas de clés AWS permanentes sur l'instance.
- [ ] IMDSv2 activé.

## Compute
- [ ] EC2 déployée dans le subnet public avec IP publique.
- [ ] Volume racine chiffré.
- [ ] Pas de clé SSH configurée dans la ressource EC2.

## Base de données
- [ ] RDS PostgreSQL privé, Single-AZ, stockage chiffré.
- [ ] DB subnet group avec les deux sous-réseaux privés.

## Stockage
- [ ] Bucket S3 créé avec chiffrement SSE-AES256.
- [ ] Lecture publique uniquement sur le préfixe `images/*`.

## Déploiement
- [ ] Secrets Manager : deux secrets créés.
- [ ] SSM Parameter Store : paramètres sous `/techsahel/production/`.
- [ ] `terraform apply` réussi.
- [ ] Ouverture de session Session Manager vers l'EC2 fonctionnelle.
- [ ] Aucun fichier sensible commité (pas de `.tfstate`, `.tfvars`, `.env`, mots de passe).

Bon déploiement !