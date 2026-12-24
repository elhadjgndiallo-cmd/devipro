import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class AdminStatsScreen extends StatefulWidget {
  const AdminStatsScreen({super.key});

  @override
  State<AdminStatsScreen> createState() => _AdminStatsScreenState();
}

class _AdminStatsScreenState extends State<AdminStatsScreen> {
  bool _loading = true;
  String? _error;
  String _quotesMonth = '—';
  String _growth = '—';
  String _active = '—';
  String _pending = '—';
  List<String> _labels = const [];
  List<double> _values = const [];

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
      final stats = await ApiService.instance.adminStats();
      if (!mounted) return;
      if (stats is! Map) {
        setState(() {
          _loading = false;
          _error = 'Impossible de charger les statistiques.';
        });
        return;
      }
      final months = (stats['months'] is List) ? stats['months'] as List : const [];
      final counts = <double>[];
      final labels = <String>[];
      for (final raw in months) {
        if (raw is! Map) continue;
        labels.add(raw['label']?.toString() ?? '');
        counts.add((num.tryParse('${raw['new_companies'] ?? 0}') ?? 0).toDouble());
      }
      final growth = num.tryParse('${stats['growth_percent'] ?? 0}') ?? 0;
      final growthLabel = growth > 0 ? '+$growth%' : '$growth%';
      setState(() {
        _quotesMonth = '${stats['quotes_this_month'] ?? '—'}';
        _growth = growthLabel;
        _active = '${stats['active_companies'] ?? '—'}';
        _pending = '${stats['pending_companies'] ?? '—'}';
        _labels = labels;
        _values = counts;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Statistiques', style: AppFonts.display(size: 20, weight: FontWeight.w600, color: AppColors.terracotta)),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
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
                  Expanded(child: _kpi('Devis ce mois', _quotesMonth)),
                  const SizedBox(width: 10),
                  Expanded(child: _kpi('Croissance', _growth)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
              child: Row(
                children: [
                  Expanded(child: _kpi('Entreprises actives', _active)),
                  const SizedBox(width: 10),
                  Expanded(child: _kpi('En attente', _pending)),
                ],
              ),
            ),
            const SectionLabel('Nouvelles entreprises'),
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
                          child: Tooltip(
                            message: '${_labels[i]} : ${_values[i].toInt()}',
                            child: FractionallySizedBox(
                              heightFactor: factor,
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isLast ? AppColors.terracotta : AppColors.line,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
                                ),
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
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _kpi(String label, String value) {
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
}
