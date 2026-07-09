# DEVI PRO — Sécurité

Ce document résume les mesures de sécurité mises en place et celles à
compléter avant une mise en production.

## 1. Authentification

- JWT (`djangorestframework-simplejwt`) : access token **30 min**, refresh
  token **14 jours**, avec **rotation** du refresh token à chaque
  utilisation et **blacklist** automatique de l'ancien (`ROTATE_REFRESH_TOKENS`
  + `BLACKLIST_AFTER_ROTATION`).
- `POST /api/auth/logout/` révoque explicitement le refresh token côté
  serveur (blacklist) — une déconnexion n'est pas qu'un simple oubli du
  token côté client.
- Mots de passe validés par les validators Django (longueur minimale,
  similarité avec les infos utilisateur, mots de passe communs, mot de
  passe entièrement numérique) + règle supplémentaire côté Flutter
  (lettres + chiffres, 8 caractères min) pour un retour immédiat à la saisie.
- L'écran "Mot de passe oublié" ne confirme jamais si un email existe ou
  non dans la base (message générique), pour empêcher l'énumération de
  comptes.

## 2. Limitation de débit (anti brute-force)

- `POST /api/auth/login/` et `POST /api/auth/register/` : throttle dédié
  (`ScopedRateThrottle`, scope `"auth"`, **5 requêtes/minute** par défaut).
- Le reste de l'API : `30/min` pour les requêtes anonymes, `120/min` pour
  les utilisateurs authentifiés (`DEFAULT_THROTTLE_RATES`).
- Ajustez ces valeurs dans `devipro/settings.py` selon votre trafic réel.

## 3. Isolation des données (multi-tenant)

Chaque entreprise ne voit **que ses propres données** :

- Tous les `ViewSet` (`clients`, `catalog`, `quotes`, `invoices`,
  `payments`) surchargent `get_queryset()` pour filtrer strictement sur
  `company__user=self.request.user` (ou `company=self.request.user.company`).
- Aucune donnée n'est jamais filtrée côté client Flutter uniquement — le
  filtrage est fait côté serveur, ce qui reste vrai même si le mobile est
  compromis ou modifié.
- Les actions **Admin** (`/api/companies/`, `/api/dashboard/admin-stats/`,
  suspension/activation de compte) sont protégées par
  `permissions.IsAdminUser`, qui exige `is_staff=True` — un compte
  entreprise classique ne peut jamais y accéder, même en forgeant les
  requêtes HTTP directement.

## 4. Transport & headers HTTP

Dès que `DEBUG=False` (production), `devipro/settings.py` active
automatiquement :

- `SECURE_SSL_REDIRECT` — force HTTPS.
- `SESSION_COOKIE_SECURE` / `CSRF_COOKIE_SECURE` — cookies uniquement sur
  connexion chiffrée.
- `SECURE_HSTS_SECONDS` (30 jours) + `SECURE_HSTS_INCLUDE_SUBDOMAINS` +
  `SECURE_HSTS_PRELOAD`.
- `X_FRAME_OPTIONS = "DENY"` — anti clickjacking.
- `SECURE_CONTENT_TYPE_NOSNIFF`.
- `CORS_ALLOW_ALL_ORIGINS` repasse automatiquement à `False` — en
  production, définissez `CORS_ALLOWED_ORIGINS` avec la liste exacte des
  domaines autorisés à appeler l'API.

**Important** : `SECRET_KEY`, mots de passe de base de données, etc. ne
doivent **jamais** être commités. Utilisez `.env` (ignoré par `.gitignore`)
en local, et un vrai gestionnaire de secrets (Vault, AWS Secrets Manager,
variables d'environnement de votre hébergeur) en production.

## 5. Stockage côté mobile (Flutter)

- Les tokens JWT sont stockés via `flutter_secure_storage`, qui utilise le
  **Keychain** (iOS) et le **Keystore/EncryptedSharedPreferences**
  (Android) — jamais en `SharedPreferences` en clair.
  Aucune donnée n'est stockée dans `localStorage`/`sessionStorage`.
- Le mot de passe n'est jamais conservé après la connexion — uniquement
  envoyé une fois vers `/api/auth/login/` puis oublié.

## 6. Uploads

- `DATA_UPLOAD_MAX_MEMORY_SIZE` et `FILE_UPLOAD_MAX_MEMORY_SIZE` limités à
  5 Mo pour empêcher les uploads abusifs (logo d'entreprise).
- À ajouter avant la mise en prod : validation stricte du type MIME réel
  du fichier (pas seulement l'extension) pour le champ `Company.logo`.

## 7. À faire avant la mise en production (checklist)

- [ ] Générer une nouvelle `SECRET_KEY` forte et la stocker hors du dépôt.
- [ ] Mettre `DEBUG=False` et renseigner `ALLOWED_HOSTS` avec le(s)
      domaine(s) réel(s).
- [ ] Définir `CORS_ALLOWED_ORIGINS` avec l'origine exacte de vos clients
      (au lieu de `CORS_ALLOW_ALL_ORIGINS=True`, qui n'est adapté qu'au
      développement local).
- [ ] Activer des sauvegardes automatiques et chiffrées de PostgreSQL.
- [ ] Mettre en place un WAF / reverse proxy (nginx, Cloudflare) devant
      Django, avec limitation de débit en complément de celle de DRF.
- [ ] Ajouter la 2FA pour les comptes `is_staff` (Espace Admin), qui ont
      accès à toutes les entreprises.
- [ ] Auditer régulièrement les dépendances (`pip list --outdated`,
      `flutter pub outdated`) et appliquer les correctifs de sécurité.
- [ ] Journaliser (logs) les actions sensibles de l'Espace Admin
      (suspension de compte, etc.) pour la traçabilité.
