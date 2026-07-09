import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'pdf_preview_screen.dart';

class DevisDetailScreen extends StatelessWidget {
  final Quote quote;
  const DevisDetailScreen({super.key, required this.quote});

  String _fmtDate(DateTime d) {
    const months = ['jan.', 'fév.', 'mar.', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sep.', 'oct.', 'nov.', 'déc.'];
    return '${d.day} ${months[d.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: const DpTopBar(title: 'Détail devis'),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(20, 4, 20, 6),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.paper,
              border: Border.all(color: AppColors.line, width: 1.5),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Stack(
              children: [
                if (quote.status == QuoteStatus.paye)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: SealStamp(text: 'Payé\n${_fmtDate(quote.date)}'),
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(quote.number, style: AppFonts.mono(size: 11)),
                    const SizedBox(height: 4),
                    Text(quote.client.name,
                        style: AppFonts.display(size: 19, weight: FontWeight.w600, color: AppColors.navy)),
                    const SizedBox(height: 6),
                    Text('Émis le ${_fmtDate(quote.date)}', style: AppFonts.body(size: 11.5, color: AppColors.inkSoft)),
                  ],
                ),
              ],
            ),
          ),
          const SectionLabel('Articles'),
          ...quote.items.map((line) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(line.description, style: AppFonts.body(size: 13))),
                    Text('${line.quantity.toStringAsFixed(0)} × ${formatGnf(line.unitPrice)}',
                        style: AppFonts.mono(size: 12, color: AppColors.inkSoft)),
                  ],
                ),
              )),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.line))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total', style: AppFonts.body(size: 14, weight: FontWeight.w700)),
                Text(formatGnf(quote.total),
                    style: AppFonts.body(size: 14, weight: FontWeight.w700, color: AppColors.navy)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => PdfPreviewScreen(quote: quote))),
                    child: const Text('Voir PDF'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.navy),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Partage indisponible dans cette démo.')),
                      );
                    },
                    child: const Text('Partager'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
