import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  bool _loading = true;
  String? _error;
  String _acceptance = '—';
  String _unpaid = '—';
  List<String> _labels = const [];
  List<double> _values = const [];
  List<(String, String)> _statusRows = const [];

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
      final stats = await ApiService.instance.myStats();
      if (!mounted) return;
      if (stats is! Map) {
        setState(() {
          _loading = false;
          _error = 'Impossible de charger les statistiques.';
        });
        return;
      }
      final months = (stats['months'] is List) ? stats['months'] as List : const [];
      final labels = <String>[];
      final values = <double>[];
      for (final raw in months) {
        if (raw is! Map) continue;
        labels.add(raw['label']?.toString() ?? '');
        values.add((num.tryParse('${raw['revenue'] ?? 0}') ?? 0).toDouble());
      }
      final byStatus = stats['by_status'] is Map
          ? Map<String, dynamic>.from(stats['by_status'] as Map)
          : <String, dynamic>{};
      final total = byStatus.values.fold<num>(0, (sum, v) => sum + (num.tryParse('$v') ?? 0));
      String pct(String key) {
        if (total <= 0) return '0%';
        final n = num.tryParse('${byStatus[key] ?? 0}') ?? 0;
        return '${((n / total) * 100).round()}%';
      }

      setState(() {
        _acceptance = '${stats['acceptance_rate'] ?? 0}%';
        _unpaid = _money(stats['unpaid_total']);
        _labels = labels;
        _values = values;
        _statusRows = [
          ('Payés', pct('paye')),
          ('Envoyés', pct('envoye')),
          ('Acceptés', pct('accepte')),
          ('Brouillons', pct('brouillon')),
          ('Refusés', pct('refuse')),
        ];
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  String _money(dynamic raw) {
    final n = num.tryParse('$raw');
    if (n == null) return '—';
    return formatGnf(n).replaceAll(' GNF', '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: const DpTopBar(title: 'Statistiques'),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (_error != null && !_loading)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(_error!, style: AppFonts.body(size: 13, color: AppColors.terracotta)),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
              child: Row(
                children: [
                  Expanded(child: _kpiCard("Taux d'acceptation", _acceptance)),
                  const SizedBox(width: 10),
                  Expanded(child: _kpiCard('Impayés', _unpaid)),
                ],
              ),
            ),
            const SectionLabel('Revenus mensuels (GNF)'),
            if (!_loading && _values.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text('Aucune donnée pour le moment.', style: AppFonts.body(size: 13, color: AppColors.inkSoft)),
              )
            else if (_values.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                child: SizedBox(
                  height: 120,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(_values.length, (i) {
                      final isLast = i == _values.length - 1;
                      final max = _values.reduce((a, b) => a > b ? a : b);
                      final factor = max <= 0 ? 0.06 : (_values[i] / max).clamp(0.06, 1.0);
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3.5),
                          child: FractionallySizedBox(
                            heightFactor: factor,
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              decoration: BoxDecoration(
                                color: isLast ? AppColors.gold : AppColors.line,
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            if (_labels.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: _labels
                      .map((m) => Expanded(child: Center(child: Text(m, style: AppFonts.mono(size: 8.5)))))
                      .toList(),
                ),
              ),
            const SectionLabel('Répartition des statuts'),
            ...List.generate(_statusRows.length, (i) {
              final row = _statusRows[i];
              return _statusRow(row.$1, row.$2, last: i == _statusRows.length - 1);
            }),
          ],
        ),
      ),
    );
  }

  Widget _kpiCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bg,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: AppFonts.mono(size: 9)),
          const SizedBox(height: 5),
          Text(value, style: AppFonts.display(size: 17, weight: FontWeight.w600, color: AppColors.navy)),
        ],
      ),
    );
  }

  Widget _statusRow(String label, String value, {bool last = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppFonts.body(size: 13)),
          Text(value, style: AppFonts.mono(size: 12, color: AppColors.inkSoft)),
        ],
      ),
    );
  }
}
