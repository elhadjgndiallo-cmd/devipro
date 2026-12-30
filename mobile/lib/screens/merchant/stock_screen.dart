import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../models/shop_models.dart';
import '../../services/api_service.dart';
import '../../services/shop_session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'shop_dialogs.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  List<ShopProduct> _products = [];
  bool _loading = true;
  String _query = '';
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
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final raw = await ApiService.instance.shopProducts(shop: ShopSession.instance.selectedId);
      if (!mounted) return;
      setState(() {
        _products = raw
            .whereType<Map>()
            .map((e) => ShopProduct.fromJson(Map<String, dynamic>.from(e)))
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

  Future<void> _openProduct(ShopProduct product) async {
    final shopId = ShopSession.instance.selectedId;
    if (shopId == null) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, style: AppFonts.display(size: 18, weight: FontWeight.w600, color: AppColors.navy)),
                    const SizedBox(height: 4),
                    Text(
                      '${S.t('stock')}: ${product.stock} · ${S.t('sellPrice')}: ${formatMoney(product.sellPrice, withCode: false)}',
                      style: AppFonts.mono(size: 11.5),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.add_box_outlined, color: AppColors.green),
                title: Text(S.t('stockIn')),
                onTap: () async {
                  Navigator.pop(ctx);
                  final ok = await showStockMoveSheet(context, product: product, shopId: shopId, kind: 'entree');
                  if (ok) _load();
                },
              ),
              ListTile(
                leading: const Icon(Icons.outbox_outlined, color: AppColors.terracotta),
                title: Text(S.t('stockOut')),
                onTap: () async {
                  Navigator.pop(ctx);
                  final ok = await showStockMoveSheet(context, product: product, shopId: shopId, kind: 'sortie');
                  if (ok) _load();
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit_outlined, color: AppColors.navy),
                title: Text(S.t('editProduct')),
                onTap: () async {
                  Navigator.pop(ctx);
                  final ok = await showProductEditor(context, product: product);
                  if (ok) _load();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = _products
        .where((p) => _query.isEmpty || p.name.toLowerCase().contains(_query.toLowerCase()) || p.sku.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(S.t('stock'), style: AppFonts.display(size: 20, weight: FontWeight.w600)),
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
                  hintText: S.t('searchProduct'),
                  prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.inkSoft),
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
            else if (products.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(S.t('noProducts'), style: AppFonts.body(size: 13, color: AppColors.inkSoft)),
              )
            else
              ...products.map((p) {
                return InkWell(
                  onTap: () => _openProduct(p),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.name, style: AppFonts.body(size: 14, weight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(
                                [
                                  if (p.sku.isNotEmpty) p.sku,
                                  formatMoney(p.sellPrice, withCode: false),
                                ].join(' · '),
                                style: AppFonts.mono(size: 10.5),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${p.stock}',
                              style: AppFonts.mono(
                                size: 14,
                                weight: FontWeight.w600,
                                color: p.isLow ? AppColors.terracotta : AppColors.ink,
                              ),
                            ),
                            if (p.isLow)
                              Text(S.t('lowStock'), style: AppFonts.mono(size: 9, color: AppColors.terracotta)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
