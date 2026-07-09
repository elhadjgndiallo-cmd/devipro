# 📱 DEVI PRO Mobile (Flutter) - Informations

## ✅ Statut : Application en cours de compilation

### 📋 Configuration du projet

- **Nom** : devi_pro
- **Version** : 1.0.0+1
- **Description** : DEVI PRO — devis, factures et paiements pour artisans et PME
- **SDK Flutter** : >=3.3.0 <4.0.0

### 📦 Dépendances principales

#### UI & Design
- `google_fonts: ^6.2.1` - Polices Google
- `cupertino_icons: ^1.0.8` - Icônes iOS
- `fl_chart: ^0.69.0` - Graphiques et statistiques

#### État & Gestion de données
- `provider: ^6.1.2` - Gestion d'état
- `intl: ^0.19.0` - Internationalisation et formatage

#### Réseau & API
- `http: ^1.2.2` - Requêtes HTTP vers le backend Django
- `flutter_secure_storage: ^9.2.2` - Stockage sécurisé des tokens JWT

### 🌐 Configuration de l'API

**URL de base** : Configurable via variable d'environnement
- **Par défaut** : `http://10.0.2.2:8000/api` (émulateur Android)
- **Pour appareil physique** : Modifiez avec l'IP de votre machine
- **Pour production** : Définissez `DEVIPRO_API_URL`

#### Pourquoi 10.0.2.2 ?
- Sur l'émulateur Android, `localhost` ne pointe pas vers votre machine hôte
- `10.0.2.2` est l'alias spécial pour accéder à `localhost` de la machine hôte
- Si vous utilisez un appareil physique, utilisez l'IP locale de votre PC (ex: `192.168.1.x`)

### 📁 Structure du projet

```
mobile/
├── lib/
│   ├── main.dart              # Point d'entrée de l'app
│   ├── root/                  # Page racine et navigation
│   ├── theme/                 # Thème et styles
│   ├── models/                # Modèles de données
│   │   ├── user.dart
│   │   ├── company.dart
│   │   ├── client.dart
│   │   ├── service.dart
│   │   ├── quote.dart
│   │   ├── invoice.dart
│   │   ├── payment.dart
│   │   └── support_ticket.dart
│   ├── services/              # Services (API, auth, etc.)
│   │   └── api_service.dart   # Service API principal
│   ├── data/                  # Providers et gestion d'état
│   ├── screens/               # Écrans de l'application
│   │   ├── auth/              # Authentification
│   │   ├── company/           # Gestion entreprise
│   │   ├── clients/           # Gestion clients
│   │   ├── catalog/           # Catalogue de services
│   │   ├── devis/             # Devis (quotes)
│   │   ├── invoices/          # Factures
│   │   ├── payments/          # Paiements
│   │   ├── support/           # Support
│   │   └── dashboard/         # Tableau de bord
│   └── widgets/               # Composants réutilisables
├── android/                   # Configuration Android
├── pubspec.yaml              # Dépendances Flutter
└── README.md
```

### 🎯 Fonctionnalités principales

#### 🔐 Authentification
- Inscription avec création automatique d'entreprise
- Connexion avec JWT tokens
- Stockage sécurisé des credentials
- Déconnexion avec révocation des tokens

#### 🏢 Gestion d'entreprise
- Profil de l'entreprise
- Logo et informations
- Coordonnées et SIRET

#### 👥 Gestion des clients
- Liste et recherche de clients
- Création/modification de clients
- Historique par client

#### 📋 Catalogue de services
- Liste des services/produits
- Tarifs et descriptions
- Gestion des unités (heure, forfait, unité)

#### 📝 Devis
- Création de devis multi-lignes
- Aperçu et génération PDF
- Envoi par email
- Conversion en facture
- Suivi des statuts (brouillon, envoyé, accepté, refusé)

#### 💰 Factures
- Génération depuis devis
- Création manuelle
- Suivi des paiements
- Statuts (brouillon, envoyée, payée, en retard)

#### 💳 Paiements
- Enregistrement des paiements
- Plusieurs méthodes (espèces, chèque, virement, carte)
- Lien avec les factures
- Historique complet

#### 🎫 Support
- Système de tickets
- Statuts (ouvert, en cours, résolu, fermé)
- Communication avec le support

#### 📊 Dashboard
- Vue d'ensemble de l'activité
- Statistiques de revenus
- Graphiques et indicateurs
- Alertes et notifications

### 🚀 Commandes Flutter

#### Développement
```bash
# Installer les dépendances
flutter pub get

# Lister les devices disponibles
flutter devices

# Démarrer l'app (auto-détecte le device)
flutter run

# Démarrer sur un device spécifique
flutter run -d emulator-5556
flutter run -d windows
flutter run -d edge

# Hot reload (dans l'app en cours)
# Appuyez sur 'r' dans le terminal

# Hot restart (redémarre l'app)
# Appuyez sur 'R' dans le terminal

# Quitter l'app
# Appuyez sur 'q' dans le terminal
```

