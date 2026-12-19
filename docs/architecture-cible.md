# Architecture cible — ce qu'on construit et pourquoi

Ce document décrit l'infrastructure AWS du lab TechSahel. Il ne se contente pas de lister les ressources : il explique aussi les **enjeux** et les **principes** derrière chaque choix, pour que tu comprennes le « pourquoi » et pas seulement le « quoi ».

---

## Vue d'ensemble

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

---

## Réseau (VPC)

| Composant | CIDR | AZ | Rôle |
|-----------|------|----|------|
| VPC | `10.0.0.0/16` | — | Réseau isolé pour le lab |
| Sous-réseau public | `10.0.1.0/24` | `eu-west-3a` | Héberge l'EC2 (accès Internet) |
| Sous-réseau privé A | `10.0.2.0/24` | `eu-west-3a` | RDS |
| Sous-réseau privé B | `10.0.4.0/24` | `eu-west-3b` | RDS (autre AZ pour le subnet group) |
| Internet Gateway | attachée au VPC | — | Sortie/entrée Internet pour le subnet public |

### Pourquoi cette segmentation ?

- **VPC dédié** : isole les ressources du lab du reste de ton compte. Ça facilite le nettoyage à la fin (`terraform destroy`).
- **Sous-réseau public pour l'EC2** : l'application doit recevoir du trafic HTTP depuis Internet, donc elle a besoin d'une IP publique et d'une route vers l'Internet Gateway.
- **Sous-réseaux privés pour RDS** : la base de données ne doit pas être joignable directement depuis Internet. C'est de la segmentation réseau, une couche de sécurité supplémentaire.
- **Deux sous-réseaux privés** : RDS demande un *DB subnet group* avec au moins deux sous-réseaux dans des AZ différentes. Ça prépare une éventuelle évolution Multi-AZ, sans activer le basculement automatique dans ce lab.
- **Pas de NAT Gateway** : les sous-réseaux privés n'ont pas besoin de sortir sur Internet dans ce scénario. RDS ne parle qu'avec l'EC2. Ça évite d'ajouter un composant et un coût inutile.

---

## Compute (EC2)

| Attribut | Valeur |
|----------|--------|
| Type | `t3.small` |
| Sous-réseau | Public |
| IP publique | Oui |
| Groupe de sécurité | HTTP (TCP 80) depuis `0.0.0.0/0` |
| IAM | Rôle avec accès SSM, Secrets Manager, Parameter Store |
| Volume racine | gp3, 8 Go, chiffré |
| IMDS | IMDSv2 requis (`http_tokens = "required"`) |
| Administration | AWS Systems Manager Session Manager (pas de SSH) |

### Pourquoi ces choix ?

- **IP publique sur l'EC2** : c'est le point d'entrée de l'application dans ce lab simplifié. En production plus mature, on mettrait souvent un Load Balancer devant.
- **Pas de SSH ouvert** : le port 22 sur Internet est une porte ouverte aux attaques par force brute. On administre l'instance via **Session Manager**, qui ouvre un canal chiffré sans port entrant SSH.
- **IMDSv2** : l'Instance Metadata Service fournit les credentials IAM temporaires à l'instance. La v2 ajoute un token de session, ce qui protège contre certains types d'attaques (SSRF). C'est une bonne pratique à activer systématiquement.
- **Rôle IAM + instance profile** : l'application sur EC2 a besoin d'accéder à AWS (Secrets Manager, SSM). Plutôt que de stocker des clés d'accès AWS sur le serveur (dangereux si fuite), l'instance assume un rôle et obtient des credentials temporaires via l'IMDS.
- **Volume chiffré** : protège les données au repos si le volume est snapshotté ou déplacé.

---

## Base de données (RDS)

| Attribut | Valeur |
|----------|--------|
| Moteur | `postgres` |
| Classe | `db.t3.micro` |
| Base | `product_catalog` |
| Utilisateur master | `catalog_admin` |
| Accès public | Non (`publicly_accessible = false`) |
| Groupe de sécurité | PostgreSQL (5432) uniquement depuis le SG de l'EC2 |
| Stockage | gp3, 20 Go, chiffré, extensible à 50 Go |
| Mode | Single-AZ |
| Sauvegarde | Rétention 1 jour |

### Pourquoi ?

