import 'package:flutter/material.dart';

import '../screens/admin/admin_dashboard_screen.dart';
import '../services/api_service.dart';
import '../services/app_settings.dart';
import '../screens/admin/admin_stats_screen.dart';
import '../screens/admin/admin_support_screen.dart';
import '../screens/admin/admin_users_screen.dart';
import '../screens/clients/clients_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/devis/devis_list_screen.dart';
import '../screens/devis/new_devis_screen.dart';
import '../screens/profil/profil_screen.dart';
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

class _AppShellState extends State<AppShell> {
  int _index = 0;
  int _dataTick = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.admin && ApiService.instance.isStaff) return _buildAdmin();
    return _buildUser();
  }

  // ---------------- Mode utilisateur ----------------

  Widget _buildUser() {
    return ListenableBuilder(
      listenable: AppSettings.instance,
      builder: (context, _) {
    final screens = [
      DashboardScreen(key: ValueKey('dash-$_dataTick'), onNavigateToTab: _goTo),
      DevisListScreen(key: ValueKey('quotes-$_dataTick')),
      const ClientsScreen(),
      ProfilScreen(onEnterAdmin: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AppShell(admin: true)),
        );
      }),
    ];

    final showFab = _index == 0 || _index == 1;

    return Scaffold(
      body: SafeArea(bottom: false, child: IndexedStack(index: _index, children: screens)),
      floatingActionButton: showFab
          ? DpFab(
              onPressed: () async {
                final saved = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(builder: (_) => const NewDevisScreen()),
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
      const AdminUsersScreen(),
      const AdminStatsScreen(),
      const AdminSupportScreen(),
    ];

    return Scaffold(
      body: SafeArea(bottom: false, child: IndexedStack(index: _index, children: screens)),
      bottomNavigationBar: DpBottomNav(currentIndex: _index, onTap: _goTo, admin: true),
    );
  }

  void _goTo(int i) => setState(() => _index = i);

  void _exitAdmin() => Navigator.of(context).pop();
}