#### Build & Release
```bash
# Build APK (Android)
flutter build apk

# Build APK optimisé (plus petit)
flutter build apk --split-per-abi

# Build App Bundle (pour Google Play)
flutter build appbundle

# Build pour Windows
flutter build windows

# Build pour le Web
flutter build web
```

#### Maintenance
```bash
# Nettoyer le projet
flutter clean

# Analyser le code
flutter analyze

# Formater le code
flutter format lib/

# Mettre à jour les dépendances
flutter pub upgrade

# Voir les dépendances obsolètes
flutter pub outdated
```

### 🔧 Configuration de l'API pour différents cas d'usage

#### 1. Émulateur Android (par défaut)
Aucune modification nécessaire, utilise `http://10.0.2.2:8000/api`

#### 2. Appareil Android physique
Trouvez l'IP de votre PC :
```bash
ipconfig
# Cherchez l'adresse IPv4 (ex: 192.168.1.100)
```

Puis lancez l'app avec :
```bash
flutter run --dart-define=DEVIPRO_API_URL=http://192.168.1.100:8000/api
```

#### 3. Émulateur iOS
```bash
flutter run --dart-define=DEVIPRO_API_URL=http://localhost:8000/api
```

#### 4. Windows Desktop
```bash
flutter run -d windows --dart-define=DEVIPRO_API_URL=http://localhost:8000/api
```

#### 5. Web
```bash
flutter run -d edge --dart-define=DEVIPRO_API_URL=http://localhost:8000/api
```

#### 6. Production
Modifiez directement dans `lib/services/api_service.dart` :
```dart
static const String baseUrl = String.fromEnvironment(
  'DEVIPRO_API_URL',
  defaultValue: 'https://api.votre-domaine.com/api',  // Votre URL de prod
);
```

### 🌐 Problèmes réseau courants

#### L'app ne peut pas se connecter au backend

1. **Vérifiez que le backend est démarré** :
   ```bash
   # Doit retourner 200
   curl http://localhost:8000/api/auth/login/
   ```

2. **Pour émulateur Android** :
   - Utilisez `10.0.2.2` au lieu de `localhost`

3. **Pour appareil physique** :
   - Assurez-vous que l'appareil et le PC sont sur le même réseau WiFi
   - Désactivez le pare-feu Windows temporairement pour tester
   - Utilisez l'IP de votre PC (pas localhost)

4. **Vérifiez CORS** dans le backend :
   - Le fichier `.env` doit avoir `CORS_ALLOW_ALL_ORIGINS=True` en développement

### 📱 Devices supportés

- ✅ **Android** : API 21+ (Android 5.0+)
- ✅ **Windows** : Windows 10+ (avec Visual Studio C++ tools)
- ✅ **Web** : Navigateurs modernes (Chrome, Edge, Firefox, Safari)
- ⚠️ **iOS** : Nécessite macOS et Xcode
- ⚠️ **Linux** : Supporté mais non testé
- ⚠️ **macOS** : Supporté mais non testé

### 🎨 Thème et Design

L'application utilise Material Design 3 avec :
- Police principale : Google Fonts (personnalisable)
- Couleurs : Palette définie dans `lib/theme/`
- Mode sombre : Supporté
- Responsive : Adapté mobile et tablette

### 🔐 Sécurité

- **Tokens JWT** : Stockés de manière sécurisée avec `flutter_secure_storage`
- **HTTPS** : Recommandé en production
- **Rate limiting** : Géré côté backend
- **Validation** : Côté client et serveur

### 📄 Notes importantes

1. **Première compilation** : Prend 5-10 minutes (téléchargement des outils Android)
2. **Hot reload** : Les modifications de code sont instantanées pendant le développement
3. **Debug vs Release** : Les builds de release sont beaucoup plus rapides et optimisés
4. **Permissions Android** : Configurées dans `android/app/src/main/AndroidManifest.xml`

### 🐛 Debugging

#### Voir les logs
```bash
# Logs en temps réel
flutter logs

# Logs avec filtre
flutter logs | grep "ERROR"
```

#### Inspecter l'app
```bash
# Ouvrir DevTools
flutter pub global activate devtools
flutter pub global run devtools
```

#### Performance
```bash
# Build de profiling
flutter run --profile

# Analyser les performances
flutter drive --profile
```

### 🚦 Statut de compilation

⏳ **En cours** : Première compilation en cours (peut prendre 5-10 minutes)
- Téléchargement des outils Android
- Compilation Gradle
- Installation sur l'émulateur

Une fois terminé, l'application sera automatiquement lancée sur l'émulateur !

---

**Émulateur utilisé** : sdk gphone64 x86 64 (Android 16 / API 36)
**Backend connecté** : http://10.0.2.2:8000/api → http://localhost:8000/api
