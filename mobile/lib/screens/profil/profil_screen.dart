import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../services/app_settings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/company_logo.dart';
import '../../widgets/install_app_button.dart';
import '../auth/login_screen.dart';
import '../catalogue/catalogue_screen.dart';
import '../support/user_support_screen.dart';
import '../../services/shop_session.dart';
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
          language: c.language,
          brandColor: c.brandColor,
          accentColor: c.accentColor,
          docShape: c.docShape,
          ownerName: c.ownerName,
        );
      }
      AppSettings.instance.applyCompany(company);
      setState(() {
        _isStaff = ApiService.instance.isStaff;
        _company = company;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isStaff = ApiService.instance.isStaff);
    }
  }

  Future<void> _pickLanguage() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (ctx) => _ChoiceSheet(
        title: S.t('chooseLanguage'),
        options: AppSettings.languages,
        current: AppSettings.instance.language,
      ),
    );
    if (selected == null) return;
    final ok = await AppSettings.instance.setLanguage(selected);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? S.t('prefsSaved') : S.t('prefsSaveFailed'))),
    );
  }

  Future<void> _pickCurrency() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (ctx) => _ChoiceSheet(
        title: S.t('chooseCurrency'),
        options: AppSettings.currencies,
        current: AppSettings.instance.currency,
      ),
    );
    if (selected == null) return;
    final ok = await AppSettings.instance.setCurrency(selected);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? S.t('prefsSaved') : S.t('prefsSaveFailed'))),
    );
  }

  Future<void> _logout() async {
    ShopSession.instance.clear();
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
        title: Text(S.t('profile'), style: AppFonts.display(size: 20, weight: FontWeight.w600)),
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
                CompanyLogo(
                  url: _company.logoUrl,
                  initials: _company.initials,
                  size: 64,
                  radius: 16,
                  background: accent,
                  foreground: brand,
                ),
                const SizedBox(height: 10),
                Text(
                  _company.companyName.isEmpty ? 'DEVI PRO' : _company.companyName,
                  style: AppFonts.display(size: 18, weight: FontWeight.w600, color: AppColors.paper),
                ),
                const SizedBox(height: 4),
                Text(
                  _company.rccmNif.isEmpty ? S.t('completeProfile') : _company.rccmNif,
                  style: AppFonts.mono(size: 11, color: accent),
                ),
              ],
            ),
          ),
          SectionLabel(S.t('company')),
          _settingsRow(S.t('address'), _company.address.isEmpty ? '—' : _company.address),
          _settingsRow(S.t('phone'), _company.phone.isEmpty ? '—' : _company.phone),
          InkWell(
            onTap: _pickCurrency,
            child: _settingsRow(S.t('currency'), '${AppSettings.instance.currencyLabel} →'),
          ),
          _settingsRow(
            S.t('profileKind'),
            ApiService.instance.isMerchant ? S.t('kindCommercant') : S.t('kindPrestataire'),
          ),
          InkWell(
            onTap: () async {
              final saved = await Navigator.of(context).push<bool>(
                MaterialPageRoute(builder: (_) => const CompanyEditScreen()),
              );
              if (saved == true) _load();
            },
            child: _settingsRow(S.t('customizeDocs'), S.t('logoColors')),
          ),
          if (!ApiService.instance.isMerchant)
            InkWell(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CatalogueScreen())),
              child: _settingsRow(S.t('catalog'), '→'),
            ),
          SectionLabel(S.t('account')),
          InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const UserSupportScreen()),
            ),
            child: _settingsRow(S.t('helpReports'), S.t('declareProblem')),
          ),
          const InstallAppButton(outlined: false),
          _settingsRow(S.t('notifications'), S.t('enabled')),
          InkWell(
            onTap: _pickLanguage,
            child: _settingsRow(S.t('language'), '${AppSettings.instance.languageLabel} →'),
          ),
          if (_isStaff)
            InkWell(
              onTap: widget.onEnterAdmin,
              child: _settingsRow(S.t('adminSpace'), S.t('open')),
            ),
          InkWell(
            onTap: _logout,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
              child: Text(S.t('logout'), style: AppFonts.body(size: 13.5, color: AppColors.terracotta)),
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

class _ChoiceSheet extends StatelessWidget {
  final String title;
  final List<(String, String)> options;
  final String current;
  const _ChoiceSheet({required this.title, required this.options, required this.current});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(title, style: AppFonts.display(size: 18, weight: FontWeight.w600, color: AppColors.navy)),
            ),
            ...options.map((o) => ListTile(
                  title: Text(o.$2, style: AppFonts.body(size: 14, weight: FontWeight.w600)),
                  subtitle: Text(o.$1, style: AppFonts.mono(size: 11)),
                  trailing: current == o.$1 ? const Icon(Icons.check, color: AppColors.green) : null,
                  onTap: () => Navigator.pop(context, o.$1),
                )),
          ],
        ),
      ),
    );
  }
}
