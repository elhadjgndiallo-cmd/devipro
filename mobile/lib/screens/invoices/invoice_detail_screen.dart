import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../devis/pdf_preview_screen.dart';

class InvoiceDetailScreen extends StatefulWidget {
  final InvoiceDoc invoice;
  const InvoiceDetailScreen({super.key, required this.invoice});

  @override
  State<InvoiceDetailScreen> createState() => _InvoiceDetailScreenState();
}

class _InvoiceDetailScreenState extends State<InvoiceDetailScreen> {
  late InvoiceDoc invoice;
  bool _busy = false;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    invoice = widget.invoice;
    if (invoice.id.isNotEmpty) _reload();
  }

  Future<void> _reload() async {
    try {
      final raw = await ApiService.instance.invoice(invoice.id);
      if (!mounted || raw is! Map) return;
      setState(() => invoice = InvoiceDoc.fromJson(Map<String, dynamic>.from(raw)));
    } catch (_) {}
  }

  String _fmtDate(DateTime d) {
    const months = ['jan.', 'fév.', 'mar.', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sep.', 'oct.', 'nov.', 'déc.'];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  Future<void> _pay() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _PaymentSheet(invoice: invoice),
    );
    if (saved == true) {
      _changed = true;
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(invoice.isPaid ? 'Facture réglée.' : 'Paiement enregistré.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final quote = invoice.quote;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => Navigator.of(context).pop(_changed),
        ),
        title: Text('Facture', style: AppFonts.display(size: 20, weight: FontWeight.w600, color: AppColors.ink)),
      ),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(invoice.number, style: AppFonts.mono(size: 11))),
                    StatusBadge.invoice(invoice.status),
                  ],
                ),
                const SizedBox(height: 4),
                Text(invoice.clientName,
                    style: AppFonts.display(size: 19, weight: FontWeight.w600, color: AppColors.navy)),
                const SizedBox(height: 6),
                Text('Émise le ${_fmtDate(invoice.issuedAt)} · Devis ${quote.number}',
                    style: AppFonts.body(size: 11.5, color: AppColors.inkSoft)),
              ],
            ),
          ),
          const SectionLabel('Articles'),
          ...quote.items.map((line) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  children: [
                    Expanded(child: Text(line.description, style: AppFonts.body(size: 13))),
                    Text(
                      '${line.quantity == line.quantity.roundToDouble() ? line.quantity.toStringAsFixed(0) : line.quantity} × ${formatGnf(line.unitPrice)}',
                      style: AppFonts.mono(size: 12, color: AppColors.inkSoft),
                    ),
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
                _kv('Total', formatGnf(invoice.total), bold: true),
                _kv('Payé', formatGnf(invoice.amountPaid)),
                _kv('Reste à payer', formatGnf(invoice.balanceDue < 0 ? 0 : invoice.balanceDue),
                    color: invoice.isPaid ? AppColors.green : AppColors.terracotta),
              ],
            ),
          ),
          if (invoice.payments.isNotEmpty) ...[
            const SectionLabel('Paiements'),
            ...invoice.payments.map((p) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${_fmtDate(p.date)}${p.method.isEmpty ? '' : ' · ${p.method}'}',
                          style: AppFonts.body(size: 13),
                        ),
                      ),
                      Text(formatGnf(p.amount), style: AppFonts.mono(size: 12, weight: FontWeight.w600)),
                    ],
                  ),
                )),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PdfPreviewScreen(
                          quote: quote,
                          isInvoice: true,
                          invoiceNumber: invoice.number,
                          paid: invoice.isPaid,
                        ),
                      ),
                    ),
                    child: const Text('Aperçu'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: invoice.isPaid ? AppColors.green : AppColors.gold,
                      foregroundColor: invoice.isPaid ? AppColors.paper : AppColors.navy,
                    ),
                    onPressed: invoice.isPaid || _busy ? null : _pay,
                    child: Text(invoice.isPaid ? 'Réglée' : 'Régler'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kv(String label, String value, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: bold
                  ? AppFonts.body(size: 14, weight: FontWeight.w700)
                  : AppFonts.mono(size: 12, color: AppColors.inkSoft)),
          Text(
            value,
            style: bold
                ? AppFonts.body(size: 14, weight: FontWeight.w700, color: AppColors.navy)
                : AppFonts.mono(size: 12, color: color ?? AppColors.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _PaymentSheet extends StatefulWidget {
  final InvoiceDoc invoice;
  const _PaymentSheet({required this.invoice});

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  static const _methods = ['Espèces', 'Orange Money', 'Mobile Money', 'Virement', 'Chèque'];
  late final TextEditingController _amountCtrl;
  String _method = _methods.first;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final due = widget.invoice.balanceDue < 0 ? 0 : widget.invoice.balanceDue;
    _amountCtrl = TextEditingController(text: due.round().toString());
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amountCtrl.text.replaceAll(' ', '').replaceAll(',', '.'));
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Montant invalide.')));
      return;
    }
    setState(() => _saving = true);
    try {
      await ApiService.instance.createPayment({
        'invoice': widget.invoice.id,
        'amount': amount.toStringAsFixed(2),
        'method': _method,
      });
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final bottom = mq.viewInsets.bottom + mq.padding.bottom + 28;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: AppColors.line,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Text('Enregistrer un paiement', style: AppFonts.display(size: 18, weight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text('Reste : ${formatGnf(widget.invoice.balanceDue)}', style: AppFonts.mono(size: 12)),
          const SizedBox(height: 16),
          TextField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'MONTANT'),
          ),
          const SizedBox(height: 14),
          Text('MODE', style: AppFonts.mono(size: 10.5, weight: FontWeight.w600).copyWith(letterSpacing: 1)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _methods
                .map((m) => ChoiceChip(
                      label: Text(m),
                      selected: _method == m,
                      onSelected: (_) => setState(() => _method = m),
                      selectedColor: AppColors.goldLight,
                    ))
                .toList(),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Valider le paiement'),
            ),
          ),
        ],
      ),
    );
  }
}
