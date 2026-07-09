# 🚀 Serveur DEVI PRO - Informations

## ✅ Statut : Serveur démarré avec succès !

### 📡 Accès au serveur

- **URL du serveur** : `http://localhost:8000` ou `http://127.0.0.1:8000`
- **Interface admin Django** : `http://localhost:8000/admin`
- **Version Django** : 6.0.6
- **Version PostgreSQL** : 17.10

### 🔌 Endpoints de l'API

Toutes les routes API sont préfixées par `/api/` :

#### Authentification
- `POST /api/auth/register/` - Créer un compte
- `POST /api/auth/login/` - Se connecter (obtenir JWT token)
- `POST /api/auth/logout/` - Se déconnecter (blacklist refresh token)
- `GET /api/auth/me/` - Profil utilisateur connecté
- `PATCH /api/auth/me/` - Modifier le profil

#### Entreprises
- `GET /api/companies/` - Liste des entreprises
- `POST /api/companies/` - Créer une entreprise
- `GET /api/companies/{id}/` - Détails d'une entreprise
- `PUT /api/companies/{id}/` - Modifier une entreprise
- `DELETE /api/companies/{id}/` - Supprimer une entreprise

#### Clients
- `GET /api/clients/` - Liste des clients
- `POST /api/clients/` - Créer un client
- `GET /api/clients/{id}/` - Détails d'un client
- `PUT /api/clients/{id}/` - Modifier un client
- `DELETE /api/clients/{id}/` - Supprimer un client

#### Catalogue de services
- `GET /api/catalog/` - Liste des services
- `POST /api/catalog/` - Créer un service
- `GET /api/catalog/{id}/` - Détails d'un service
- `PUT /api/catalog/{id}/` - Modifier un service
- `DELETE /api/catalog/{id}/` - Supprimer un service

#### Devis
- `GET /api/quotes/` - Liste des devis
- `POST /api/quotes/` - Créer un devis
- `GET /api/quotes/{id}/` - Détails d'un devis
- `PUT /api/quotes/{id}/` - Modifier un devis
- `DELETE /api/quotes/{id}/` - Supprimer un devis

#### Factures
- `GET /api/invoices/` - Liste des factures
- `POST /api/invoices/` - Créer une facture
- `GET /api/invoices/{id}/` - Détails d'une facture
- `PUT /api/invoices/{id}/` - Modifier une facture
- `DELETE /api/invoices/{id}/` - Supprimer une facture

#### Paiements
- `GET /api/payments/` - Liste des paiements
- `POST /api/payments/` - Enregistrer un paiement
- `GET /api/payments/{id}/` - Détails d'un paiement
- `PUT /api/payments/{id}/` - Modifier un paiement
- `DELETE /api/payments/{id}/` - Supprimer un paiement

#### Support
- `GET /api/support/` - Liste des tickets
- `POST /api/support/` - Créer un ticket
- `GET /api/support/{id}/` - Détails d'un ticket
- `PUT /api/support/{id}/` - Modifier un ticket
- `DELETE /api/support/{id}/` - Supprimer un ticket

#### Dashboard
- `GET /api/dashboard/` - Statistiques du tableau de bord

### 🗄️ Base de données

- **Type** : PostgreSQL 17.10
- **Nom** : `devipro`
- **Utilisateur** : `devipro`
- **Mot de passe** : `devipro`
- **Hôte** : `localhost`
- **Port** : `5432`
- **Statut migrations** : ✅ Toutes appliquées (37 migrations)

### 🔒 Sécurité & Configuration

#### CORS
- **En développement** : Toutes les origines autorisées (`CORS_ALLOW_ALL_ORIGINS=True`)
- **En production** : À configurer dans `.env` avec `CORS_ALLOWED_ORIGINS`

#### JWT Tokens
- **Access Token** : 30 minutes
- **Refresh Token** : 14 jours
- **Rotation** : Activée (nouveau refresh token à chaque utilisation)
- **Blacklist** : Activée (tokens révoqués lors du logout)

