import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem(this.icon, this.label);
}

List<_NavItem> get _userItems => [
  _NavItem(Icons.home_rounded, S.t('navHome')),
  _NavItem(Icons.description_rounded, S.t('navQuotes')),
  _NavItem(Icons.people_alt_rounded, S.t('navClients')),
  _NavItem(Icons.person_rounded, S.t('navProfile')),
];

List<_NavItem> get _merchantItems => [
  _NavItem(Icons.home_rounded, S.t('navHome')),
  _NavItem(Icons.inventory_2_rounded, S.t('navStock')),
  _NavItem(Icons.point_of_sale_rounded, S.t('navCash')),
  _NavItem(Icons.bar_chart_rounded, S.t('navReports')),
  _NavItem(Icons.person_rounded, S.t('navProfile')),
];

const _adminItems = [
  _NavItem(Icons.home_rounded, 'TABLEAU'),
  _NavItem(Icons.apartment_rounded, 'ENTREPRISES'),
  _NavItem(Icons.bar_chart_rounded, 'STATS'),
  _NavItem(Icons.support_agent_rounded, 'SUPPORT'),
];

/// Barre de navigation basse — reprend `.dp-navbar` de la maquette.
/// [activeColor] est bleu marine en mode utilisateur, terracotta en mode admin.
class DpBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool admin;
  final bool merchant;

  const DpBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.admin = false,
    this.merchant = false,
  });

  @override
  Widget build(BuildContext context) {
    final items = admin ? _adminItems : (merchant ? _merchantItems : _userItems);
    final activeColor = admin ? AppColors.terracotta : AppColors.navy;

    return SafeArea(
      top: false,
      child: Container(
        height: 62,
        decoration: const BoxDecoration(
          color: AppColors.paper,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          children: List.generate(items.length, (i) {
            final selected = i == currentIndex;
            final color = selected ? activeColor : AppColors.inkSoft;
            return Expanded(
              child: InkWell(
                onTap: () => onTap(i),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(items[i].icon, size: 22, color: color),
                    const SizedBox(height: 2),
                    Text(items[i].label, style: AppFonts.mono(size: 9.5, color: color)),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// Bouton d'action flottant doré (`.dp-fab`).
class DpFab extends StatelessWidget {
  final VoidCallback onPressed;
  const DpFab({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onPressed,
      backgroundColor: AppColors.gold,
      foregroundColor: AppColors.navy,
      elevation: 4,
      child: const Icon(Icons.add, size: 26),
    );
  }
}
