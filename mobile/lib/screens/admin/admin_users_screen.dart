import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'admin_account_actions.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  String _query = '';
  bool _loading = true;
  String? _error;
  List<CompanyAccount> _companies = [];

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
      final raw = await ApiService.instance.companies();
      final list = raw
          .whereType<Map>()
          .map((e) => CompanyAccount.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (!mounted) return;
      setState(() {
        _companies = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  Future<void> _open(CompanyAccount company) async {
    final changed = await showAdminAccountActions(context, company);
    if (changed) _load();
  }

  @override
  Widget build(BuildContext context) {
    final companies = _companies
        .where((c) =>
            _query.isEmpty ||
            c.companyName.toLowerCase().contains(_query.toLowerCase()) ||
            c.ownerName.toLowerCase().contains(_query.toLowerCase()) ||
            c.email.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Entreprises', style: AppFonts.display(size: 20, weight: FontWeight.w600, color: AppColors.terracotta)),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 100),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Rechercher une entreprise...',
                  prefixIcon: Icon(Icons.search, size: 20, color: AppColors.inkSoft),
                ),
              ),
            ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(_error!, style: AppFonts.body(size: 13, color: AppColors.terracotta)),
              )
            else ...[
              SectionLabel('${companies.length} entreprises'),
              ...companies.map((c) => InkWell(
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
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(c.companyName, style: AppFonts.body(size: 13.5, weight: FontWeight.w600)),
                                    ),
                                    if (c.isStaff) ...[
                                      const SizedBox(width: 6),
                                      Text('ADMIN', style: AppFonts.mono(size: 9, color: AppColors.terracotta)),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  c.isMerchant
                                      ? '${c.ownerName} · ${c.profileKindLabel}'
                                      : '${c.ownerName} · ${c.profileKindLabel} · ${c.quotesCount} devis',
                                  style: AppFonts.mono(size: 10),
                                ),
                              ],
                            ),
                          ),
                          StatusBadge.company(c.status),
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
}
