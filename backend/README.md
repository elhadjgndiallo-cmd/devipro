# DEVI PRO — Backend (Django + Django REST Framework + PostgreSQL)

API REST pour l'application mobile DEVI PRO (devis, factures, clients, catalogue,
paiements) + back-office Admin (Django Admin personnalisé + endpoints `/admin-stats/`).

## 1. Installation

```bash
python3 -m venv venv
source venv/bin/activate          # Windows: venv\Scripts\activate
pip install -r requirements.txt
```

## 2. Base de données PostgreSQL

Créez la base et l'utilisateur :

```sql
CREATE DATABASE devipro;
CREATE USER devipro WITH PASSWORD 'devipro';
GRANT ALL PRIVILEGES ON DATABASE devipro TO devipro;
```

Copiez `.env.example` en `.env` et ajustez les valeurs si besoin.

## 3. Migrations + compte admin

```bash
python manage.py migrate
python manage.py createsuperuser   # compte pour l'Espace Admin (Django Admin)
python manage.py runserver 0.0.0.0:8000
```

Le back-office admin (mockup "Espace Admin") est disponible sur `/admin/`.
Pour le rendre accessible depuis l'app mobile, l'utilisateur doit avoir
`is_staff=True` (voir `AdminStatsView`, protégé par `IsAdminUser`).

## 4. Endpoints principaux

| Endpoint | Description |
|---|---|
| `POST /api/auth/register/` | Créer un compte + une entreprise |
| `POST /api/auth/login/` | Connexion (retourne access/refresh JWT) |
| `POST /api/auth/refresh/` | Rafraîchir le token |
| `GET/PATCH /api/auth/me/` | Profil utilisateur connecté |
| `GET/PATCH /api/companies/me/` | Profil entreprise (écran Profil) |
| `GET /api/companies/` *(admin)* | Liste des entreprises (écran Admin > Entreprises) |
| `POST /api/companies/{id}/suspend/` *(admin)* | Suspendre une entreprise |
| `POST /api/companies/{id}/activate/` *(admin)* | Réactiver une entreprise |
| `GET/POST /api/clients/` | Gestion des clients |
| `GET/POST /api/catalog/` | Catalogue de services/produits |
| `GET/POST /api/quotes/` | Devis (avec lignes imbriquées) |
| `POST /api/quotes/{id}/convert_to_invoice/` | Devis → Facture |
| `POST /api/quotes/{id}/mark_paid/` | Marquer un devis payé |
| `GET /api/invoices/` | Factures |
| `GET/POST /api/payments/` | Paiements |
| `GET/POST /api/support/` | Signalements (utilisateur crée, admin voit tout) |
| `GET /api/dashboard/stats/` | KPIs écran Statistiques (utilisateur) |
| `GET /api/dashboard/admin-stats/` *(admin)* | KPIs écran Admin > Tableau de bord |
| `GET/POST /api/shops/` | Boutiques (profil commerçant) |
| `POST /api/shops/{id}/select/` | Boutique active |
| `GET/POST /api/shops/products/` | Produits (stock calculé, pas édité à la main) |
| `GET/POST /api/shops/stock-moves/` | Entrées / sorties de stock |
| `GET/POST /api/shops/sales/` | Ventes caisse |
| `GET/POST /api/shops/cash-entries/` | Écritures de caisse |
| `GET /api/shops/reports/` | Agrégats période (`from`, `to`, `shop`) |

Toutes les routes (sauf `register`/`login`) nécessitent l'en-tête :
`Authorization: Bearer <access_token>`.

## 5. Structure

```
devipro/          paramètres du projet (settings, urls)
accounts/         utilisateur personnalisé (email + téléphone)
companies/         entreprise (profil, statut actif/en attente/suspendu)
clients/           clients de l'entreprise
catalog/            services/produits réutilisables
quotes/             devis + lignes de devis
invoices/           factures
payments/           paiements
support/            signalements (écran Admin > Support)
dashboard/          endpoints de statistiques (utilisateur + admin)
shops/              boutiques, stock, caisse, rapports (profil commerçant)
```

## 6. Correspondance avec la maquette

- **Écran Détail devis / tampon "Payé"** → `Quote.status = "paye"` +
  `POST /quotes/{id}/mark_paid/`.
- **Écran Admin > Entreprises (badges Actif/En attente/Suspendu)** →
  `Company.status`.
- **Écran Admin > Support** → `SupportTicket`.
- **Écran Statistiques** → `GET /dashboard/stats/` (taux d'acceptation,
  impayés, répartition par statut).
