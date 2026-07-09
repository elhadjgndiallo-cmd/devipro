import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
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

  @override
  Widget build(BuildContext context) {
    final quotes = MockData.quotes.where((q) {
      if (_query.isEmpty) return true;
      final q1 = _query.toLowerCase();
      return q.client.name.toLowerCase().contains(q1) || q.number.toLowerCase().contains(q1);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Devis', style: AppFonts.display(size: 20, weight: FontWeight.w600)),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Rechercher un devis...',
                prefixIcon: Icon(Icons.search, size: 20, color: AppColors.inkSoft),
              ),
            ),
          ),
          SectionLabel('Tous (${quotes.length})'),
          ...quotes.map((q) => InkWell(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DevisDetailScreen(quote: q))),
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
                            Text(q.number, style: AppFonts.mono(size: 10.5)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(formatGnf(q.total).replaceAll(' GNF', ''), style: AppFonts.mono(size: 13, weight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          StatusBadge.quote(q.status),
                        ],
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }
}
