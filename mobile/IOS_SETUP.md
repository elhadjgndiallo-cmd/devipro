# 📱 Configuration iOS pour DEVI PRO

## ⚠️ Prérequis IMPORTANT

**Le développement iOS nécessite obligatoirement :**
- 🍎 Un Mac (macOS 12.0 ou supérieur)
- 🔨 Xcode 14.0 ou supérieur
- 💻 CocoaPods installé
- 📱 Un iPhone/iPad physique OU un simulateur iOS

**Vous NE POUVEZ PAS compiler une application iOS sur Windows.**

---

## ✅ Configuration actuelle

La configuration iOS a été créée avec succès ! Voici ce qui a été ajouté :

### 📁 Structure iOS créée

```
mobile/ios/
├── Flutter/
│   ├── AppFrameworkInfo.plist
│   ├── Debug.xcconfig
│   └── Release.xcconfig
├── Runner/
│   ├── AppDelegate.swift          # Point d'entrée de l'app
│   ├── SceneDelegate.swift        # Gestion des scènes
│   ├── Info.plist                 # Configuration de l'app
│   ├── Assets.xcassets/           # Icônes et images
│   │   ├── AppIcon.appiconset/    # Icônes de l'app (toutes tailles)
│   │   └── LaunchImage.imageset/  # Écran de lancement
│   └── Base.lproj/
│       ├── LaunchScreen.storyboard
│       └── Main.storyboard
├── Runner.xcodeproj/              # Projet Xcode
├── Runner.xcworkspace/            # Workspace Xcode
└── RunnerTests/                   # Tests unitaires
```

### 🔧 Permissions ajoutées (Info.plist)

✅ **Accès réseau** :
- `NSAppTransportSecurity` - Permet les connexions HTTP (nécessaire pour le développement)
- `NSAllowsLocalNetworking` - Permet la connexion à localhost

✅ **Permissions optionnelles** (pour futures fonctionnalités) :
- `NSPhotoLibraryUsageDescription` - Accès photos pour logo entreprise
- `NSCameraUsageDescription` - Accès caméra pour prendre des photos
- `NSContactsUsageDescription` - Accès contacts (optionnel)

### 📦 Configuration de l'app

- **Nom d'affichage** : Devi Pro
- **Bundle ID** : com.example.deviPro (à modifier)
- **Version** : 1.0.0
- **Orientations** : Portrait, Paysage (iPhone et iPad)
- **iOS minimum** : iOS 12.0+

---

## 🚀 Étapes pour compiler sur Mac

### 1. Transférer le projet sur Mac

```bash
# Option A : Via Git (recommandé)
git clone https://github.com/elhadjgndiallo-cmd/devipro.git
cd devipro/mobile

# Option B : Via partage réseau / USB
# Copiez le dossier mobile/ sur votre Mac
```

### 2. Installer les dépendances (sur Mac)

```bash
# Installer Flutter (si pas déjà fait)
# Voir : https://docs.flutter.dev/get-started/install/macos

# Vérifier l'installation
flutter doctor

# Aller dans le projet
cd mobile

# Installer les dépendances Flutter
flutter pub get

# Installer les CocoaPods (dépendances iOS natives)
cd ios
pod install
cd ..
```

### 3. Ouvrir dans Xcode

```bash
# Ouvrir le workspace Xcode
open ios/Runner.xcworkspace
```

**⚠️ IMPORTANT : Ouvrez toujours `.xcworkspace` et PAS `.xcodeproj` !**

### 4. Configuration dans Xcode

#### A. Modifier le Bundle Identifier

1. Dans Xcode, cliquez sur **Runner** dans la barre latérale
2. Allez dans l'onglet **Signing & Capabilities**
3. Changez le **Bundle Identifier** :
   ```
   com.example.deviPro  →  com.votreentreprise.devipro
   ```

#### B. Configurer la signature du code

**Option 1 : Simulateur (pas besoin de compte développeur)**
1. Sélectionnez un simulateur dans la liste des devices
2. Cliquez sur le bouton Play pour compiler

**Option 2 : iPhone physique (nécessite un compte Apple)**
1. Connectez votre iPhone au Mac
2. Dans **Signing & Capabilities** :
   - Cochez "Automatically manage signing"
   - Sélectionnez votre Team (compte Apple)
3. Sélectionnez votre iPhone dans la liste des devices
4. Cliquez sur Play

#### C. Mettre à jour les informations de l'app

