import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/splash/splash_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Sécurité : interdit les captures d'écran / aperçus récents sur les
  // écrans sensibles pourrait être ajouté ici avec un plugin dédié
  // (ex: flutter_windowmanager) si l'app manipule des données financières
  // sensibles en production.
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const DeviProApp());
}

class DeviProApp extends StatelessWidget {
  const DeviProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DEVI PRO',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SplashScreen(),
    );
  }
}
