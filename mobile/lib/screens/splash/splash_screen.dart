import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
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
              Container(
                width: 96,
                height: 96,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.goldLight, width: 2.5),
                ),
                child: Text('D', style: AppFonts.display(size: 30, weight: FontWeight.w700, color: AppColors.goldLight)),
              ),
              const SizedBox(height: 22),
              Text('DEVI PRO', style: AppFonts.display(size: 30, weight: FontWeight.w600, color: AppColors.paper)),
              const SizedBox(height: 8),
              Text('DEVIS · FACTURES · PAIEMENTS',
                  style: AppFonts.mono(size: 11.5, color: AppColors.goldLight).copyWith(letterSpacing: 1.2)),
              const SizedBox(height: 40),
              TextButton(
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                ),
                child: Text('Entrer →',
                    style: AppFonts.mono(size: 11, color: AppColors.paper.withOpacity(0.7))
                        .copyWith(decoration: TextDecoration.underline)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
