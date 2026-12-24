import 'package:flutter/material.dart';

import '../../root/app_shell.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/brand_logo.dart';
import '../auth/login_screen.dart';

Widget homeAfterAuth() {
  if (ApiService.instance.canUseApp) {
    return const AppShell(admin: false);
  }
  return const AccessBlockedScreen();
}

class AccessBlockedScreen extends StatefulWidget {
  const AccessBlockedScreen({super.key});

  @override
  State<AccessBlockedScreen> createState() => _AccessBlockedScreenState();
}

class _AccessBlockedScreenState extends State<AccessBlockedScreen> {
  bool _checking = false;

  bool get _pending => ApiService.instance.isCompanyPending;

  String get _untilLabel {
    final raw = ApiService.instance.activeUntil;
    if (raw == null || raw.isEmpty) return '';
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    return '${parsed.day.toString().padLeft(2, '0')}/${parsed.month.toString().padLeft(2, '0')}/${parsed.year}';
  }

  Future<void> _refresh() async {
    setState(() => _checking = true);
    try {
      await ApiService.instance.me();
      if (!mounted) return;
      if (ApiService.instance.canUseApp) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AppShell(admin: false)),
          (route) => false,
        );
        return;
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _logout() async {
    await ApiService.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pending = _pending;
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandLogo(size: 84, radius: 20),
                const SizedBox(height: 22),
                Text(
                  pending ? 'Compte en attente' : 'Accès désactivé',
                  textAlign: TextAlign.center,
                  style: AppFonts.display(size: 24, weight: FontWeight.w700, color: AppColors.paper),
                ),
                const SizedBox(height: 12),
                Text(
                  pending
                      ? "Votre inscription a bien été enregistrée. Un administrateur doit activer votre compte avant que vous puissiez utiliser DEVI PRO."
                      : _untilLabel.isNotEmpty
                          ? "Votre accès a pris fin le $_untilLabel. Contactez un administrateur pour renouveler votre compte."
                          : "Votre compte est suspendu. Contactez un administrateur pour le réactiver.",
                  textAlign: TextAlign.center,
                  style: AppFonts.body(size: 14, color: AppColors.goldLight),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: 300,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ElevatedButton(
                        onPressed: _checking ? null : _refresh,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.navy,
                        ),
                        child: _checking
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Text('Vérifier l’activation'),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: _logout,
                        child: Text(
                          'Se déconnecter',
                          style: AppFonts.body(size: 13, weight: FontWeight.w600, color: AppColors.paper),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
