import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class AdminStatsScreen extends StatelessWidget {
  const AdminStatsScreen({super.key});

  static const _values = [0.30, 0.40, 0.35, 0.55, 0.48, 0.80];
  static const _labels = ['Fév', 'Mar', 'Avr', 'Mai', 'Juin', 'Juil'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Statistiques', style: AppFonts.display(size: 20, weight: FontWeight.w600, color: AppColors.terracotta)),
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
            child: Row(
              children: [
                Expanded(child: _kpi('Devis / mois', '3 108')),
                const SizedBox(width: 10),
                Expanded(child: _kpi('Croissance', '+18%')),
              ],
            ),
          ),
          const SectionLabel('Nouvelles entreprises'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
            child: SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(_values.length, (i) {
                  final isLast = i == _values.length - 1;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3.5),
                      child: FractionallySizedBox(
                        heightFactor: _values[i],
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isLast ? AppColors.terracotta : AppColors.line,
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
            child: Row(children: _labels.map((m) => Expanded(child: Center(child: Text(m, style: AppFonts.mono(size: 8.5))))).toList()),
          ),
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
