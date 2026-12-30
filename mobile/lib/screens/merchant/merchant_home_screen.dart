import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../models/shop_models.dart';
import '../../services/api_service.dart';
import '../../services/app_settings.dart';
import '../../services/shop_session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'shop_dialogs.dart';

class MerchantHomeScreen extends StatefulWidget {
  final ValueChanged<int> onNavigateToTab;
  const MerchantHomeScreen({super.key, required this.onNavigateToTab});

  @override
  State<MerchantHomeScreen> createState() => _MerchantHomeScreenState();
}

class _MerchantHomeScreenState extends State<MerchantHomeScreen> {
  ShopReport? _today;
  ShopReport? _month;
  bool _loading = true;
  String _companyName = '';
  String _ownerName = '';

  @override
  void initState() {
    super.initState();
    ShopSession.instance.addListener(_onShopChanged);
    _load();
  }

  @override
  void dispose() {
    ShopSession.instance.removeListener(_onShopChanged);
    super.dispose();
  }

  void _onShopChanged() {
    if (mounted && !ShopSession.instance.loading) _load();
  }

  Future<void> _load() async {
    final shopId = ShopSession.instance.selectedId;
    try {
      final now = DateTime.now();
      final to = _iso(now);
      final results = await Future.wait([
        ApiService.instance.myCompany(),
        if (shopId != null) ...[
          ApiService.instance.shopReport(from: to, to: to, shop: shopId),
          ApiService.instance.shopReport(
            from: _iso(DateTime(now.year, now.month, 1)),
            to: to,
            shop: shopId,
          ),
        ],
      ]);
      if (!mounted) return;
      String companyName = _companyName;
      String ownerName = _ownerName;
      final company = results[0];
      if (company is Map) {
        companyName = company['company_name']?.toString() ?? '';
        ownerName = company['owner_name']?.toString() ?? '';
      }
      ShopReport? today;
      ShopReport? month;
      if (shopId != null && results.length >= 3) {
        if (results[1] is Map) today = ShopReport.fromJson(Map<String, dynamic>.from(results[1] as Map));
        if (results[2] is Map) month = ShopReport.fromJson(Map<String, dynamic>.from(results[2] as Map));
      }
      setState(() {
        _companyName = companyName;
        _ownerName = ownerName;
        _today = today;
        _month = month;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _money(num n) => formatMoney(n, currency: AppSettings.instance.currency, withCode: false);

  Future<void> _addShop() async {
    final created = await showShopEditor(context);
    if (created != null) await ShopSession.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    final session = ShopSession.instance;
    final shops = session.shops;
    final selected = session.selected;
    final today = _today;
    final month = _month;
    final sales = today?.recentSales ?? month?.recentSales ?? const <ShopSale>[];
    final low = month?.lowStock ?? today?.lowStock ?? const <ShopProduct>[];

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: RefreshIndicator(
        onRefresh: () async {
          await ShopSession.instance.load();
          await _load();
        },
        child: ListView(
          padding: const EdgeInsets.only(bottom: 88),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _ownerName.isEmpty ? S.t('hello') : S.t('helloName').replaceAll('{name}', _ownerName),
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
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: shops.isEmpty
                  ? OutlinedButton.icon(
                      onPressed: _addShop,
                      icon: const Icon(Icons.storefront_outlined),
                      label: Text(S.t('addShop')),
                    )
                  : InputDecorator(
                      decoration: InputDecoration(
                        labelText: S.t('shop'),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selected?.id,
                          isExpanded: true,
                          items: shops
                              .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
                              .toList(),
                          onChanged: (id) {
                            if (id != null) ShopSession.instance.select(id);
                          },
                        ),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: StatCard.dark(
                        label: S.t('salesToday'),
                        value: _loading ? '…' : _money(today?.revenue ?? 0),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: StatCard.gold(
                        label: S.t('salesMonth'),
                        value: _loading ? '…' : _money(month?.revenue ?? 0),
                        onTap: () => widget.onNavigateToTab(3),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: StatCard.outline(
                        label: S.t('cashBalance'),
                        value: _loading ? '…' : _money(month?.cashBalance ?? 0),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (low.isNotEmpty) ...[
              SectionLabel(S.t('lowStock')),
              ...low.map(
                (p) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(p.name, style: AppFonts.body(size: 13.5, weight: FontWeight.w600)),
                      ),
                      Text(
                        '${p.stock} / ${p.minStock}',
                        style: AppFonts.mono(size: 12, color: AppColors.terracotta),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            SectionLabel(S.t('recentSales')),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (sales.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(S.t('noSales'), style: AppFonts.body(size: 13, color: AppColors.inkSoft)),
              )
            else
              ...sales.take(6).map(
                    (s) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.number, style: AppFonts.body(size: 14, weight: FontWeight.w600)),
                                const SizedBox(height: 2),
                                Text(_shortDate(s.createdAt), style: AppFonts.mono(size: 10.5)),
                              ],
                            ),
                          ),
                          Text(_money(s.total), style: AppFonts.mono(size: 13, weight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  String _shortDate(DateTime d) {
    final local = d.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
  }
}