- **RDS privé** : une base de données contient des données sensibles. L'exposer sur Internet serait une faille majeure.
- **SG RDS limité au SG EC2** : même à l'intérieur du VPC, seule l'application doit pouvoir parler à la base. Principe du moindre privilège réseau.
- **Single-AZ** : Multi-AZ double approximativement le coût. Pour un lab d'apprentissage, c'est suffisant. Conscientise-toi simplement qu'en cas de panne de la zone, la base est indisponible.
- **Chiffrement stockage RDS** : protège les fichiers de la base sur disque.
- **Mot de passe géré par AWS** : AWS stocke le mot de passe master dans Secrets Manager, tu ne le manipules pas en clair dans Terraform.

---

## Stockage d'images (S3)

| Attribut | Valeur |
|----------|--------|
| Bucket | `techsahel-bucket-product-images` |
| Chiffrement | SSE-AES256 par défaut |
| Accès public | Lecture (`s3:GetObject`) uniquement sur `images/*` |

### Pourquoi S3 pour les images ?

Une base de données relationnelle n'est pas faite pour stocker efficacement des gros fichiers binaires. S3 est le service adapté. La base de données garde juste l'URL ou le nom de l'image.

### Pourquoi lecture publique uniquement sur `images/*` ?

Les images doivent s'afficher dans le navigateur des visiteurs sans authentification. La bucket policy autorise `s3:GetObject` sur ce préfixe pour tout le monde. Mais ce préfixe ne doit contenir que des images publiques — jamais de secrets, factures ou documents internes.

---

## Secrets et configuration

| Stockage | Contenu | Rôle |
|----------|---------|------|
| **Secrets Manager** | `techsahel/production/database` (identifiants PostgreSQL) | Données sensibles |
| **Secrets Manager** | `techsahel/production/flask` (clé de signature Flask) | Données sensibles |
| **SSM Parameter Store** | `/techsahel/production/*` | Configuration non sensitive (`APP_ENV`, `DB_HOST`, etc.) |

### Pourquoi séparer secrets et configuration ?

- **Configuration (SSM)** : valeurs non sensibles qui varient selon l'environnement (niveau de log, URL d'assets, etc.).
- **Secrets (Secrets Manager)** : mots de passe et clés cryptographiques. Chiffrement automatique, rotation possible, contrôle d'accès granulaire.

### Pourquoi via le rôle IAM de l'EC2 ?

L'application Flask lit sa config et ses secrets au démarrage en utilisant le rôle IAM de l'instance. Aucun mot de passe n'est écrit dans un fichier `.env` ni dans le code.

> Attention : les ARNs des secrets et du chemin SSM dépendent de ton compte AWS. Ils ne sont pas créés par Terraform dans ce lab (à faire manuellement avant `apply`, voir la démarche).

---

## Administration de l'instance

On utilise **AWS Systems Manager Session Manager** pour administrer l'EC2 sans exposer SSH.

Conditions :
- Rôle IAM adapté sur l'instance (`AmazonSSMManagedInstanceCore`).
- Agent SSM installé sur l'instance (présent par défaut sur la plupart des AMI Amazon Linux / Ubuntu).
- Connectivité vers les endpoints SSM (depuis le subnet public, l'accès Internet via l'IGW suffit).

---

## Flux d'une requête utilisateur

1. Navigateur → IP publique EC2, port 80 (HTTP).
2. Nginx reçoit la requête.
3. Nginx transmet à Gunicorn sur `127.0.0.1:8000`.
4. Gunicorn exécute Flask.
5. Flask lit sa config depuis SSM et ses secrets depuis Secrets Manager (via le rôle IAM).
6. Flask consulte PostgreSQL (RDS privé, port 5432) pour les données.
7. Les images sont chargées directement par le navigateur depuis S3 (URL publiques).

**Note :** Le trafic public est en HTTP, pas HTTPS. Pas de certificat TLS dans ce lab. En production, il faudrait ajouter HTTPS (Load Balancer + ACM, ou Certbot sur l'EC2).

---

## Limites assumées

Ce lab est fait pour apprendre, pas pour la production en l'état :

| Composant | Dans le lab | En production, il faudrait… |
|-----------|-------------|------------------------------|
| EC2 | Une seule instance `t3.small` | Auto Scaling + Load Balancer + plusieurs AZ |
| RDS | Single-AZ | Multi-AZ avec basculement automatique |
| Chiffrement en transit | HTTP uniquement | HTTPS (TLS) |
| Sauvegardes RDS | 1 jour | Rétention adaptée, tests de restauration |
| Protection suppression | Désactivée | `deletion_protection = true` |
| État Terraform | Local | Backend distant (S3 + DynamoDB) verrouillé |
| Monitoring | Aucun | CloudWatch, alarmes, logs centralisés |
