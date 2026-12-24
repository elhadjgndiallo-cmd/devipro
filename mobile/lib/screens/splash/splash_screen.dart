import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/install_app_button.dart';
import '../auth/login_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandLogo(size: 96, radius: 24),
              const SizedBox(height: 22),
              Text('DEVI PRO', style: AppFonts.display(size: 30, weight: FontWeight.w600, color: AppColors.paper)),
              const SizedBox(height: 8),
              Text('DEVIS · FACTURES · PAIEMENTS',
                  style: AppFonts.mono(size: 11.5, color: AppColors.goldLight).copyWith(letterSpacing: 1.2)),
              const SizedBox(height: 40),
              SizedBox(
                width: 300,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.paper,
                        side: const BorderSide(color: AppColors.goldLight, width: 1.2),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text('Entrer →',
                          style: AppFonts.mono(size: 12, color: AppColors.paper).copyWith(letterSpacing: 1)),
                    ),
                    const SizedBox(height: 12),
                    const InstallAppButton(onDark: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
