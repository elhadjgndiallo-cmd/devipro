# DEVI PRO — Application de devis & facturation

Projet complet : application mobile **Flutter** (Android + iOS, un seul
code) + API **Django REST Framework** + **PostgreSQL**, fidèle à la
maquette validée (`devi_pro_prototype.html`).

```
devipro/
├── backend/     API Django REST Framework (voir backend/README.md)
├── mobile/      Application Flutter (voir mobile/README.md)
└── SECURITY.md  Mesures de sécurité mises en place + checklist prod
```

## Démarrage rapide

1. **Backend** — suivez `backend/README.md` (PostgreSQL, migrations,
   `python manage.py runserver`).
2. **Mobile** — suivez `mobile/README.md` (`flutter pub get`,
   `flutter run`, en pointant `DEVIPRO_API_URL` vers votre backend).
3. Lisez **`SECURITY.md`** avant tout déploiement en production — il
   détaille l'authentification JWT, le throttling anti brute-force,
   l'isolation des données par entreprise, le stockage sécurisé des
   tokens côté mobile, et la checklist de mise en production.

## Ce qui a déjà été testé

Le backend a été validé de bout en bout dans cet environnement
(migrations, création de compte, connexion, création de devis avec
lignes imbriquées et calcul automatique des totaux, accès Admin protégé,
throttling anti brute-force, révocation de session au logout). Le code
Flutter a été relu intégralement (types, imports, cohérence des widgets)
mais n'a pas pu être compilé ici faute de SDK Flutter disponible dans cet
environnement — lancez `flutter pub get && flutter analyze` en local
avant votre premier build pour rattraper d'éventuelles coquilles.
