import 'package:flutter/material.dart';

import '../../models/shop_models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';

Future<ShopOutlet?> showShopEditor(BuildContext context, {ShopOutlet? shop}) {
  return showModalBottomSheet<ShopOutlet>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (ctx) => _ShopForm(shop: shop),
  );
}

Future<bool> showProductEditor(BuildContext context, {ShopProduct? product}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (ctx) => _ProductForm(product: product),
  );
  return result == true;
}

Future<bool> showStockMoveSheet(
  BuildContext context, {
  required ShopProduct product,
  required String shopId,
  required String kind,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (ctx) => _StockMoveForm(product: product, shopId: shopId, kind: kind),
  );
  return result == true;
}

Future<bool> showCashExpenseSheet(BuildContext context, {required String shopId}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (ctx) => _CashExpenseForm(shopId: shopId),
  );
  return result == true;
}

class _ShopForm extends StatefulWidget {
  final ShopOutlet? shop;
  const _ShopForm({this.shop});

  @override
  State<_ShopForm> createState() => _ShopFormState();
}

class _ShopFormState extends State<_ShopForm> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final shop = widget.shop;
    if (shop != null) {
      _name.text = shop.name;
      _address.text = shop.address;
      _phone.text = shop.phone;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Le nom de la boutique est requis.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final payload = {
        'name': _name.text.trim(),
        'address': _address.text.trim(),
        'phone': _phone.text.trim(),
      };
      final raw = widget.shop == null
          ? await ApiService.instance.createShop(payload)
          : await ApiService.instance.updateShop(widget.shop!.id, payload);
      if (!mounted) return;
      if (raw is Map) {
        Navigator.pop(context, ShopOutlet.fromJson(Map<String, dynamic>.from(raw)));
      } else {
        Navigator.pop(context, widget.shop);
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.shop == null ? 'Nouvelle boutique' : 'Modifier la boutique',
              style: AppFonts.display(size: 18, weight: FontWeight.w600, color: AppColors.navy)),
          const SizedBox(height: 14),
          if (_error != null) ...[
            Text(_error!, style: AppFonts.body(size: 12.5, color: AppColors.terracotta)),
            const SizedBox(height: 8),
          ],
          TextField(controller: _name, decoration: const InputDecoration(hintText: 'Nom de la boutique')),
          const SizedBox(height: 10),
          TextField(controller: _address, decoration: const InputDecoration(hintText: 'Adresse')),
          const SizedBox(height: 10),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(hintText: 'Téléphone'),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loading ? null : _save,
            child: _loading
                ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}

class _ProductForm extends StatefulWidget {
  final ShopProduct? product;
  const _ProductForm({this.product});

