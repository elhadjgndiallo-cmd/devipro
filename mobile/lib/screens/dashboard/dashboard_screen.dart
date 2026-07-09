import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../devis/devis_detail_screen.dart';
import '../stats/stats_screen.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateToTab;
  const DashboardScreen({super.key, required this.onNavigateToTab});

  @override
  Widget build(BuildContext context) {
    final quotes = MockData.quotes.take(4).toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bonjour, Mamadou 👋', style: AppFonts.body(size: 12.5, color: AppColors.inkSoft)),
                Text('MEDO SARL', style: AppFonts.display(size: 22, weight: FontWeight.w600, color: AppColors.navy)),
              ],
            ),
          ),
          SizedBox(
            height: 92,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
              children: [
                const StatCard.dark(label: 'Devis ce mois', value: '14'),
                const SizedBox(width: 10),
                StatCard.gold(
                  label: 'Revenus',
                  value: '18,4M GNF',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StatsScreen())),
                ),
                const SizedBox(width: 10),
                const StatCard.outline(label: 'Impayés', value: '3,2M GNF'),
              ],
            ),
          ),
          const SectionLabel('Devis récents'),
          ...quotes.map((q) => _QuoteRow(quote: q)),
        ],
      ),
    );
  }
}

class _QuoteRow extends StatelessWidget {
  final Quote quote;
  const _QuoteRow({required this.quote});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DevisDetailScreen(quote: quote))),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
        child: Row(
          children: [
            InitialsAvatar(initials: quote.client.initials),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(quote.client.name, style: AppFonts.body(size: 14, weight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text('${quote.number} · ${_shortDate(quote.date)}', style: AppFonts.mono(size: 10.5)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(formatGnf(quote.total).replaceAll(' GNF', ''),
                    style: AppFonts.mono(size: 13, weight: FontWeight.w600, color: AppColors.ink)),
                const SizedBox(height: 4),
                StatusBadge.quote(quote.status),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _shortDate(DateTime d) {
    const months = ['jan.', 'fév.', 'mar.', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sep.', 'oct.', 'nov.', 'déc.'];
    return '${d.day} ${months[d.month - 1]}';
  }
}
