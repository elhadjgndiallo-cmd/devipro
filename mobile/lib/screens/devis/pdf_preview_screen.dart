import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class PdfPreviewScreen extends StatelessWidget {
  final Quote quote;
  const PdfPreviewScreen({super.key, required this.quote});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF3A3A3A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3A3A3A),
        elevation: 0,
        title: Text('Aperçu PDF', style: AppFonts.display(size: 18, weight: FontWeight.w600, color: Colors.white)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(6),
            boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 30, offset: Offset(0, 10))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.only(bottom: 14),
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.navy, width: 2))),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('MEDO SARL', style: AppFonts.display(size: 17, weight: FontWeight.w700, color: AppColors.navy)),
                        const SizedBox(height: 3),
                        Text('Conakry, Guinée\n+224 6XX XX XX XX', style: AppFonts.mono(size: 9.5)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('DEVIS', style: AppFonts.display(size: 15, weight: FontWeight.w700, color: AppColors.gold)),
                        Text(quote.number, style: AppFonts.mono(size: 9.5)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text('Facturé à', style: AppFonts.mono(size: 9.5)),
              const SizedBox(height: 4),
              Text(quote.client.name, style: AppFonts.body(size: 13, weight: FontWeight.w600)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.only(bottom: 6),
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('DESCRIPTION', style: AppFonts.mono(size: 8.5, color: AppColors.inkSoft)),
                    Text('MONTANT', style: AppFonts.mono(size: 8.5, color: AppColors.inkSoft)),
                  ],
                ),
              ),
              ...quote.items.map((line) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(line.description, style: AppFonts.body(size: 11.5))),
                        Text(formatGnf(line.amount).replaceAll(' GNF', ''), style: AppFonts.body(size: 11.5)),
                      ],
                    ),
                  )),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: Text('Total : ${formatGnf(quote.total)}',
                    style: AppFonts.display(size: 16, weight: FontWeight.w700, color: AppColors.navy)),
              ),
              if (quote.status == QuoteStatus.paye) ...[
                const SizedBox(height: 22),
                Center(child: SealStamp(text: 'PAYÉ', size: 56)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