  @override
  State<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<_ProductForm> {
  final _name = TextEditingController();
  final _sku = TextEditingController();
  final _buy = TextEditingController();
  final _sell = TextEditingController();
  final _min = TextEditingController();
  String _unit = 'piece';
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    if (p != null) {
      _name.text = p.name;
      _sku.text = p.sku;
      _buy.text = p.buyPrice == 0 ? '' : '${p.buyPrice}';
      _sell.text = p.sellPrice == 0 ? '' : '${p.sellPrice}';
      _min.text = p.minStock == 0 ? '' : '${p.minStock}';
      _unit = p.unit;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _sku.dispose();
    _buy.dispose();
    _sell.dispose();
    _min.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Le nom du produit est requis.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final payload = {
        'name': _name.text.trim(),
        'sku': _sku.text.trim(),
        'buy_price': parseShopNum(_buy.text),
        'sell_price': parseShopNum(_sell.text),
        'unit': _unit,
        'min_stock': parseShopNum(_min.text),
      };
      if (widget.product == null) {
        await ApiService.instance.createProduct(payload);
      } else {
        await ApiService.instance.updateProduct(widget.product!.id, payload);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.product == null ? 'Nouveau produit' : 'Modifier le produit',
                style: AppFonts.display(size: 18, weight: FontWeight.w600, color: AppColors.navy)),
            const SizedBox(height: 14),
            if (_error != null) ...[
              Text(_error!, style: AppFonts.body(size: 12.5, color: AppColors.terracotta)),
              const SizedBox(height: 8),
            ],
            TextField(controller: _name, decoration: const InputDecoration(hintText: 'Nom')),
            const SizedBox(height: 10),
            TextField(controller: _sku, decoration: const InputDecoration(hintText: 'Référence')),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _buy,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(hintText: 'Prix achat'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _sell,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(hintText: 'Prix vente'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _unit,
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(value: 'piece', child: Text('Pièce')),
                        DropdownMenuItem(value: 'kg', child: Text('Kg')),
                        DropdownMenuItem(value: 'l', child: Text('Litre')),
                        DropdownMenuItem(value: 'unite', child: Text('Unité')),
                      ],
                      onChanged: (v) => setState(() => _unit = v ?? 'piece'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _min,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(hintText: 'Stock min.'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _save,
              child: _loading
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StockMoveForm extends StatefulWidget {
  final ShopProduct product;
  final String shopId;
  final String kind;
  const _StockMoveForm({required this.product, required this.shopId, required this.kind});

  @override
  State<_StockMoveForm> createState() => _StockMoveFormState();
}

class _StockMoveFormState extends State<_StockMoveForm> {
  final _qty = TextEditingController();
  final _price = TextEditingController();
  final _note = TextEditingController();
  late String _reason;
  bool _loading = false;
  String? _error;

  bool get _isIn => widget.kind == 'entree';

  @override
  void initState() {
    super.initState();
    _reason = _isIn ? 'achat' : 'perte';
    _price.text = _isIn
        ? (widget.product.buyPrice == 0 ? '' : '${widget.product.buyPrice}')
        : (widget.product.buyPrice == 0 ? '' : '${widget.product.buyPrice}');
  }

  @override
  void dispose() {
    _qty.dispose();
    _price.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final qty = parseShopNum(_qty.text);
    if (qty <= 0) {
      setState(() => _error = 'Indiquez une quantité positive.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ApiService.instance.createStockMove({
        'shop': widget.shopId,
        'product': widget.product.id,
        'kind': widget.kind,
        'reason': _reason,
        'quantity': qty,
        'unit_price': parseShopNum(_price.text),
        'note': _note.text.trim(),
      });
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reasons = _isIn
        ? const [
            ('achat', 'Achat'),
            ('reappro', 'Réapprovisionnement'),
            ('ajustement', 'Ajustement'),
          ]
        : const [
            ('perte', 'Perte'),
            ('usage', 'Usage interne'),
            ('ajustement', 'Ajustement'),
          ];
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _isIn ? 'Entrée de stock' : 'Sortie de stock',
            style: AppFonts.display(size: 18, weight: FontWeight.w600, color: AppColors.navy),
          ),
          const SizedBox(height: 4),
          Text(widget.product.name, style: AppFonts.body(size: 13, color: AppColors.inkSoft)),
          const SizedBox(height: 14),
          if (_error != null) ...[
            Text(_error!, style: AppFonts.body(size: 12.5, color: AppColors.terracotta)),
            const SizedBox(height: 8),
          ],
          TextField(
            controller: _qty,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(hintText: 'Quantité'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _price,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(hintText: _isIn ? 'Prix unitaire d’achat' : 'Prix unitaire (coût)'),
          ),
          const SizedBox(height: 10),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _reason,
              isExpanded: true,
              items: reasons.map((r) => DropdownMenuItem(value: r.$1, child: Text(r.$2))).toList(),
              onChanged: (v) => setState(() => _reason = v ?? _reason),
            ),
          ),
          const SizedBox(height: 10),
          TextField(controller: _note, decoration: const InputDecoration(hintText: 'Motif (optionnel)')),
          if (_isIn && _reason == 'achat') ...[
            const SizedBox(height: 8),
            Text('Un achat débite aussi la caisse du même montant.',
                style: AppFonts.body(size: 11.5, color: AppColors.inkSoft)),
          ],
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loading ? null : _save,
            child: _loading
                ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(_isIn ? 'Enregistrer l’entrée' : 'Enregistrer la sortie'),
          ),
        ],
      ),
    );
  }
}

class _CashExpenseForm extends StatefulWidget {
  final String shopId;
  const _CashExpenseForm({required this.shopId});

  @override
  State<_CashExpenseForm> createState() => _CashExpenseFormState();
}

class _CashExpenseFormState extends State<_CashExpenseForm> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = parseShopNum(_amount.text);
    if (amount <= 0) {
      setState(() => _error = 'Indiquez un montant.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ApiService.instance.createCashEntry({
        'shop': widget.shopId,
        'kind': 'out',
        'category': 'depense',
        'amount': amount,
        'note': _note.text.trim(),
      });
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Dépense de caisse', style: AppFonts.display(size: 18, weight: FontWeight.w600, color: AppColors.navy)),
          const SizedBox(height: 14),
          if (_error != null) ...[
            Text(_error!, style: AppFonts.body(size: 12.5, color: AppColors.terracotta)),
            const SizedBox(height: 8),
          ],
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(hintText: 'Montant'),
          ),
          const SizedBox(height: 10),
          TextField(controller: _note, decoration: const InputDecoration(hintText: 'Libellé')),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loading ? null : _save,
            child: _loading
                ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}
