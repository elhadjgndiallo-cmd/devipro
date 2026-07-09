import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'admin_user_detail_screen.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final companies = MockData.companies
        .where((c) => _query.isEmpty || c.companyName.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Entreprises', style: AppFonts.display(size: 20, weight: FontWeight.w600, color: AppColors.terracotta)),
      ),
      body: ListView(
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
          SectionLabel('${companies.length} entreprises'),
          ...companies.map((c) => InkWell(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AdminUserDetailScreen(company: c))),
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
                            Text('${c.ownerName} · ${c.quotesCount} devis', style: AppFonts.mono(size: 10)),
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
    );
  }
}
