import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../models/shop_models.dart';
import '../../services/api_service.dart';
import '../../services/shop_session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class NewSaleScreen extends StatefulWidget {
  const NewSaleScreen({super.key});

  @override
  State<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends State<NewSaleScreen> {
  List<ShopProduct> _products = [];
  final Map<String, double> _qty = {};
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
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

  double _lineQty(ShopProduct p) => _qty[p.id] ?? 0;

  double get _total {
    var t = 0.0;
    for (final p in _products) {
      t += _lineQty(p) * p.sellPrice;
    }
    return t;
  }

  void _setQty(ShopProduct p, double value) {
    setState(() {
      if (value <= 0) {
        _qty.remove(p.id);
      } else {
        _qty[p.id] = value;
      }
    });
  }

  Future<void> _save() async {
    final shopId = ShopSession.instance.selectedId;
    if (shopId == null) {
      setState(() => _error = S.t('needShop'));
      return;
    }
    final lines = <Map<String, dynamic>>[];
    for (final p in _products) {
      final qty = _lineQty(p);
      if (qty <= 0) continue;
      lines.add({
        'product': p.id,
        'quantity': qty,
        'unit_price': p.sellPrice,
      });
    }
    if (lines.isEmpty) {
      setState(() => _error = S.t('needSaleLines'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ApiService.instance.createSale({
        'shop': shopId,
        'lines': lines,
      });
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: DpTopBar(title: S.t('newSale')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: 100),
              children: [
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    child: Text(_error!, style: AppFonts.body(size: 12.5, color: AppColors.terracotta)),
                  ),
                if (_products.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(S.t('noProducts'), style: AppFonts.body(size: 13, color: AppColors.inkSoft)),
                  )
                else
                  ..._products.map((p) {
                    final qty = _lineQty(p);
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name, style: AppFonts.body(size: 14, weight: FontWeight.w600)),
                                Text(
                                  '${formatMoney(p.sellPrice, withCode: false)} · ${S.t('stock')} ${p.stock}',
                                  style: AppFonts.mono(size: 10.5),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: qty <= 0 ? null : () => _setQty(p, qty - 1),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text('$qty', style: AppFonts.mono(size: 14, weight: FontWeight.w600)),
                          IconButton(
                            onPressed: qty >= p.stock ? null : () => _setQty(p, qty + 1),
                            icon: const Icon(Icons.add_circle_outline, color: AppColors.navy),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: ElevatedButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text('${S.t('validateSale')} · ${formatMoney(_total, withCode: false)}'),
          ),
        ),
      ),
    );
  }
}
