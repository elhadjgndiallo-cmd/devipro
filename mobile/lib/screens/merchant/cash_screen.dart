import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../models/shop_models.dart';
import '../../services/api_service.dart';
import '../../services/shop_session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'shop_dialogs.dart';

class CashScreen extends StatefulWidget {
  const CashScreen({super.key});

  @override
  State<CashScreen> createState() => _CashScreenState();
}

class _CashScreenState extends State<CashScreen> {
  List<ShopSale> _sales = [];
  List<ShopCashEntry> _entries = [];
  bool _loading = true;
  String? _error;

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
    final shop = ShopSession.instance.selectedId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        ApiService.instance.shopSales(shop: shop),
        ApiService.instance.cashEntries(shop: shop),
      ]);
      if (!mounted) return;
      setState(() {
        _sales = results[0]
            .whereType<Map>()
            .map((e) => ShopSale.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        _entries = results[1]
            .whereType<Map>()
            .map((e) => ShopCashEntry.fromJson(Map<String, dynamic>.from(e)))
            .toList();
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

  String _date(DateTime d) {
    final local = d.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  String _categoryLabel(String cat) {
    switch (cat) {
      case 'vente':
        return S.t('catSale');
      case 'achat':
        return S.t('catPurchase');
      case 'depense':
        return S.t('catExpense');
      default:
        return S.t('catOther');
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
        title: Text(S.t('cash'), style: AppFonts.display(size: 20, weight: FontWeight.w600)),
        actions: [
          TextButton(
            onPressed: () async {
              final shopId = ShopSession.instance.selectedId;
              if (shopId == null) return;
              final ok = await showCashExpenseSheet(context, shopId: shopId);
              if (ok) _load();
            },
            child: Text(S.t('expense'), style: AppFonts.body(size: 13, weight: FontWeight.w600, color: AppColors.terracotta)),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 88),
          children: [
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
              SectionLabel(S.t('recentSales')),
              if (_sales.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(S.t('noSales'), style: AppFonts.body(size: 13, color: AppColors.inkSoft)),
                )
              else
                ..._sales.take(20).map(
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
                                  Text(_date(s.createdAt), style: AppFonts.mono(size: 10.5)),
                                ],
                              ),
                            ),
                            Text(formatMoney(s.total, withCode: false),
                                style: AppFonts.mono(size: 13, weight: FontWeight.w600, color: AppColors.green)),
                          ],
                        ),
                      ),
                    ),
              SectionLabel(S.t('cashMovements')),
              if (_entries.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(S.t('noCash'), style: AppFonts.body(size: 13, color: AppColors.inkSoft)),
                )
              else
                ..._entries.take(30).map(
                      (e) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    e.note.isEmpty ? _categoryLabel(e.category) : e.note,
                                    style: AppFonts.body(size: 13.5, weight: FontWeight.w600),
                                  ),
                                  Text('${_categoryLabel(e.category)} · ${_date(e.happenedAt)}',
                                      style: AppFonts.mono(size: 10.5)),
                                ],
                              ),
                            ),
                            Text(
                              '${e.isIn ? '+' : '−'} ${formatMoney(e.amount, withCode: false)}',
                              style: AppFonts.mono(
                                size: 13,
                                weight: FontWeight.w600,
                                color: e.isIn ? AppColors.green : AppColors.terracotta,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ],
          ],
        ),
      ),
    );
  }
}
