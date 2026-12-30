import 'package:flutter/foundation.dart';

import '../models/shop_models.dart';
import 'api_service.dart';

class ShopSession extends ChangeNotifier {
  ShopSession._();
  static final ShopSession instance = ShopSession._();

  List<ShopOutlet> shops = [];
  String? selectedId;
  bool loading = false;
  String? error;

  ShopOutlet? get selected {
    for (final shop in shops) {
      if (shop.id == selectedId) return shop;
    }
    return shops.isEmpty ? null : shops.first;
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        ApiService.instance.shops(),
        ApiService.instance.myCompany(),
      ]);
      final rawShops = results[0] as List<dynamic>;
      shops = rawShops
          .whereType<Map>()
          .map((e) => ShopOutlet.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      final company = results[1];
      if (company is Map && company['selected_shop'] != null) {
        selectedId = company['selected_shop'].toString();
      }
      if (selectedId == null || !shops.any((s) => s.id == selectedId)) {
        selectedId = shops.isEmpty ? null : shops.first.id;
      }
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> select(String id) async {
    selectedId = id;
    notifyListeners();
    try {
      await ApiService.instance.selectShop(id);
    } catch (_) {}
  }

  void clear() {
    shops = [];
    selectedId = null;
    error = null;
    notifyListeners();
  }
}
