import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'devis_detail_screen.dart';

class DevisListScreen extends StatefulWidget {
  const DevisListScreen({super.key});

  @override
  State<DevisListScreen> createState() => _DevisListScreenState();
}

class _DevisListScreenState extends State<DevisListScreen> {
  String _query = '';
  String _filter = 'all';
  List<Quote> _quotes = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final raw = await ApiService.instance.quotes();
      final list = raw
          .whereType<Map>()
          .map((e) => Quote.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (!mounted) return;
      setState(() {
        _quotes = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final quotes = _quotes.where((q) {
      if (_filter == 'devis' && q.isOffer) return false;
      if (_filter == 'offre' && !q.isOffer) return false;
      if (_query.isEmpty) return true;
      final q1 = _query.toLowerCase();
      return q.client.name.toLowerCase().contains(q1) ||
          q.number.toLowerCase().contains(q1) ||
          q.kind.label.toLowerCase().contains(q1);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(S.t('quotes'), style: AppFonts.display(size: 20, weight: FontWeight.w600)),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 88),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: S.t('searchQuote'),
                  prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.inkSoft),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Wrap(
                spacing: 8,
                children: [
                  _chip('all', S.t('filterAll')),
                  _chip('devis', S.t('filterQuotes')),
                  _chip('offre', S.t('filterOffers')),
                ],
              ),
            ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(_error!, style: AppFonts.body(size: 13, color: AppColors.terracotta)),
              )
            else ...[
              SectionLabel('Tous (${quotes.length})'),
              if (quotes.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(S.t('noQuotes'),
                      style: AppFonts.body(size: 13, color: AppColors.inkSoft)),
                ),
              ...quotes.map((q) => InkWell(
                    onTap: () async {
                      final changed = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(builder: (_) => DevisDetailScreen(quote: q)),
                      );
                      if (changed == true) _load();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
                      child: Row(
                        children: [
                          InitialsAvatar(initials: q.client.initials),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(q.client.name, style: AppFonts.body(size: 14, weight: FontWeight.w600)),
                                const SizedBox(height: 2),
                                Text('${q.kind.label} · ${q.number}', style: AppFonts.mono(size: 10.5)),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(formatMoney(q.total, withCode: false),
                                  style: AppFonts.mono(size: 13, weight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              StatusBadge.quote(q.status),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _chip(String value, String label) {
    final selected = _filter == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _filter = value),
      selectedColor: AppColors.gold,
      labelStyle: AppFonts.mono(
        size: 11,
        weight: FontWeight.w600,
        color: selected ? AppColors.navy : AppColors.inkSoft,
      ),
      side: BorderSide(color: selected ? AppColors.gold : AppColors.line),
      backgroundColor: AppColors.paper,
    );
  }
}