Dans `ios/Runner/Info.plist`, vous pouvez modifier :
- `CFBundleDisplayName` - Nom affiché sous l'icône
- Descriptions des permissions (texte affiché à l'utilisateur)

### 5. Lancer l'application

#### Via Flutter CLI (recommandé)

```bash
# Lister les devices disponibles
flutter devices

# Lancer sur simulateur
flutter run -d "iPhone 15 Pro"

# Lancer sur iPhone physique
flutter run -d "<ID-de-votre-iPhone>"

# Build de release (optimisé)
flutter build ios --release
```

#### Via Xcode

1. Sélectionnez le device (simulateur ou iPhone)
2. Cliquez sur le bouton Play (▶️)
3. Attendez la compilation
4. L'app se lance automatiquement

---

## 🔧 Configuration de l'API pour iOS

### URL de l'API

Sur iOS, `localhost` fonctionne directement (contrairement à Android).

#### Simulateur iOS
```dart
// lib/services/api_service.dart
static const String baseUrl = String.fromEnvironment(
  'DEVIPRO_API_URL',
  defaultValue: 'http://localhost:8000/api',  // ✅ Fonctionne sur simulateur
);
```

#### iPhone physique
Utilisez l'IP de votre Mac :

```bash
# Trouver l'IP de votre Mac
ifconfig | grep "inet " | grep -v 127.0.0.1

# Lancez l'app avec l'URL personnalisée
flutter run --dart-define=DEVIPRO_API_URL=http://192.168.1.100:8000/api
```

**⚠️ Assurez-vous que :**
1. Le backend Django tourne sur votre Mac
2. Votre iPhone et Mac sont sur le même réseau WiFi
3. Le firewall du Mac autorise les connexions sur le port 8000

---

## 📱 Tester sans Mac (alternatives)

### Option 1 : Service de build en ligne (payant)

- **Codemagic** : https://codemagic.io/
- **Bitrise** : https://www.bitrise.io/
- **Appcircle** : https://appcircle.io/

Ces services peuvent compiler votre app iOS dans le cloud.

### Option 2 : Louer un Mac en ligne

- **MacinCloud** : https://www.macincloud.com/
- **MacStadium** : https://www.macstadium.com/

### Option 3 : Version Web (accessible depuis iPhone)

```bash
# Compiler en version web
flutter build web

# Déployer sur un hébergement
# L'app sera accessible depuis Safari sur iPhone
```

---

## 🎨 Personnaliser les icônes iOS

### Générer les icônes

1. Créez une icône 1024x1024px (format PNG)
2. Utilisez un générateur en ligne :
   - https://appicon.co/
   - https://www.appicon.build/

3. Remplacez les icônes dans :
   ```
   ios/Runner/Assets.xcassets/AppIcon.appiconset/
   ```

### Générer l'écran de lancement

Modifiez `ios/Runner/Base.lproj/LaunchScreen.storyboard` dans Xcode.

---

## 📦 Publier sur l'App Store

### 1. Prérequis

- Compte Apple Developer (99$/an)
- Certificats et profils de provisioning configurés
- App testée et validée

### 2. Préparation

```bash
# Build de release
flutter build ios --release

# Ou via Xcode : Product > Archive
```

### 3. Soumettre

1. Ouvrez Xcode
2. Menu : Product > Archive
3. Une fois archivé : Window > Organizer
4. Sélectionnez votre archive
5. Cliquez sur "Distribute App"
6. Suivez l'assistant App Store Connect

### 4. Informations App Store

Préparez :
- Captures d'écran (diverses tailles iPhone/iPad)
- Description de l'app
- Mots-clés
- Catégorie : Business / Productivity
- Politique de confidentialité
- Support URL

---

## 🐛 Problèmes courants et solutions

### "Could not find an option named 'platforms'"

Solution : Votre version de Flutter est peut-être ancienne.
```bash
flutter upgrade
```

### "CocoaPods not installed"

Solution : Installer CocoaPods
```bash
sudo gem install cocoapods
pod setup
```

### "No such module 'Flutter'"

Solution : Réinstaller les pods
```bash
cd ios
rm -rf Pods Podfile.lock
pod install
cd ..
flutter clean
flutter pub get
```

### "Signing requires a development team"

Solution :
1. Ouvrez Xcode
2. Sélectionnez Runner dans la barre latérale
3. Onglet "Signing & Capabilities"
4. Sélectionnez votre équipe (compte Apple)

### "Unable to boot the Simulator"

Solution :
```bash
# Réinitialiser le simulateur
xcrun simctl erase all
```

### Erreurs de build après mise à jour Flutter

Solution :
```bash
flutter clean
cd ios
rm -rf Pods Podfile.lock
pod install
cd ..
flutter pub get
flutter run
```

---

## 📊 Différences iOS vs Android

| Fonctionnalité | Android | iOS |
|----------------|---------|-----|
| Localhost | 10.0.2.2 | localhost |
| Build sur Windows | ✅ Oui | ❌ Non |
| Store gratuit | ✅ Oui | ❌ 99$/an |
| Délai validation | Quelques heures | 1-2 jours |
| Fragmentation | Haute | Basse |
| Design | Material | Cupertino |

---

## ✅ Configuration complétée

Votre application Flutter est maintenant configurée pour iOS ! 

### Ce qui a été fait :
- ✅ Création de la structure iOS complète
- ✅ Configuration des permissions réseau
- ✅ Configuration des permissions optionnelles
- ✅ Paramétrage des orientations
- ✅ Icônes et écran de lancement par défaut

### Pour compiler :
1. **Transférez le projet sur un Mac**
2. Installez les dépendances : `flutter pub get && cd ios && pod install`
3. Ouvrez Xcode : `open ios/Runner.xcworkspace`
4. Ou via Flutter : `flutter run`

---

## 📚 Ressources

- **Documentation Flutter iOS** : https://docs.flutter.dev/deployment/ios
- **Xcode** : https://developer.apple.com/xcode/
- **App Store Connect** : https://appstoreconnect.apple.com/
- **Human Interface Guidelines** : https://developer.apple.com/design/human-interface-guidelines/ios

---

**Note** : Cette configuration a été préparée sur Windows. La compilation et les tests finaux doivent être effectués sur macOS avec Xcode installé.

Pour toute question sur la configuration iOS, consultez la documentation Flutter officielle ou la communauté Flutter.
