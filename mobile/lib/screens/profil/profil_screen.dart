import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../auth/login_screen.dart';
import '../catalogue/catalogue_screen.dart';

class ProfilScreen extends StatefulWidget {
  final VoidCallback onEnterAdmin;
  const ProfilScreen({super.key, required this.onEnterAdmin});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  bool _adminMode = false;

  Future<void> _logout() async {
    // Sécurité : on invalide les tokens stockés localement (accès et
    // rafraîchissement) avant de renvoyer l'utilisateur vers la connexion.
    await ApiService.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Profil', style: AppFonts.display(size: 20, weight: FontWeight.w600)),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(20, 8, 20, 18),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(AppRadius.lg)),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(16)),
                  child: Text('M', style: AppFonts.display(size: 22, weight: FontWeight.w700, color: AppColors.navy)),
                ),
                const SizedBox(height: 10),
                Text('MEDO SARL', style: AppFonts.display(size: 18, weight: FontWeight.w600, color: AppColors.paper)),
                const SizedBox(height: 4),
                Text('RCCM GC-KAL/2024/B/0192', style: AppFonts.mono(size: 11, color: AppColors.goldLight)),
              ],
            ),
          ),
          const SectionLabel('Entreprise'),
          _settingsRow('Adresse', 'Conakry, Guinée'),
          _settingsRow('Téléphone', '+224 6XX XX XX XX'),
          _settingsRow('Devise', 'GNF'),
          InkWell(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CatalogueScreen())),
            child: _settingsRow('Catalogue de services', '18 →'),
          ),
          const SectionLabel('Compte'),
          _settingsRow('Notifications', 'Activées'),
          _settingsRow('Langue', 'Français'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Mode Administrateur', style: AppFonts.body(size: 13.5)),
                Switch(
                  value: _adminMode,
                  activeColor: AppColors.terracotta,
                  onChanged: (v) {
                    setState(() => _adminMode = v);
                    if (v) widget.onEnterAdmin();
                  },
                ),
              ],
            ),
          ),
          InkWell(
            onTap: _logout,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
              child: Text('Déconnexion', style: AppFonts.body(size: 13.5, color: AppColors.terracotta)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingsRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppFonts.body(size: 13.5)),
          Text(value, style: AppFonts.mono(size: 11.5, color: AppColors.inkSoft)),
        ],
      ),
    );
  }
}