#### Rate Limiting (Protection anti-abus)
- **Anonyme** : 30 requêtes/minute
- **Authentifié** : 120 requêtes/minute
- **Authentification (login/register)** : 5 requêtes/minute

### 📝 Commandes utiles

#### Gestion du serveur
```bash
# Démarrer le serveur
python manage.py runserver

# Démarrer sur un port spécifique
python manage.py runserver 8080

# Démarrer accessible depuis le réseau
python manage.py runserver 0.0.0.0:8000
```

#### Gestion de la base de données
```bash
# Créer des migrations
python manage.py makemigrations

# Appliquer les migrations
python manage.py migrate

# Voir l'état des migrations
python manage.py showmigrations

# Vérifier la configuration
python manage.py check

# Accéder au shell de la base de données
python manage.py dbshell

# Shell Python avec Django
python manage.py shell
```

#### Gestion des utilisateurs
```bash
# Créer un superutilisateur
python manage.py createsuperuser

# Changer le mot de passe d'un utilisateur
python manage.py changepassword <username>
```

#### Autres commandes
```bash
# Collecter les fichiers statiques (pour la production)
python manage.py collectstatic

# Tester l'envoi d'emails
python manage.py sendtestemail <email>

# Nettoyer les tokens expirés
python manage.py flushexpiredtokens
```

### 🧪 Tester l'API

#### Avec curl (PowerShell)
```powershell
# Créer un compte
Invoke-WebRequest -Uri "http://localhost:8000/api/auth/register/" -Method POST -ContentType "application/json" -Body '{"email":"test@example.com","password":"Test123!","first_name":"John","last_name":"Doe"}'

# Se connecter
Invoke-WebRequest -Uri "http://localhost:8000/api/auth/login/" -Method POST -ContentType "application/json" -Body '{"email":"test@example.com","password":"Test123!"}'
```

#### Avec Python
```python
import requests

# S'enregistrer
response = requests.post('http://localhost:8000/api/auth/register/', json={
    'email': 'test@example.com',
    'password': 'Test123!',
    'first_name': 'John',
    'last_name': 'Doe'
})
print(response.json())

# Se connecter
response = requests.post('http://localhost:8000/api/auth/login/', json={
    'email': 'test@example.com',
    'password': 'Test123!'
})
tokens = response.json()
access_token = tokens['access']

# Utiliser le token pour les requêtes authentifiées
headers = {'Authorization': f'Bearer {access_token}'}
response = requests.get('http://localhost:8000/api/auth/me/', headers=headers)
print(response.json())
```

### 🛠️ Environnement (.env)

Variables configurables dans le fichier `.env` :

```env
SECRET_KEY=change-me-in-production
DEBUG=True
ALLOWED_HOSTS=localhost,127.0.0.1

DB_NAME=devipro
DB_USER=devipro
DB_PASSWORD=devipro
DB_HOST=localhost
DB_PORT=5432

CORS_ALLOW_ALL_ORIGINS=True
# CORS_ALLOWED_ORIGINS=http://localhost:3000,https://example.com
```

### ⚠️ Notes importantes

1. **Mode DEBUG** : Actuellement activé. À désactiver en production (`DEBUG=False`)
2. **SECRET_KEY** : Changer en production avec une clé sécurisée
3. **CORS** : En production, définir les origines autorisées explicitement
4. **HTTPS** : En production, les cookies sécurisés seront activés automatiquement
5. **Fichiers média** : Stockés dans `backend/media/`
6. **Fichiers statiques** : À collecter avec `collectstatic` avant déploiement

### 🚦 Arrêter le serveur

Appuyez sur `CTRL + BREAK` dans le terminal pour arrêter le serveur.

---

**Date de démarrage** : 3 juillet 2026, 18:12:46
**Status** : ✅ Opérationnel
