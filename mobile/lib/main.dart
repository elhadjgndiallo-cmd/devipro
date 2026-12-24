import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/splash/splash_screen.dart';
import 'services/api_service.dart';
import 'services/app_settings.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  await ApiService.instance.loadConfig();
  await AppSettings.instance.loadLocal();
  if (!kIsWeb) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }
  runApp(const DeviProApp());
}

class DeviProApp extends StatelessWidget {
  const DeviProApp({super.key});

  static final _navKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppSettings.instance,
      builder: (context, _) {
        return MaterialApp(
          navigatorKey: _navKey,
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
