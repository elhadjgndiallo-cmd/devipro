import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/auth/access_blocked_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'services/api_service.dart';
import 'services/app_settings.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  unawaited(ApiService.instance.loadConfig());
  await AppSettings.instance.loadLocal();
  if (!kIsWeb) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }
  runApp(const DeviProApp());
}

class DeviProApp extends StatefulWidget {
  const DeviProApp({super.key});

  static final _navKey = GlobalKey<NavigatorState>();

  @override
  State<DeviProApp> createState() => _DeviProAppState();
}

class _DeviProAppState extends State<DeviProApp> {
  @override
  void initState() {
    super.initState();
    ApiService.instance.onAccessRevoked = _goBlocked;
  }

  @override
  void dispose() {
    if (ApiService.instance.onAccessRevoked == _goBlocked) {
      ApiService.instance.onAccessRevoked = null;
    }
    super.dispose();
  }

  void _goBlocked() {
    final nav = DeviProApp._navKey.currentState;
    if (nav == null) return;
    nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AccessBlockedScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppSettings.instance,
      builder: (context, _) {
        return MaterialApp(
          navigatorKey: DeviProApp._navKey,
          title: 'DEVI PRO',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          locale: Locale(AppSettings.instance.language),
          home: const SplashScreen(),
        );
      },
    );
  }
}
