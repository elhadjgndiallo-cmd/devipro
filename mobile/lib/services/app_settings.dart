import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/models.dart';
import 'api_service.dart';

class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final AppSettings instance = AppSettings._();

  static const languages = [
    ('fr', 'Français'),
    ('en', 'English'),
  ];

  static const currencies = [
    ('GNF', 'Franc guinéen'),
    ('USD', 'US Dollar'),
    ('EUR', 'Euro'),
    ('XOF', 'Franc CFA'),
    ('GBP', 'Pound sterling'),
    ('MAD', 'Dirham'),
    ('CAD', 'Canadian dollar'),
    ('CHF', 'Swiss franc'),
  ];

  final _storage = const FlutterSecureStorage();
  String language = 'fr';
  String currency = 'GNF';

  bool get isEnglish => language == 'en';

  String get languageLabel =>
      languages.firstWhere((e) => e.$1 == language, orElse: () => languages.first).$2;

  String get currencyLabel {
    final found = currencies.where((e) => e.$1 == currency);
    if (found.isEmpty) return currency;
    return '${found.first.$1} · ${found.first.$2}';
  }

  Future<void> loadLocal() async {
    language = (await _storage.read(key: 'app_language')) ?? 'fr';
    currency = (await _storage.read(key: 'app_currency')) ?? 'GNF';
    if (language != 'en' && language != 'fr') language = 'fr';
    notifyListeners();
  }

  Future<void> persistLocal() async {
    await _storage.write(key: 'app_language', value: language);
    await _storage.write(key: 'app_currency', value: currency);
  }

  void applyFromMap(Map<String, dynamic>? data) {
    if (data == null) return;
    final lang = data['language']?.toString().trim();
    final cur = data['currency']?.toString().trim();
    var changed = false;
    if (lang == 'fr' || lang == 'en') {
      language = lang!;
      changed = true;
    }
    if (cur != null && cur.isNotEmpty) {
      currency = cur.toUpperCase();
      changed = true;
    }
    if (changed) {
      persistLocal();
      notifyListeners();
    }
  }

  Future<bool> setLanguage(String code) async {
    if (code != 'fr' && code != 'en') return false;
    language = code;
    await persistLocal();
    notifyListeners();
    try {
      final data = await ApiService.instance.updateMyCompany({'language': code});
      if (data is Map) applyFromMap(Map<String, dynamic>.from(data));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> setCurrency(String code) async {
    if (code.isEmpty) return false;
    currency = code.toUpperCase();
    await persistLocal();
    notifyListeners();
    try {
      final data = await ApiService.instance.updateMyCompany({'currency': currency});
      if (data is Map) applyFromMap(Map<String, dynamic>.from(data));
      return true;
    } catch (_) {
      return false;
    }
  }

  void applyCompany(CompanyProfile company) {
    applyFromMap({'language': company.language, 'currency': company.currency});
  }
}
