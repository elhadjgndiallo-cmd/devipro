import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'admin_account_actions.dart';

class AdminDashboardScreen extends StatefulWidget {
  final VoidCallback onExit;
  const AdminDashboardScreen({super.key, required this.onExit});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _loading = true;
  String _active = '—';
  String _new7d = '—';
  String _quotes30d = '—';
  String _tickets = '—';
  List<CompanyAccount> _recent = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final stats = await ApiService.instance.adminStats();
      final raw = await ApiService.instance.companies();
      final companies = raw
          .whereType<Map>()
          .map((e) => CompanyAccount.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (!mounted) return;
      setState(() {
        if (stats is Map) {
          _active = '${stats['active_companies'] ?? '—'}';
          _new7d = '${stats['new_companies_7d'] ?? '—'}';
          _quotes30d = '${stats['quotes_last_30d'] ?? '—'}';
          _tickets = '${stats['open_tickets'] ?? '—'}';
        }
        _recent = companies.take(5).toList();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _open(CompanyAccount company) async {
    final changed = await showAdminAccountActions(context, company);
    if (changed) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Espace Admin', style: AppFonts.display(size: 20, weight: FontWeight.w600, color: AppColors.terracotta)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: InkWell(
                onTap: widget.onExit,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: AppColors.terracotta, borderRadius: BorderRadius.circular(20)),
                  child: Text('Quitter ←', style: AppFonts.mono(size: 9, color: AppColors.paper).copyWith(letterSpacing: 0.5)),
                ),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 100),
          children: [
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
              child: Row(
                children: [
                  Expanded(child: _kpi('Entreprises actives', _active)),
                  const SizedBox(width: 10),
                  Expanded(child: _kpi('Nouveaux (7j)', _new7d)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
              child: Row(
                children: [
                  Expanded(child: _kpi('Devis générés (30j)', _quotes30d)),
                  const SizedBox(width: 10),
                  Expanded(child: _kpi('Signalements ouverts', _tickets)),
                ],
              ),
            ),
            const SectionLabel('Dernières inscriptions'),
            if (_recent.isEmpty && !_loading)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text('Aucune entreprise', style: AppFonts.body(size: 13, color: AppColors.inkSoft)),
              ),
            ..._recent.map((c) => InkWell(
                  onTap: () => _open(c),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
                    child: Row(
                      children: [
                        InitialsAvatar(initials: c.initials, rounded: false, bg: AppColors.terracotta, fg: AppColors.paper),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.companyName, style: AppFonts.body(size: 13.5, weight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text('Inscrit le ${c.joinedAt.day}/${c.joinedAt.month}', style: AppFonts.mono(size: 10)),
                            ],
                          ),
                        ),
                        StatusBadge.company(c.status),
                      ],
                    ),
                  ),
                )),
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
