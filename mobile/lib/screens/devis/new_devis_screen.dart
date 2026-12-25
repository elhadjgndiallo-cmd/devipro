import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../clients/clients_screen.dart';
import '../invoices/invoice_detail_screen.dart';
import 'pdf_preview_screen.dart';

class NewDevisScreen extends StatefulWidget {
  final Quote? existing;
  final DocKind kind;
  const NewDevisScreen({super.key, this.existing, this.kind = DocKind.devis});

  @override
  State<NewDevisScreen> createState() => _NewDevisScreenState();
}

class _NewDevisScreenState extends State<NewDevisScreen> {
  Client? _client;
  final List<QuoteLine> _lines = [];
  final _discountCtrl = TextEditingController(text: '0');
  final _taxRateCtrl = TextEditingController(text: '18');
  bool _applyVat = false;
  bool _saving = false;
  List<Client> _clients = [];

  bool get _isEdit => widget.existing != null;
  DocKind get _kind => widget.existing?.kind ?? widget.kind;
  bool get _isOffer => _kind == DocKind.offre;

  double get _subtotal => _lines.fold(0, (s, l) => s + l.amount);
  double get _taxRate {
    if (!_applyVat) return 0;
    return double.tryParse(_taxRateCtrl.text.replaceAll(',', '.')) ?? 0;
  }

  double get _tax => _subtotal * _taxRate / 100;
  double get _discount => double.tryParse(_discountCtrl.text.replaceAll(',', '.')) ?? 0;
  double get _total => _subtotal + _tax - _discount;

  @override
  void initState() {
    super.initState();
    final q = widget.existing;
    if (q != null) {
      _client = q.client;
      _lines.addAll(q.items);
      _discountCtrl.text = q.discount == 0 ? '0' : q.discount.toString();
      _applyVat = q.taxRate > 0;
      _taxRateCtrl.text = q.taxRate > 0 ? q.taxRate.toString() : '18';
    }
    _loadClients();
  }

  Future<void> _loadClients() async {
    try {
      final raw = await ApiService.instance.clients();
      if (!mounted) return;
      setState(() {
        _clients = raw
            .whereType<Map>()
            .map((e) => Client.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (_client != null) {
          final match = _clients.where((c) => c.id == _client!.id);
          if (match.isNotEmpty) _client = match.first;
        }
      });
    } catch (_) {}
  }

  Future<void> _pickClient() async {
    if (_clients.isEmpty) await _loadClients();
    if (!mounted) return;
    final chosen = await showModalBottomSheet<Client>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _ClientPickerSheet(clients: _clients),
    );
    if (chosen != null) {
      setState(() {
        if (_clients.every((c) => c.id != chosen.id)) {
          _clients = [..._clients, chosen];
        }
        _client = chosen;
      });
    }
  }

  Future<void> _addLine([QuoteLine? initial, int? index]) async {
    final line = await showModalBottomSheet<QuoteLine>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _AddArticleSheet(initial: initial),
    );
    if (line == null) return;
    setState(() {
      if (index != null) {
        _lines[index] = line;
      } else {
        _lines.add(line);
      }
    });
  }

  Quote _localQuote() {
    return Quote(
      id: widget.existing?.id ?? '',
      number: widget.existing?.number ?? 'Aperçu',
      kind: _kind,
      client: _client!,
      date: widget.existing?.date ?? DateTime.now(),
      items: List.of(_lines),
      taxRate: _taxRate,
      discount: _discount,
      status: widget.existing?.status ?? QuoteStatus.brouillon,
    );
  }

  bool _validate() {
    if (_client == null) {
      _snack('Veuillez sélectionner un client.');
      return false;
    }
    if (_lines.isEmpty) {
      _snack('Ajoutez au moins un article.');
      return false;
    }
    if (_applyVat && _taxRate < 0) {
      _snack('Le pourcentage de TVA est invalide.');
      return false;
    }
    return true;
  }

  Map<String, dynamic> _payload() {
    return {
      'client': _client!.id,
      'kind': _kind.apiValue,
      'tax_rate': _taxRate.toStringAsFixed(2),
      'discount': _discount.toStringAsFixed(2),
      'items': _lines
          .map((l) => {
                'description': l.description,
                'quantity': l.quantity.toString(),
                'unit_price': l.unitPrice.toString(),
              })
          .toList(),
    };
  }

  Future<void> _save() async {
    if (!_validate()) return;
    setState(() => _saving = true);
    try {
      if (_isEdit) {
        await ApiService.instance.updateQuote(widget.existing!.id, _payload());
      } else {
        final created = await ApiService.instance.createQuote(_payload());
        if (!mounted) return;
        if (created is Map && created['id'] != null) {
          final convert = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(_isOffer ? 'Offre enregistrée' : 'Devis enregistré'),
              content: Text(_isOffer
                  ? 'Voulez-vous transformer cette offre en facture maintenant ?'
                  : 'Voulez-vous le transformer en facture maintenant ?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Plus tard')),
                ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Facturer')),
              ],
            ),
          );
          if (convert == true) {
            try {
              final raw = await ApiService.instance.convertToInvoice(created['id'].toString());
              if (!mounted) return;
              if (raw is Map) {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => InvoiceDetailScreen(
                      invoice: InvoiceDoc.fromJson(Map<String, dynamic>.from(raw)),
                    ),
                  ),
                );
              }
            } catch (e) {
              if (mounted) _snack(e.toString());
            }
          }
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEdit
              ? (_isOffer ? 'Offre modifiée.' : 'Devis modifié.')
              : (_isOffer ? 'Offre enregistrée.' : 'Devis enregistré.')),
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _snack(e.toString());
    }
  }

  void _preview() {
    if (!_validate()) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PdfPreviewScreen(quote: _localQuote())),
    );
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    _discountCtrl.dispose();
    _taxRateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: DpTopBar(
        title: _isEdit
            ? (_isOffer ? 'Modifier l’offre' : 'Modifier le devis')
            : (_isOffer ? 'Nouvelle offre' : 'Nouveau devis'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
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
                      _client?.name ?? 'Choisir ou créer un client…',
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
                onEdit: () => _addLine(e.value, e.key),
                onRemove: () => setState(() => _lines.removeAt(e.key)),
              )),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            child: InkWell(
              onTap: () => _addLine(),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.gold, width: 1.5),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Text('+ Ajouter un article',
                    style: AppFonts.body(size: 13, weight: FontWeight.w600, color: AppColors.gold)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Appliquer la TVA', style: AppFonts.body(size: 14, weight: FontWeight.w600)),
                  subtitle: Text('Optionnel — vous choisissez le pourcentage',
                      style: AppFonts.body(size: 11.5, color: AppColors.inkSoft)),
                  activeColor: AppColors.gold,
                  value: _applyVat,
                  onChanged: (v) => setState(() => _applyVat = v),
                ),
                if (_applyVat) ...[
                  Text('TAUX DE TVA (%)',
                      style: AppFonts.mono(size: 10.5, weight: FontWeight.w600).copyWith(letterSpacing: 1)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _taxRateCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(hintText: '18'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                ],
                Text('REMISE', style: AppFonts.mono(size: 10.5, weight: FontWeight.w600).copyWith(letterSpacing: 1)),
                const SizedBox(height: 6),
                TextField(
                  controller: _discountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(hintText: '0'),
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(20, 6, 20, 8),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(AppRadius.lg)),
            child: Column(
              children: [
                _totalRow('Sous-total', formatGnf(_subtotal)),
                if (_applyVat) _totalRow('TVA (${_taxRate.toStringAsFixed(0)}%)', formatGnf(_tax)),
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
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isEdit ? 'Enregistrer' : 'Enregistrer le devis'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: _saving ? null : _preview,
                child: const Text('Aperçu'),
              ),
            ),
          ],
        ),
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
  final VoidCallback onEdit;

  const _LineCard({required this.line, required this.onRemove, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onEdit,
      child: Container(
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
      ),
    );
  }
}

