import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: const DpTopBar(title: 'Statistiques'),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
            child: Row(
              children: [
                Expanded(child: _kpiCard("Taux d'acceptation", '72%')),
                const SizedBox(width: 10),
                Expanded(child: _kpiCard('Impayés', '3,2M GNF')),
              ],
            ),
          ),
          const SectionLabel('Revenus mensuels (GNF)'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
            child: SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(MockData.monthlyRevenue.length, (i) {
                  final isLast = i == MockData.monthlyRevenue.length - 1;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3.5),
                      child: FractionallySizedBox(
                        heightFactor: MockData.monthlyRevenue[i],
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isLast ? AppColors.gold : AppColors.line,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: MockData.monthLabels
                  .map((m) => Expanded(child: Center(child: Text(m, style: AppFonts.mono(size: 8.5)))))
                  .toList(),
            ),
          ),
          const SectionLabel('Répartition des statuts'),
          _statusRow('Payés', '54%'),
          _statusRow('Envoyés', '28%'),
          _statusRow('Brouillons', '12%'),
          _statusRow('Refusés', '6%', last: true),
        ],
      ),
    );
  }

  Widget _kpiCard(String label, String value) {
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

  Widget _statusRow(String label, String value, {bool last = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppFonts.body(size: 13)),
          Text(value, style: AppFonts.mono(size: 12, color: AppColors.inkSoft)),
        ],
      ),
    );
  }
}
