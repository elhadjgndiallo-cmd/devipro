import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class CatalogueScreen extends StatelessWidget {
  const CatalogueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: const DpTopBar(title: 'Catalogue'),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          SectionLabel('Services & produits (${MockData.services.length})'),
          ...MockData.services.map((s) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.name, style: AppFonts.body(size: 13.5, weight: FontWeight.w600)),
                          const SizedBox(height: 3),
                          Text(s.unit, style: AppFonts.mono(size: 10.5)),
                        ],
                      ),
                    ),
                    Text(formatGnf(s.unitPrice), style: AppFonts.mono(size: 13, weight: FontWeight.w600, color: AppColors.navy)),
                  ],
                ),
              )),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: InkWell(
              onTap: () => ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('Formulaire à brancher sur POST /api/catalog/'))),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.gold, width: 1.5),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Text('+ Ajouter un service', style: AppFonts.body(size: 13, weight: FontWeight.w600, color: AppColors.gold)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
