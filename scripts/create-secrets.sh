#!/usr/bin/env bash
set -euo pipefail

# Crée les deux secrets nécessaires à l'application TechSahel dans AWS Secrets Manager.
# À exécuter depuis une machine de confiance avec l'AWS CLI, AVANT le terraform apply.

REGION="${AWS_REGION:-eu-west-3}"
DB_SECRET_NAME="techsahel/production/database"
FLASK_SECRET_NAME="techsahel/production/flask"

command -v aws >/dev/null 2>&1 || {
    echo "Erreur : AWS CLI n'est pas installé." >&2
    exit 1
}

aws sts get-caller-identity --region "$REGION" >/dev/null

# Répertoire temporaire protégé, nettoyé à la sortie.
TEMP_DIR="$(mktemp -d)"
chmod 700 "$TEMP_DIR"
trap 'rm -rf "$TEMP_DIR"' EXIT

# Crée un secret uniquement s'il n'existe pas déjà (ne jamais écraser).
creer_secret_si_absent() {
    local nom="$1"
    local fichier="$2"

    if aws secretsmanager describe-secret \
        --secret-id "$nom" \
        --region "$REGION" >/dev/null 2>&1; then
        echo "Le secret existe déjà : $nom (inchangé)"
    else
        aws secretsmanager create-secret \
            --name "$nom" \
            --description "Secret de l'application TechSahel (Lab)" \
            --secret-string "file://$fichier" \
            --region "$REGION" >/dev/null
        echo "Secret créé : $nom"
    fi
}

# Informations PostgreSQL.
read -r -p "Nom de l'utilisateur PostgreSQL de l'application : " DB_USER
read -r -s -p "Mot de passe PostgreSQL : " DB_PASSWORD
printf '\n'

read -r -p "Endpoint de la base (ou valeur provisoire) : " DB_HOST
read -r -p "Nom de la base [product_catalog] : " DB_NAME
DB_NAME="${DB_NAME:-product_catalog}"

python3 - "$TEMP_DIR/database.json" \
    "$DB_NAME" "$DB_HOST" "$DB_USER" "$DB_PASSWORD" <<'PY'
import json
import sys

chemin, nom_base, hote, utilisateur, mot_de_passe = sys.argv[1:]

secret = {
    "dbname": nom_base,
    "engine": "postgres",
    "host": hote,
    "password": mot_de_passe,
    "port": 5432,
    "username": utilisateur,
}

with open(chemin, "w", encoding="utf-8") as fichier:
    json.dump(secret, fichier)
PY

chmod 600 "$TEMP_DIR/database.json"
unset DB_PASSWORD

# Clé de signature Flask.
read -r -s -p "Clé de signature Flask (valeur aléatoire robuste) : " FLASK_KEY
printf '\n'

if [[ -z "$FLASK_KEY" ]]; then
    echo "Erreur : la clé de signature Flask ne peut pas être vide." >&2
    exit 1
fi

printf '%s' "$FLASK_KEY" > "$TEMP_DIR/flask-key.txt"
chmod 600 "$TEMP_DIR/flask-key.txt"
unset FLASK_KEY

creer_secret_si_absent "$DB_SECRET_NAME" "$TEMP_DIR/database.json"
creer_secret_si_absent "$FLASK_SECRET_NAME" "$TEMP_DIR/flask-key.txt"

echo "Terminé."
echo "Pense à mettre à jour l'endpoint RDS dans le secret après la création de la base."
echo "Récupère ensuite les ARN complets des deux secrets pour les mettre dans variables.tf."