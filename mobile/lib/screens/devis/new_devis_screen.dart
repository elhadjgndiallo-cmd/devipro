import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'pdf_preview_screen.dart';

class NewDevisScreen extends StatefulWidget {
  const NewDevisScreen({super.key});

  @override
  State<NewDevisScreen> createState() => _NewDevisScreenState();
}

class _NewDevisScreenState extends State<NewDevisScreen> {
  Client? _client;
  DateTime _date = DateTime.now();
  DateTime? _expiration;
  final List<QuoteLine> _lines = [];
  final _discountCtrl = TextEditingController(text: '0');

  double get _subtotal => _lines.fold(0, (s, l) => s + l.amount);
  double get _tax => _subtotal * 0.18;
  double get _discount => double.tryParse(_discountCtrl.text) ?? 0;
  double get _total => _subtotal + _tax - _discount;

  Future<void> _pickClient() async {
    final chosen = await showModalBottomSheet<Client>(
      context: context,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _PickerSheet(
        title: 'Choisir un client',
        items: MockData.clients.map((c) => c.name).toList(),
        onPick: (i) => MockData.clients[i],
      ),
    );
    if (chosen != null) setState(() => _client = chosen);
  }

  Future<void> _addLine() async {
    final service = await showModalBottomSheet<ServiceItem>(
      context: context,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _PickerSheet(
        title: 'Choisir un article du catalogue',
        items: MockData.services.map((s) => '${s.name} · ${formatGnf(s.unitPrice)}').toList(),
        onPick: (i) => MockData.services[i],
      ),
    );
    if (service != null) {
      setState(() => _lines.add(QuoteLine(description: service.name, quantity: 1, unitPrice: service.unitPrice)));
    }
  }

  void _submit() {
    if (_client == null) {
      _snack('Veuillez sélectionner un client.');
      return;
    }
    if (_lines.isEmpty) {
      _snack('Ajoutez au moins un article.');
      return;
    }
    final quote = Quote(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      number: 'DV-2026-NEW',
      client: _client!,
      date: _date,
      items: _lines,
      discount: _discount,
    );
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => PdfPreviewScreen(quote: quote)));
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    _discountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: const DpTopBar(title: 'Nouveau devis'),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CLIENT', style: AppFonts.mono(size: 10.5, weight: FontWeight.w600).copyWith(letterSpacing: 1)),
                const SizedBox(height: 6),
                InkWell(
                  onTap: _pickClient,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.paper,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(color: AppColors.line, width: 1.5),
                    ),
                    child: Text(
                      _client?.name ?? 'Sélectionner un client...',
                      style: AppFonts.body(size: 14.5, color: _client == null ? AppColors.inkSoft : AppColors.ink),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          const SectionLabel('Articles'),
          ..._lines.asMap().entries.map((e) => _LineCard(
                line: e.value,
                onRemove: () => setState(() => _lines.removeAt(e.key)),
                onQuantityChanged: (q) => setState(() {
                  _lines[e.key] = QuoteLine(description: e.value.description, quantity: q, unitPrice: e.value.unitPrice);
                }),
              )),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            child: InkWell(
              onTap: _addLine,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.gold, width: 1.5, style: BorderStyle.solid),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Text('+ Ajouter un article',
                    style: AppFonts.body(size: 13, weight: FontWeight.w600, color: AppColors.gold)),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(20, 6, 20, 20),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(AppRadius.lg)),
            child: Column(
              children: [
                _totalRow('Sous-total', formatGnf(_subtotal)),
                _totalRow('TVA (18%)', formatGnf(_tax)),
                _totalRow('Remise', '− ${formatGnf(_discount)}'),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(color: Color(0x33FDFBF6), height: 1),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total', style: AppFonts.display(size: 16, weight: FontWeight.w700, color: AppColors.paper)),
                    Text(formatGnf(_total),
                        style: AppFonts.display(size: 16, weight: FontWeight.w700, color: AppColors.paper)),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ElevatedButton(onPressed: _submit, child: const Text('Aperçu du devis')),
          ),
        ],
      ),
    );
  }

  Widget _totalRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppFonts.mono(size: 12.5, color: const Color(0xBFFDFBF6))),
          Text(value, style: AppFonts.mono(size: 12.5, color: const Color(0xBFFDFBF6))),
        ],
      ),
    );
  }
}

class _LineCard extends StatelessWidget {
  final QuoteLine line;
  final VoidCallback onRemove;
  final ValueChanged<double> onQuantityChanged;

  const _LineCard({required this.line, required this.onRemove, required this.onQuantityChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.bg,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(line.description, style: AppFonts.body(size: 13.5, weight: FontWeight.w600))),
              InkWell(onTap: onRemove, child: const Icon(Icons.close, size: 16, color: AppColors.inkSoft)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${line.quantity.toStringAsFixed(0)} × ${formatGnf(line.unitPrice)}', style: AppFonts.mono(size: 11)),
              Text(formatGnf(line.amount), style: AppFonts.mono(size: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

class _PickerSheet<T> extends StatelessWidget {
  final String title;
  final List<String> items;
  final T Function(int) onPick;

  const _PickerSheet({required this.title, required this.items, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text(title, style: AppFonts.display(size: 16, weight: FontWeight.w600)),
            ),
            const Divider(height: 1),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.5),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: items.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) => ListTile(
                  title: Text(items[i], style: AppFonts.body(size: 14)),
                  onTap: () => Navigator.pop(context, onPick(i)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
