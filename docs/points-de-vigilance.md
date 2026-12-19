# Points de vigilance (sécurité et bonnes pratiques)

Ce n'est pas une liste de règles imposées, juste des choses auxquelles faire attention si tu veux que le lab soit propre et sécurisé.

- **Réseau** : pas de règle SSH (TCP 22) depuis Internet sur le SG de l'EC2. RDS reste privé (`publicly_accessible = false`). PostgreSQL accessible uniquement depuis le SG de l'EC2.
- **IAM** : utilise un rôle IAM sur l'EC2, pas de clés AWS permanentes sur le serveur. Active IMDSv2 (`http_tokens = "required"`). Limite les politiques IAM aux ressources vraiment nécessaires.
- **Chiffrement** : volume racine EC2 chiffré, stockage RDS chiffré, bucket S3 avec chiffrement côté serveur (SSE-AES256).
- **Secrets** : identifiants PostgreSQL et clé Flask dans Secrets Manager, pas en clair dans le code ni dans un `.env`. Configuration non sensible dans SSM Parameter Store.
- **S3 public** : seuls les objets destinés au public dans le préfixe `images/*`. Jamais de secrets, factures ou documents internes dans le bucket.
- **Dépôt Git** : n'oublie pas le `.gitignore` (exclut `.terraform/`, `*.tfstate*`, `*.tfvars*`, `.env*`, `crash.log`). Ne commite pas tes mots de passe.

> Rappel : ce lab utilise du HTTP public non chiffré. C'est assumé pour l'apprentissage. Ne déploie pas cette architecture telle quelle pour de vrais clients sans ajouter HTTPS.