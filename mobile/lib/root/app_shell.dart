import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/auth/access_blocked_screen.dart';
import '../services/api_service.dart';
import '../services/app_settings.dart';
import '../screens/admin/admin_stats_screen.dart';
import '../screens/admin/admin_support_screen.dart';
import '../screens/admin/admin_users_screen.dart';
import '../screens/clients/clients_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/devis/devis_list_screen.dart';
import '../screens/devis/new_devis_screen.dart';
import '../screens/merchant/cash_screen.dart';
import '../screens/merchant/merchant_home_screen.dart';
import '../screens/merchant/new_sale_screen.dart';
import '../screens/merchant/reports_screen.dart';
import '../screens/merchant/shop_dialogs.dart';
import '../screens/merchant/stock_screen.dart';
import '../screens/profil/profil_screen.dart';
import '../services/shop_session.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav.dart';

/// Coquille de navigation principale : gère les 4 onglets (bas de la
/// maquette) et bascule vers l'Espace Admin uniquement si le compte
/// a le rôle is_staff (attribué par un administrateur).
class AppShell extends StatefulWidget {
  final bool admin;
  const AppShell({super.key, required this.admin});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  int _index = 0;
  int _dataTick = 0;
  final Set<int> _opened = {0};
  Timer? _accessTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ensureAccess();
    if (!widget.admin && ApiService.instance.isMerchant) {
      ShopSession.instance.load();
    }
    _accessTimer = Timer.periodic(const Duration(minutes: 2), (_) => _ensureAccess());
  }

  @override
  void dispose() {
    _accessTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _ensureAccess();
  }

  Future<void> _ensureAccess() async {
    if (widget.admin || ApiService.instance.isStaff) return;
    try {
      await ApiService.instance.me();
    } catch (_) {}
    if (!mounted) return;
    if (ApiService.instance.canUseApp) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AccessBlockedScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.admin && ApiService.instance.isStaff) return _buildAdmin();
    if (ApiService.instance.isMerchant) return _buildMerchant();
    return _buildUser();
  }

  Widget _buildMerchant() {
    return ListenableBuilder(
      listenable: Listenable.merge([AppSettings.instance, ShopSession.instance]),
      builder: (context, _) {
        final screens = [
          MerchantHomeScreen(key: ValueKey('mhome-$_dataTick'), onNavigateToTab: _goTo),
          if (_opened.contains(1)) StockScreen(key: ValueKey('stock-$_dataTick')) else const SizedBox.shrink(),
          if (_opened.contains(2)) CashScreen(key: ValueKey('cash-$_dataTick')) else const SizedBox.shrink(),
          if (_opened.contains(3)) ReportsScreen(key: ValueKey('rep-$_dataTick')) else const SizedBox.shrink(),
          if (_opened.contains(4))
            ProfilScreen(onEnterAdmin: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AppShell(admin: true)),
              );
            })
          else
            const SizedBox.shrink(),
        ];
        final showFab = _index == 0 || _index == 1 || _index == 2;
        return Scaffold(
          body: SafeArea(bottom: false, child: IndexedStack(index: _index, children: screens)),
          floatingActionButton: showFab ? DpFab(onPressed: _merchantFab) : null,
          bottomNavigationBar: DpBottomNav(currentIndex: _index, onTap: _goTo, merchant: true),
        );
      },
    );
  }

  Future<void> _merchantFab() async {
    if (_index == 1) {
      final saved = await showProductEditor(context);
      if (saved && mounted) setState(() => _dataTick++);
      return;
    }
    if (ShopSession.instance.shops.isEmpty) {
      final created = await showShopEditor(context);
      if (created != null) {
        await ShopSession.instance.load();
        if (mounted) setState(() => _dataTick++);
      }
      return;
    }
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const NewSaleScreen()),
    );
    if (saved == true && mounted) setState(() => _dataTick++);
  }

  // ---------------- Mode utilisateur ----------------

  Widget _buildUser() {
    return ListenableBuilder(
      listenable: AppSettings.instance,
      builder: (context, _) {
    final screens = [
      DashboardScreen(key: ValueKey('dash-$_dataTick'), onNavigateToTab: _goTo),
      if (_opened.contains(1)) DevisListScreen(key: ValueKey('quotes-$_dataTick')) else const SizedBox.shrink(),
      if (_opened.contains(2)) const ClientsScreen() else const SizedBox.shrink(),
      if (_opened.contains(3))
        ProfilScreen(onEnterAdmin: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AppShell(admin: true)),
          );
        })
      else
        const SizedBox.shrink(),
    ];

    final showFab = _index == 0 || _index == 1;

    return Scaffold(
      body: SafeArea(bottom: false, child: IndexedStack(index: _index, children: screens)),
      floatingActionButton: showFab
          ? DpFab(
              onPressed: () async {
                final navigator = Navigator.of(context);
                final kind = await _pickDocKind();
                if (kind == null || !mounted) return;
                final saved = await navigator.push<bool>(
                  MaterialPageRoute(builder: (_) => NewDevisScreen(kind: kind)),
                );
                if (saved == true && mounted) setState(() => _dataTick++);
              },
            )
          : null,
      bottomNavigationBar: DpBottomNav(currentIndex: _index, onTap: _goTo),
    );
      },
    );
  }

  // ---------------- Mode admin ----------------

  Widget _buildAdmin() {
    final screens = [
      AdminDashboardScreen(onExit: _exitAdmin),
      if (_opened.contains(1)) const AdminUsersScreen() else const SizedBox.shrink(),
      if (_opened.contains(2)) const AdminStatsScreen() else const SizedBox.shrink(),
      if (_opened.contains(3)) const AdminSupportScreen() else const SizedBox.shrink(),
    ];

    return Scaffold(
      body: SafeArea(bottom: false, child: IndexedStack(index: _index, children: screens)),
      bottomNavigationBar: DpBottomNav(currentIndex: _index, onTap: _goTo, admin: true),
    );
  }

  void _goTo(int i) => setState(() {
        _opened.add(i);
        _index = i;
      });

  void _exitAdmin() => Navigator.of(context).pop();

  Future<DocKind?> _pickDocKind() {
    return showModalBottomSheet<DocKind>(
      context: context,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(
                  S.t('newDocument'),
                  style: AppFonts.display(size: 18, weight: FontWeight.w600, color: AppColors.navy),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined, color: AppColors.navy),
                title: Text(S.t('newQuote'), style: AppFonts.body(size: 15, weight: FontWeight.w600)),
                subtitle: Text(S.t('newQuoteHint'), style: AppFonts.mono(size: 11)),
                onTap: () => Navigator.pop(ctx, DocKind.devis),
              ),
              ListTile(
                leading: const Icon(Icons.local_offer_outlined, color: AppColors.gold),
                title: Text(S.t('newOffer'), style: AppFonts.body(size: 15, weight: FontWeight.w600)),
                subtitle: Text(S.t('newOfferHint'), style: AppFonts.mono(size: 11)),
                onTap: () => Navigator.pop(ctx, DocKind.offre),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
