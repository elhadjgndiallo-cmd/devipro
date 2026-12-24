import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/install_app_button.dart';
import '../auth/login_screen.dart';
import '../catalogue/catalogue_screen.dart';
import 'company_edit_screen.dart';

class ProfilScreen extends StatefulWidget {
  final VoidCallback onEnterAdmin;
  const ProfilScreen({super.key, required this.onEnterAdmin});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  bool _isStaff = false;
  CompanyProfile _company = const CompanyProfile();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await ApiService.instance.me();
      final raw = await ApiService.instance.myCompany();
      if (!mounted) return;
      CompanyProfile company = _company;
      if (raw is Map) {
        final c = CompanyProfile.fromJson(Map<String, dynamic>.from(raw));
        company = CompanyProfile(
          id: c.id,
          companyName: c.companyName,
          logoUrl: ApiService.instance.resolveMedia(c.logoUrl),
          address: c.address,
          phone: c.phone,
          email: c.email,
          rccmNif: c.rccmNif,
          currency: c.currency,
          brandColor: c.brandColor,
          accentColor: c.accentColor,
          docShape: c.docShape,
          ownerName: c.ownerName,
        );
      }
      setState(() {
        _isStaff = ApiService.instance.isStaff;
        _company = company;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isStaff = ApiService.instance.isStaff);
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
    final brand = colorFromHex(_company.brandColor);
    final accent = colorFromHex(_company.accentColor, fallback: AppColors.gold);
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
            decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(AppRadius.lg)),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(16)),
                  child: _company.logoUrl.isNotEmpty
                      ? Image.network(_company.logoUrl, width: 64, height: 64, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Text(_company.initials,
                              style: AppFonts.display(size: 22, weight: FontWeight.w700, color: brand)))
                      : Text(_company.initials, style: AppFonts.display(size: 22, weight: FontWeight.w700, color: brand)),
                ),
                const SizedBox(height: 10),
                Text(
                  _company.companyName.isEmpty ? 'DEVI PRO' : _company.companyName,
                  style: AppFonts.display(size: 18, weight: FontWeight.w600, color: AppColors.paper),
                ),
                const SizedBox(height: 4),
                Text(
                  _company.rccmNif.isEmpty ? 'Complétez votre profil entreprise' : _company.rccmNif,
                  style: AppFonts.mono(size: 11, color: accent),
                ),
              ],
            ),
          ),
          const SectionLabel('Entreprise'),
          _settingsRow('Adresse', _company.address.isEmpty ? '—' : _company.address),
          _settingsRow('Téléphone', _company.phone.isEmpty ? '—' : _company.phone),
          _settingsRow('Devise', _company.currency),
          InkWell(
            onTap: () async {
              final saved = await Navigator.of(context).push<bool>(
                MaterialPageRoute(builder: (_) => const CompanyEditScreen()),
              );
              if (saved == true) _load();
            },
            child: _settingsRow('Personnaliser devis & factures', 'Logo, couleurs →'),
          ),
          InkWell(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CatalogueScreen())),
            child: _settingsRow('Catalogue de services', '→'),
          ),
          const SectionLabel('Compte'),
          const InstallAppButton(outlined: false),
          _settingsRow('Notifications', 'Activées'),
          _settingsRow('Langue', 'Français'),
          if (_isStaff)
            InkWell(
              onTap: widget.onEnterAdmin,
              child: _settingsRow('Espace administrateur', 'Ouvrir →'),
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
        children: [
          Expanded(child: Text(label, style: AppFonts.body(size: 13.5))),
          const SizedBox(width: 12),
          Flexible(
            child: Text(value, textAlign: TextAlign.right, overflow: TextOverflow.ellipsis,
                style: AppFonts.mono(size: 11.5, color: AppColors.inkSoft)),
          ),
        ],
      ),
    );
  }
}
