import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class AdminSupportScreen extends StatelessWidget {
  const AdminSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final open = MockData.tickets.where((t) => t.status == TicketStatus.ouvert).length;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Support', style: AppFonts.display(size: 20, weight: FontWeight.w600, color: AppColors.terracotta)),
      ),
      body: ListView(
        children: [
          SectionLabel('Signalements ouverts ($open)'),
          ...MockData.tickets.map((t) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(t.subject, style: AppFonts.body(size: 13, weight: FontWeight.w600))),
                        StatusBadge(
                          label: t.status == TicketStatus.ouvert ? 'Ouvert' : 'Résolu',
                          color: t.status == TicketStatus.ouvert ? AppColors.gold : AppColors.green,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('${t.company} · ${t.timeAgo}', style: AppFonts.mono(size: 10.5)),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
