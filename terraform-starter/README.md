# Squelette Terraform — TechSahel Lab

Ce dossier contient des fichiers de départ avec des marqueurs `// TODO`. À toi de les compléter pour construire l'architecture décrite dans `docs/architecture-cible.md`.

## Comment utiliser

1. Lis d'abord `docs/architecture-cible.md` et `docs/demarche.md`.
2. Complète les fichiers ici en suivant les `// TODO`.
3. Crée les secrets et paramètres AWS manuellement avant d'appliquer (étape 7 de la démarche).
4. Remplace les valeurs `TODO` dans `variables.tf` par les ARNs de ton compte AWS.
5. Lance Terraform :

```bash
terraform init
terraform validate
terraform plan
terraform apply
```

## Conseils

- Tu peux tout mettre dans `main.tf`, ou séparer par domaine (`network.tf`, `security-groups.tf`, `iam.tf`, `ec2.tf`, `rds.tf`, `s3.tf`).
- Valide fréquemment avec `terraform validate` et `terraform plan`.
- Ne commite jamais de fichiers `.tfstate`, `*.tfvars` ou `.env`.

Ce squelette est volontairement incomplet : l'idée est que tu écrives le code toi-même, pas que tu copies un corrigé.