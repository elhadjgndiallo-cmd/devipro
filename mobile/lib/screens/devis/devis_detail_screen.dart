import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/rich_markup.dart';
import '../invoices/invoice_detail_screen.dart';
import 'new_devis_screen.dart';
import 'pdf_preview_screen.dart';

class DevisDetailScreen extends StatefulWidget {
  final Quote quote;
  const DevisDetailScreen({super.key, required this.quote});

  @override
  State<DevisDetailScreen> createState() => _DevisDetailScreenState();
}

class _DevisDetailScreenState extends State<DevisDetailScreen> {
  late Quote quote;
  bool _changed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    quote = widget.quote;
    if (quote.id.isNotEmpty) _reload();
  }

  Future<void> _reload() async {
    try {
      final raw = await ApiService.instance.quote(quote.id);
      if (!mounted || raw is! Map) return;
      setState(() => quote = Quote.fromJson(Map<String, dynamic>.from(raw)));
    } catch (_) {}
  }

  Future<void> _openInvoice([InvoiceDoc? existing]) async {
    try {
      InvoiceDoc doc = existing ??
          InvoiceDoc.fromJson(Map<String, dynamic>.from(
            (await ApiService.instance.invoice(quote.invoiceId!)) as Map,
          ));
      if (!mounted) return;
      final changed = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => InvoiceDetailScreen(invoice: doc)),
      );
      if (changed == true) {
        _changed = true;
        await _reload();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _convert() async {
    setState(() => _busy = true);
    try {
      final raw = await ApiService.instance.convertToInvoice(quote.id);
      _changed = true;
      await _reload();
      if (!mounted) return;
      setState(() => _busy = false);
      if (raw is Map) {
        await _openInvoice(InvoiceDoc.fromJson(Map<String, dynamic>.from(raw)));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _edit() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => NewDevisScreen(existing: quote)),
    );
    if (saved == true) {
      _changed = true;
      await _reload();
    }
  }

  String _fmtDate(DateTime d) {
    const months = ['jan.', 'fév.', 'mar.', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sep.', 'oct.', 'nov.', 'déc.'];
    return '${d.day} ${months[d.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => Navigator.of(context).pop(_changed),
        ),
        title: Text(quote.isOffer ? 'Détail offre' : 'Détail devis',
            style: AppFonts.display(size: 20, weight: FontWeight.w600, color: AppColors.ink)),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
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
                    Text('${quote.kind.label} · ${quote.number}', style: AppFonts.mono(size: 11)),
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
          if (quote.isOffer && quote.offerTitle.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Text(quote.offerTitle, style: AppFonts.display(size: 16, weight: FontWeight.w700, color: AppColors.navy)),
            ),
          if (quote.isOffer && quote.sections.isNotEmpty) ...[
            const SectionLabel('Contenu'),
            ...quote.sections.map((s) => Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (s.heading.isNotEmpty)
                        Text(s.heading, style: AppFonts.body(size: 13.5, weight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      RichMarkup.toWidget(s.body, baseSize: 12.5),
                    ],
                  ),
                )),
          ],
          SectionLabel(quote.isOffer ? 'Formule de partenariat' : 'Articles'),
          ...quote.items.map((line) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: quote.isOffer
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(line.label.isEmpty ? RichMarkup.plain(line.description) : line.label,
                              style: AppFonts.body(size: 13.5, weight: FontWeight.w700)),
                          if (line.description.trim().isNotEmpty) ...[
                            const SizedBox(height: 4),
                            RichMarkup.toWidget(line.description, baseSize: 12),
                          ],
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${formatGnf(line.unitPrice)}${line.unit.isEmpty ? '' : ' ${line.unit}'}',
                              style: AppFonts.mono(size: 12, weight: FontWeight.w600),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(line.description, style: AppFonts.body(size: 13))),
                          Text('${line.quantity.toStringAsFixed(0)} × ${formatGnf(line.unitPrice)}',
                              style: AppFonts.mono(size: 12, color: AppColors.inkSoft)),
                        ],
                      ),
              )),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                if (quote.taxRate > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('TVA (${quote.taxRate.toStringAsFixed(0)}%)',
                            style: AppFonts.mono(size: 12, color: AppColors.inkSoft)),
                        Text(formatGnf(quote.taxAmount), style: AppFonts.mono(size: 12, color: AppColors.inkSoft)),
                      ],
                    ),
                  ),
                Container(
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
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => PdfPreviewScreen(quote: quote)),
                        ),
                        child: const Text('Aperçu'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.navy),
                        onPressed: quote.status == QuoteStatus.paye ? null : _edit,
                        child: const Text('Modifier'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _busy || quote.status == QuoteStatus.refuse
                        ? null
                        : (quote.hasInvoice ? () => _openInvoice() : _convert),
                    child: _busy
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(quote.hasInvoice
                            ? 'Voir la facture${quote.invoiceNumber == null ? '' : ' ${quote.invoiceNumber}'}'
                            : 'Transformer en facture'),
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
