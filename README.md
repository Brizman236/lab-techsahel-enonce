# Lab TechSahel — Infrastructure AWS avec Terraform

Salut !

Ce dépôt contient l'énoncé d'un lab que j'ai réalisé pour déployer sur AWS l'infrastructure d'une application de catalogue de produits (appelée **TechSahel**, entreprise fictive sénégalaise). L'application est un monolithe Flask ; le code source est dans un dépôt à part, ici on s'occupe uniquement de l'infrastructure.

**L'idée :** si tu veux, tu peux essayer de reconstruire cette infrastructure toi-même avec Terraform. Ce dépôt te donne :

- une description de l'architecture cible et des raisons derrière chaque choix,
- des squelettes de fichiers Terraform à compléter (`terraform-starter/`),
- un script pour créer les secrets avant le déploiement,
- quelques points de vigilance sécurité.

Aucune note, aucun examen : c'est juste pour pratiquer et s'entraider. N'hésite pas à poser des questions ou à proposer des améliorations.

## Ce que tu vas déployer

```
Internet
   |
   v
Internet Gateway
   |
   v
Sous-réseau public (10.0.1.0/24)
   |
   v
EC2 : Nginx + Gunicorn + Flask
   |                         |
   |                         +----> Amazon S3  (images produit, préfixe images/ en lecture publique)
   |
   +----> Sous-réseaux privés RDS (10.0.2.0/24 et 10.0.4.0/24)
   |       |
   |       +----> Amazon RDS for PostgreSQL (privé, Single-AZ)
   |
   +----> AWS Systems Manager  (gestion de l'instance, pas de SSH)
   |
   +----> AWS Secrets Manager  (identifiants DB, clé Flask)
```

## Prérequis

- Un compte AWS (région `eu-west-3` / Paris).
- AWS CLI configuré (`aws sts get-caller-identity` doit fonctionner).
- Terraform >= 1.5.0.

## Comment démarrer

1. Lis `docs/architecture-cible.md` pour comprendre ce qu'on construit et pourquoi.
2. Lis `docs/demarche.md` pour avoir une idée de l'ordre dans lequel faire les choses.
3. Complète les fichiers de `terraform-starter/` (ils contiennent des marqueurs `// TODO`).
4. Crée les secrets et paramètres AWS manuellement (voir `docs/demarche.md`, étape 7).
5. Lance Terraform :

```bash
cd terraform-starter
terraform init
terraform validate
terraform plan
terraform apply
```

## Ce que je ne couvre pas dans ce lab (par choix)

- Pas de HTTPS (juste du HTTP public).
- Pas de haute disponibilité (une seule EC2, RDS en Single-AZ).
- Pas de Load Balancer.
- État Terraform stocké en local.

Ce sont des choix délibérés pour garder le lab simple. Si tu veux aller plus loin, c'est exactement le genre de choses qu'on peut ajouter ensuite.

## Dépôt original (corrigé)

L'infrastructure complète et déployable se trouve dans le dépôt `techsahel-infrastructure`. Tu peux t'en inspirer ou le comparer avec ce que tu as construit, mais essaie de ne pas copier-coller si tu veux vraiment apprendre.

Bon lab !