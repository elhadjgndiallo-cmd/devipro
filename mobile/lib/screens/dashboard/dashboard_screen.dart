import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../devis/devis_detail_screen.dart';
import '../stats/stats_screen.dart';
import '../support/user_support_screen.dart';

class DashboardScreen extends StatefulWidget {
  final ValueChanged<int> onNavigateToTab;
  const DashboardScreen({super.key, required this.onNavigateToTab});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Quote> _quotes = [];
  String _companyName = '';
  String _ownerName = '';
  Map<String, dynamic>? _stats;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        ApiService.instance.quotes(),
        ApiService.instance.myCompany(),
        ApiService.instance.myStats(),
      ]);
      final rawQuotes = results[0] as List<dynamic>;
      final company = results[1];
      final stats = results[2];
      if (!mounted) return;
      setState(() {
        _quotes = rawQuotes
            .whereType<Map>()
            .map((e) => Quote.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (company is Map) {
          _companyName = company['company_name']?.toString() ?? '';
          _ownerName = company['owner_name']?.toString() ?? '';
        }
        if (stats is Map) {
          _stats = Map<String, dynamic>.from(stats);
        }
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final quotes = _quotes.take(4).toList();
    final monthCount = _loading ? '…' : '${_stats?['quotes_this_month'] ?? quotes.length}';
    final revenue = _loading ? '…' : _kpiMoney(_stats?['revenue_paid'] ?? _stats?['total_revenue']);
    final unpaid = _loading ? '…' : _kpiMoney(_stats?['unpaid_total']);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 88),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _ownerName.isEmpty ? 'Bonjour 👋' : 'Bonjour, $_ownerName 👋',
                    style: AppFonts.body(size: 12.5, color: AppColors.inkSoft),
                  ),
                  Text(
                    _companyName.isEmpty ? 'DEVI PRO' : _companyName,
                    style: AppFonts.display(size: 22, weight: FontWeight.w600, color: AppColors.navy),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: IntrinsicHeight(
                child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: StatCard.dark(label: 'Devis ce mois', value: monthCount)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StatCard.gold(
                      label: 'Revenus',
                      value: revenue,
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StatsScreen())),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: StatCard.outline(label: 'Impayés', value: unpaid)),
                ],
                ),
              ),
            ),
            const SectionLabel('Devis récents'),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (quotes.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text('Aucun devis. Créez-en un avec le bouton +.',
                    style: AppFonts.body(size: 13, color: AppColors.inkSoft)),
              )
            else
              ...quotes.map((q) => _QuoteRow(quote: q, onChanged: _load)),
            const SectionLabel('Aide'),
            InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const UserSupportScreen()),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('Déclarer un signalement', style: AppFonts.body(size: 13.5, weight: FontWeight.w600)),
                    ),
                    Text('→', style: AppFonts.mono(size: 12, color: AppColors.inkSoft)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _kpiMoney(dynamic raw) {
    if (raw == null) return '—';
    final n = num.tryParse('$raw');
    if (n == null) return '—';
    return formatGnf(n).replaceAll(' GNF', '');
  }
}

class _QuoteRow extends StatelessWidget {
  final Quote quote;
  final VoidCallback onChanged;
  const _QuoteRow({required this.quote, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final changed = await Navigator.of(context).push<bool>(
          MaterialPageRoute(builder: (_) => DevisDetailScreen(quote: quote)),
        );
        if (changed == true) onChanged();
      },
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
