# Configuration de la base de données PostgreSQL

## Prérequis

- PostgreSQL 17+ installé
- Accès superutilisateur PostgreSQL (par défaut : `postgres`)

## Étape 1 : Créer l'utilisateur et la base de données

Vous pouvez utiliser le script automatique ou le faire manuellement.

### Option A : Script automatique (Recommandé)

1. Définissez la variable d'environnement avec le mot de passe du superutilisateur :

   **Windows (PowerShell)** :
   ```powershell
   $env:POSTGRES_PASSWORD="votre_mot_de_passe_postgres"
   ```

   **Linux/Mac** :
   ```bash
   export POSTGRES_PASSWORD="votre_mot_de_passe_postgres"
   ```

2. Exécutez le script :
   ```bash
   python recreate_database_auto.py
   ```

### Option B : Manuellement avec psql

1. Connectez-vous à PostgreSQL :
   ```bash
   psql -U postgres
   ```

2. Exécutez les commandes SQL :
   ```sql
   -- Créer l'utilisateur
   CREATE USER devipro WITH PASSWORD 'devipro';

   -- Créer la base de données
   CREATE DATABASE devipro OWNER devipro;

   -- Donner les privilèges
   GRANT ALL PRIVILEGES ON DATABASE devipro TO devipro;
   \c devipro
   GRANT ALL PRIVILEGES ON SCHEMA public TO devipro;
   ALTER SCHEMA public OWNER TO devipro;
   ```

3. Quittez psql :
   ```sql
   \q
   ```

## Étape 2 : Configuration de l'application

1. Copiez le fichier `.env.example` vers `.env` :
   ```bash
   cp .env.example .env
   ```

2. Modifiez `.env` avec vos paramètres :
   ```env
   DB_NAME=devipro
   DB_USER=devipro
   DB_PASSWORD=devipro
   DB_HOST=localhost
   DB_PORT=5432
   ```

## Étape 3 : Appliquer les migrations

```bash
python manage.py migrate
```

## Étape 4 : Créer un superutilisateur Django

```bash
python manage.py createsuperuser
```

## Étape 5 : Démarrer le serveur

```bash
python manage.py runserver
```

## Dépannage

### Erreur : "permission denied for schema public"

Exécutez le script de correction des permissions :

```bash
# Définissez la variable d'environnement
export POSTGRES_PASSWORD="votre_mot_de_passe_postgres"

# Exécutez le script
python fix_db_permissions.py
```

### Erreur : "database devipro does not exist"

Recréez la base de données :

```bash
export POSTGRES_PASSWORD="votre_mot_de_passe_postgres"
python recreate_database_auto.py
```

### Tester la connexion

```bash
python test_db_connection.py
```
