import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'admin_user_detail_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  final VoidCallback onExit;
  const AdminDashboardScreen({super.key, required this.onExit});

  @override
  Widget build(BuildContext context) {
    final recent = MockData.companies.take(3).toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Espace Admin', style: AppFonts.display(size: 20, weight: FontWeight.w600, color: AppColors.terracotta)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: InkWell(
                onTap: onExit,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: AppColors.terracotta, borderRadius: BorderRadius.circular(20)),
                  child: Text('Quitter ←', style: AppFonts.mono(size: 9, color: AppColors.paper).copyWith(letterSpacing: 0.5)),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
            child: Row(
              children: [
                Expanded(child: _kpi('Entreprises actives', '246')),
                const SizedBox(width: 10),
                Expanded(child: _kpi('Nouveaux (7j)', '12')),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
            child: Row(
              children: [
                Expanded(child: _kpi('Devis générés (30j)', '3 108')),
                const SizedBox(width: 10),
                Expanded(child: _kpi('Signalements ouverts', '4')),
              ],
            ),
          ),
          const SectionLabel('Dernières inscriptions'),
          ...recent.map((c) => InkWell(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AdminUserDetailScreen(company: c))),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
                  child: Row(
                    children: [
                      InitialsAvatar(initials: c.initials, rounded: false, bg: AppColors.terracotta, fg: AppColors.paper),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.companyName, style: AppFonts.body(size: 13.5, weight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text('Inscrit le ${c.joinedAt.day}/${c.joinedAt.month}', style: AppFonts.mono(size: 10)),
                          ],
                        ),
                      ),
                      StatusBadge.company(c.status),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _kpi(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bg,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: AppFonts.mono(size: 9)),
          const SizedBox(height: 5),
          Text(value, style: AppFonts.display(size: 17, weight: FontWeight.w600, color: AppColors.navy)),
        ],
      ),
    );
  }
}
