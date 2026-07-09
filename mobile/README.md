# DEVI PRO — Application Flutter (Android + iOS)

Reproduit fidèlement le prototype `devi_pro_prototype.html` : mêmes
couleurs, mêmes polices (Fraunces / Inter / IBM Plex Mono), mêmes écrans.

## Installation

```bash
flutter pub get
flutter run
```

## Connexion au backend

Par défaut, l'app pointe vers `http://10.0.2.2:8000/api` (alias de
`localhost` depuis l'émulateur Android). Pour cibler un autre serveur :

```bash
flutter run --dart-define=DEVIPRO_API_URL=https://api.devipro.gn/api
```

Sur iOS Simulator, `10.0.2.2` ne fonctionne pas : utilisez l'IP locale de
votre machine (`http://192.168.x.x:8000/api`) ou l'URL de votre serveur
distant.

## Structure

```
lib/
├── main.dart                 point d'entrée
├── theme/app_theme.dart      couleurs, polices, styles (copie exacte de la maquette)
├── models/models.dart        modèles de données (Quote, Client, Company, ...)
├── data/mock_data.dart       données de démonstration (mode hors-ligne)
├── services/api_service.dart appels HTTP vers le backend Django (JWT)
├── widgets/                  composants réutilisés (badges, cartes, tampon, nav bar)
├── root/app_shell.dart       navigation principale (onglets + bascule mode Admin)
└── screens/
    ├── splash/                écran de démarrage
    ├── auth/                  connexion, inscription, mot de passe oublié
    ├── dashboard/              tableau de bord
    ├── devis/                  liste, nouveau devis, détail, aperçu PDF
    ├── clients/                gestion des clients
    ├── catalogue/              services & produits réutilisables
    ├── stats/                  statistiques utilisateur
    ├── profil/                 profil entreprise + interrupteur "Mode Administrateur"
    └── admin/                  Espace Admin (tableau de bord, entreprises, statistiques, support)
```

## État actuel : données de démonstration

Les écrans affichent actuellement `data/mock_data.dart` (mêmes exemples
que la maquette : MEDO SARL, Fatoumata Camara, etc.) pour que l'app soit
utilisable et démontrable immédiatement, sans backend. `ApiService`
contient déjà toutes les méthodes nécessaires (`login`, `register`,
`quotes()`, `createQuote()`, `companies()`, `suspendCompany()`, ...) —
il ne reste qu'à remplacer les appels à `MockData` par des appels à
`ApiService.instance` dans chaque écran pour brancher les vraies données.

## Sécurité côté mobile

- Tokens JWT stockés via `flutter_secure_storage` (Keychain/Keystore),
  jamais en clair.
- Mot de passe jamais conservé après l'envoi du formulaire de connexion.
- Déconnexion = révocation réelle du refresh token côté serveur
  (`ApiService.logout()` appelle `/api/auth/logout/`).
- Voir `../SECURITY.md` pour la checklist complète.
