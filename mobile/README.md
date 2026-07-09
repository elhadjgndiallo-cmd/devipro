# DEVI PRO — Application Flutter (Android + iOS + Web)

Reproduit fidèlement le prototype `devi_pro_prototype.html` : mêmes
couleurs, mêmes polices (Fraunces / Inter / IBM Plex Mono), mêmes écrans.

## 📱 Plateformes supportées

- ✅ **Android** : API 21+ (Android 5.0+)
- ✅ **iOS** : iOS 12.0+ (nécessite macOS + Xcode pour compiler)
- ✅ **Web** : Navigateurs modernes (Chrome, Edge, Firefox, Safari)
- ✅ **Windows** : Windows 10+ (avec Visual Studio C++ tools)

## 🚀 Installation

```bash
# Installer les dépendances
flutter pub get

# Lancer sur émulateur Android
flutter run -d emulator-5556

# Lancer sur simulateur iOS (sur Mac uniquement)
flutter run -d "iPhone 15 Pro"

# Lancer sur Windows Desktop
flutter run -d windows

# Lancer sur Web
flutter run -d edge
```

## 🌐 Connexion au backend

### Android
Par défaut, l'app pointe vers `http://10.0.2.2:8000/api` (alias de
`localhost` depuis l'émulateur Android).

### iOS
Sur iOS Simulator, utilisez `http://localhost:8000/api` directement.
Pour un iPhone physique, utilisez l'IP locale de votre Mac :

```bash
# Trouver l'IP de votre Mac
ifconfig | grep "inet " | grep -v 127.0.0.1

# Lancer l'app avec l'URL personnalisée
flutter run --dart-define=DEVIPRO_API_URL=http://192.168.1.100:8000/api
```

### Windows / Web
Utilisez `http://localhost:8000/api`

### Production
Pour cibler un autre serveur :

```bash
flutter run --dart-define=DEVIPRO_API_URL=https://api.devipro.gn/api
```

## 📁 Structure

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

## 🔒 Sécurité côté mobile

- Tokens JWT stockés via `flutter_secure_storage` (Keychain/Keystore),
  jamais en clair.
- Mot de passe jamais conservé après l'envoi du formulaire de connexion.
- Déconnexion = révocation réelle du refresh token côté serveur
  (`ApiService.logout()` appelle `/api/auth/logout/`).
- Voir `../SECURITY.md` pour la checklist complète.

## 📱 Configuration iOS

### Prérequis
- macOS 12.0+ avec Xcode 14.0+
- CocoaPods installé
- Compte Apple Developer (pour déployer sur appareil physique)

### Première compilation iOS (sur Mac)
```bash
cd ios
pod install
cd ..
flutter run
```

### Documentation iOS
- 📖 **Guide complet** : `IOS_SETUP.md`
- 🎨 **Adaptation UI** : `IOS_UI_GUIDELINES.md`
- ⚙️ **Permissions** : Configurées dans `ios/Runner/Info.plist`

**Note** : Le développement iOS nécessite obligatoirement un Mac.
Sur Windows, la configuration iOS a été préparée mais la compilation
doit être effectuée sur macOS.

## 🔧 Build de production

```bash
# Android APK
flutter build apk --release

# Android App Bundle (pour Google Play)
flutter build appbundle --release

# iOS (sur Mac uniquement)
flutter build ios --release

# Web
flutter build web --release

# Windows
flutter build windows --release
```