class _AddArticleSheet extends StatefulWidget {
  final QuoteLine? initial;
  const _AddArticleSheet({this.initial});

  @override
  State<_AddArticleSheet> createState() => _AddArticleSheetState();
}

class _AddArticleSheetState extends State<_AddArticleSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _descCtrl;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _priceCtrl;

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _descCtrl = TextEditingController(text: i?.description ?? '');
    _qtyCtrl = TextEditingController(text: i == null ? '1' : i.quantity.toString());
    _priceCtrl = TextEditingController(text: i == null ? '' : i.unitPrice.toString());
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      QuoteLine(
        description: _descCtrl.text.trim(),
        quantity: double.parse(_qtyCtrl.text.replaceAll(',', '.')),
        unitPrice: double.parse(_priceCtrl.text.replaceAll(' ', '').replaceAll(',', '.')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + bottom),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.initial == null ? 'Nouvel article' : 'Modifier l’article',
                style: AppFonts.display(size: 16, weight: FontWeight.w600)),
            const SizedBox(height: 16),
            Text('DESCRIPTION', style: AppFonts.mono(size: 10.5, weight: FontWeight.w600).copyWith(letterSpacing: 1)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _descCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Ex. Installation électrique'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('QUANTITÉ', style: AppFonts.mono(size: 10.5, weight: FontWeight.w600).copyWith(letterSpacing: 1)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _qtyCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(hintText: '1'),
                        validator: (v) {
                          final n = double.tryParse((v ?? '').replaceAll(',', '.'));
                          if (n == null || n <= 0) return 'Quantité invalide';
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('PRIX UNITAIRE', style: AppFonts.mono(size: 10.5, weight: FontWeight.w600).copyWith(letterSpacing: 1)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _priceCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(hintText: '150000'),
                        validator: (v) {
                          final n = double.tryParse((v ?? '').replaceAll(' ', '').replaceAll(',', '.'));
                          if (n == null || n < 0) return 'Prix invalide';
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ElevatedButton(onPressed: _save, child: Text(widget.initial == null ? 'Ajouter' : 'Mettre à jour')),
          ],
        ),
      ),
    );
  }
}

class _ClientPickerSheet extends StatelessWidget {
  final List<Client> clients;
  const _ClientPickerSheet({required this.clients});

  Future<void> _create(BuildContext context) async {
    final created = await Navigator.of(context).push<Client>(
      MaterialPageRoute(builder: (_) => const NewClientScreen()),
    );
    if (created != null && context.mounted) {
      Navigator.pop(context, created);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 12, 0, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text('Choisir un client', style: AppFonts.display(size: 16, weight: FontWeight.w600)),
            ),
            const Divider(height: 1),
            if (clients.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Text(
                  'Aucun client pour le moment. Créez-en un pour continuer.',
                  textAlign: TextAlign.center,
                  style: AppFonts.body(size: 13.5, color: AppColors.inkSoft),
                ),
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.45),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: clients.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) => ListTile(
                    title: Text(clients[i].name, style: AppFonts.body(size: 14)),
                    subtitle: clients[i].phone.isEmpty && clients[i].email.isEmpty
                        ? null
                        : Text(
                            clients[i].phone.isNotEmpty ? clients[i].phone : clients[i].email,
                            style: AppFonts.mono(size: 11),
                          ),
                    onTap: () => Navigator.pop(context, clients[i]),
                  ),
                ),
              ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _create(context),
                  icon: const Icon(Icons.person_add_alt_1, size: 18),
                  label: const Text('Créer un nouveau client'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
