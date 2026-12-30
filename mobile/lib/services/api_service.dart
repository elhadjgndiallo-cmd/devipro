import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

/// Point d'entrée unique vers l'API Django REST Framework.
///
/// Toutes les URLs correspondent aux endpoints documentés dans
/// `backend/README.md`. Changez [baseUrl] pour pointer vers votre serveur
/// (ex: http://10.0.2.2:8000 pour l'émulateur Android, ou votre domaine
/// de production).
class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  static const String _definedUrl = String.fromEnvironment(
    'DEVIPRO_API_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );

  static const String _webDefaultUrl = 'https://devipro.dademayoh.com/api';

  String _runtimeUrl = kIsWeb ? _webDefaultUrl : '';
  final _storage = const FlutterSecureStorage();
  bool isStaff = false;
  String companyStatus = '';
  String profileKind = 'prestataire';
  String? activeUntil;
  Map<String, dynamic>? lastMe;
  VoidCallback? onAccessRevoked;
  bool _accessRevokePosted = false;

  bool get canUseApp => isStaff || companyStatus == 'active';
  bool get isCompanyPending => companyStatus == 'pending';
  bool get isMerchant => profileKind == 'commercant';

  String get baseUrl {
    final url = _runtimeUrl.isNotEmpty ? _runtimeUrl : _definedUrl;
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  /// Sur le web, lit `/config.json` (modifiable sur o2switch sans recompiler).
  /// Ne bloque pas le premier écran : l’URL de prod est déjà en fallback.
  Future<void> loadConfig() async {
    if (!kIsWeb) return;
    try {
      final res = await http.get(Uri.base.resolve('config.json')).timeout(const Duration(seconds: 2));
      if (res.statusCode != 200) return;
      final data = jsonDecode(res.body);
      final url = data is Map ? (data['apiUrl']?.toString().trim() ?? '') : '';
      if (url.startsWith('http') && !url.contains('VOTRE-DOMAINE')) {
        _runtimeUrl = url.endsWith('/') ? url.substring(0, url.length - 1) : url;
      }
    } catch (_) {}
  }

  Future<void> _saveTokens(Map<String, dynamic> body) async {
    await _storage.write(key: 'access_token', value: body['access']);
    if (body['refresh'] != null) {
      await _storage.write(key: 'refresh_token', value: body['refresh']);
    }
  }

  Future<Map<String, String>> _headers({bool auth = true}) async {
    final headers = {'Content-Type': 'application/json'};
    if (auth) {
      final token = await _storage.read(key: 'access_token');
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // ---------------- Auth ----------------

  Future<void> login({required String email, required String password}) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/login/'),
      headers: await _headers(auth: false),
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode != 200) {
      throw ApiException(_formatApiError(res.body, 'Identifiants incorrects'));
    }
    final body = jsonDecode(res.body);
    await _saveTokens(body);
    if (body is Map) {
      _applyAccess(Map<String, dynamic>.from(body));
    }
    await me();
  }

  Future<void> register({
    required String email,
    required String username,
    required String phone,
    required String password,
    required String companyName,
    required String profileKind,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/register/'),
      headers: await _headers(auth: false),
      body: jsonEncode({
        'email': email,
        'username': username,
        'phone': phone,
        'password': password,
        'company_name': companyName,
        'profile_kind': profileKind,
      }),
    );
    if (res.statusCode != 201) {
      throw ApiException(_formatApiError(res.body, 'Impossible de créer le compte'));
    }
    await login(email: email, password: password);
  }

  Future<void> logout() async {
    // Revoque le refresh token cote serveur avant de nettoyer le stockage
    // local. On ignore les erreurs reseau : la deconnexion locale doit
    // toujours reussir meme hors-ligne.
    final refresh = await _storage.read(key: 'refresh_token');
    if (refresh != null) {
      try {
        await http.post(
          Uri.parse('$baseUrl/auth/logout/'),
          headers: await _headers(),
          body: jsonEncode({'refresh': refresh}),
        );
      } catch (_) {
        // Pas de connexion : on nettoie quand meme le stockage local.
      }
    }
    isStaff = false;
    companyStatus = '';
    profileKind = 'prestataire';
    activeUntil = null;
    lastMe = null;
    _accessRevokePosted = false;
    final lang = await _storage.read(key: 'app_language');
    final cur = await _storage.read(key: 'app_currency');
    await _storage.deleteAll();
    if (lang != null) await _storage.write(key: 'app_language', value: lang);
    if (cur != null) await _storage.write(key: 'app_currency', value: cur);
  }

  Future<bool> get isLoggedIn async => (await _storage.read(key: 'access_token')) != null;

  Future<Map<String, dynamic>?> me() async {
    final raw = await _get('/auth/me/');
    if (raw is Map) {
      final data = Map<String, dynamic>.from(raw);
      _applyAccess(data);
      return data;
    }
    isStaff = false;
    companyStatus = '';
    profileKind = 'prestataire';
    activeUntil = null;
    return null;
  }

  void _applyAccess(Map<String, dynamic> data) {
    lastMe = data;
    isStaff = data['is_staff'] == true;
    final kind = data['profile_kind']?.toString().trim() ?? '';
    if (kind == 'commercant' || kind == 'prestataire') profileKind = kind;
    final status = data['company_status']?.toString().trim() ?? '';
    if (status.isNotEmpty) companyStatus = status;
    final until = data['active_until']?.toString().trim();
    if (until != null && until.isNotEmpty) {
      activeUntil = until;
    } else if (data.containsKey('active_until')) {
      activeUntil = null;
    }
    if (canUseApp) _accessRevokePosted = false;
  }

  // ---------------- Generic helpers ----------------

  Future<dynamic> _get(String path) async {
    final res = await http.get(Uri.parse('$baseUrl$path'), headers: await _headers());
    return _handle(res);
  }

  Future<dynamic> _post(String path, Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return _handle(res);
  }

  Future<dynamic> _patch(String path, Map<String, dynamic> body) async {
    final res = await http.patch(
      Uri.parse('$baseUrl$path'),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return _handle(res);
  }

  Future<dynamic> _delete(String path) async {
    final res = await http.delete(Uri.parse('$baseUrl$path'), headers: await _headers());
    return _handle(res);
  }

  List<dynamic> _asList(dynamic data) {
    if (data is List) return data;
    if (data is Map && data['results'] is List) return data['results'] as List;
    return [];
  }

  dynamic _handle(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (res.body.isEmpty) return null;
      return jsonDecode(res.body);
    }
    final msg = _formatApiError(res.body, 'Erreur API (${res.statusCode})');
    if (res.statusCode == 403 && _looksLikeAccountBlocked(msg)) {
      if (companyStatus != 'pending') companyStatus = 'suspended';
      _notifyAccessRevoked();
    }
    throw ApiException(msg);
  }

  bool _looksLikeAccountBlocked(String msg) {
    final m = msg.toLowerCase();
    return m.contains('expir') ||
        m.contains('activ') ||
        m.contains('suspend') ||
        m.contains('attente');
  }

  void _notifyAccessRevoked() {
    if (isStaff || _accessRevokePosted) return;
    _accessRevokePosted = true;
    onAccessRevoked?.call();
  }

  String _formatApiError(String body, String fallback) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        final parts = <String>[];
        decoded.forEach((key, value) {
          if (value is List) {
            parts.addAll(value.map((e) => e.toString()));
          } else if (value != null) {
            parts.add(value.toString());
          }
        });
        if (parts.isNotEmpty) return parts.join('\n');
      }
    } catch (_) {}
    return fallback;
  }

  // ---------------- Ressources ----------------

  String get origin {
    var u = baseUrl;
    if (u.endsWith('/')) u = u.substring(0, u.length - 1);
    if (u.endsWith('/api')) u = u.substring(0, u.length - 4);
    return u;
  }

  String resolveMedia(String? path) {
    if (path == null || path.isEmpty || path == 'null') return '';
    var p = path.trim();
    if (p.startsWith('http://') || p.startsWith('https://')) {
      final uri = Uri.tryParse(p);
      if (uri == null) return p;
      var loc = uri.path;
      if (loc.startsWith('/media/') && !loc.startsWith('/api/media/')) {
        loc = '/api$loc';
      }
      return uri.replace(path: loc).toString();
    }
    if (!p.startsWith('/')) p = '/$p';
    if (p.startsWith('/media/') && !p.startsWith('/api/media/')) {
      p = '/api$p';
    }
    return '$origin$p';
  }

  Future<dynamic> myCompany() => _get('/companies/me/');

  Future<dynamic> updateMyCompany(
    Map<String, String> fields, {
    String? logoPath,
    List<int>? logoBytes,
    String logoName = 'logo.png',
  }) async {
    final hasFile = (logoPath != null && logoPath.isNotEmpty) || (logoBytes != null && logoBytes.isNotEmpty);
    if (!hasFile) {
      return _postCompanySave(fields);
    }
    try {
      return await _multipartCompanySave(
        '/companies/me/save/',
        fields,
        logoPath: logoPath,
        logoBytes: logoBytes,
        logoName: logoName,
      );
    } on ApiException {
      return _multipartCompanySave(
        '/companies/me/',
        fields,
        logoPath: logoPath,
        logoBytes: logoBytes,
        logoName: logoName,
      );
    }
  }

  Future<dynamic> _postCompanySave(Map<String, String> fields) async {
    try {
      return await _post('/companies/me/save/', fields);
    } on ApiException {
      return _post('/companies/me/', fields);
    }
  }

  Future<dynamic> _multipartCompanySave(
    String path,
    Map<String, String> fields, {
    String? logoPath,
    List<int>? logoBytes,
    String logoName = 'logo.png',
  }) async {
    final token = await _storage.read(key: 'access_token');
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl$path'));
    if (token != null) req.headers['Authorization'] = 'Bearer $token';
    req.fields.addAll(fields);
    if (logoBytes != null && logoBytes.isNotEmpty) {
      req.files.add(http.MultipartFile.fromBytes('logo', logoBytes, filename: logoName));
    } else if (logoPath != null && logoPath.isNotEmpty) {
      req.files.add(await http.MultipartFile.fromPath('logo', logoPath));
    }
    final streamed = await req.send();
    final res = await http.Response.fromStream(streamed);
    return _handle(res);
  }
  Future<dynamic> myStats() => _get('/dashboard/stats/');
  Future<dynamic> adminStats() => _get('/dashboard/admin-stats/');

  Future<List<dynamic>> clients() async => _asList(await _get('/clients/'));

  Future<dynamic> createClient(Map<String, dynamic> payload) => _post('/clients/', payload);
  Future<List<dynamic>> services() async => _asList(await _get('/catalog/'));
  Future<List<dynamic>> quotes() async => _asList(await _get('/quotes/'));
  Future<dynamic> quote(String id) => _get('/quotes/$id/');
  Future<List<dynamic>> companies() async => _asList(await _get('/companies/'));
  Future<List<dynamic>> tickets({bool mine = false}) async =>
      _asList(await _get(mine ? '/support/?mine=1' : '/support/'));

  Future<dynamic> createTicket({required String subject, required String message}) =>
      _post('/support/', {'subject': subject, 'message': message});

  Future<dynamic> resolveTicket(String id) => _post('/support/$id/resolve/', {});

  Future<dynamic> createQuote(Map<String, dynamic> payload) => _post('/quotes/', payload);
  Future<dynamic> updateQuote(String id, Map<String, dynamic> payload) =>
      _post('/quotes/$id/save/', payload);
  Future<dynamic> markQuotePaid(String id) => _post('/quotes/$id/mark_paid/', {});
  Future<dynamic> convertToInvoice(String id) => _post('/quotes/$id/convert_to_invoice/', {});
  Future<List<dynamic>> invoices() async => _asList(await _get('/invoices/'));
  Future<dynamic> invoice(String id) => _get('/invoices/$id/');
  Future<dynamic> createPayment(Map<String, dynamic> payload) => _post('/payments/', payload);
  Future<dynamic> suspendCompany(String id) => _post('/companies/$id/suspend/', {});
  Future<dynamic> activateCompany(String id, {required String activeUntil}) => _post(
        '/companies/$id/activate/',
        {'active_until': activeUntil},
      );
  Future<void> deleteCompany(String id) async {
    await _delete('/companies/$id/');
  }

  Future<dynamic> updateCompany(String id, Map<String, dynamic> payload) =>
      _patch('/companies/$id/', payload);

  Future<dynamic> setCompanyRole(String id, {required bool isStaff}) =>
      _post('/companies/$id/set_role/', {'is_staff': isStaff});

  String _query(Map<String, String?> params) {
    final parts = <String>[];
    params.forEach((key, value) {
      if (value != null && value.isNotEmpty) {
        parts.add('$key=${Uri.encodeQueryComponent(value)}');
      }
    });
    return parts.isEmpty ? '' : '?${parts.join('&')}';
  }

  Future<List<dynamic>> shops() async => _asList(await _get('/shops/'));

  Future<dynamic> createShop(Map<String, dynamic> payload) => _post('/shops/', payload);

  Future<dynamic> updateShop(String id, Map<String, dynamic> payload) =>
      _patch('/shops/$id/', payload);

  Future<dynamic> selectShop(String id) => _post('/shops/$id/select/', {});

  Future<List<dynamic>> shopProducts({String? shop}) async =>
      _asList(await _get('/shops/products/${_query({'shop': shop})}'));

  Future<dynamic> createProduct(Map<String, dynamic> payload) =>
      _post('/shops/products/', payload);

  Future<dynamic> updateProduct(String id, Map<String, dynamic> payload) =>
      _patch('/shops/products/$id/', payload);

  Future<List<dynamic>> stockMoves({String? shop, String? product}) async =>
      _asList(await _get('/shops/stock-moves/${_query({'shop': shop, 'product': product})}'));

  Future<dynamic> createStockMove(Map<String, dynamic> payload) =>
      _post('/shops/stock-moves/', payload);

  Future<List<dynamic>> shopSales({String? shop}) async =>
      _asList(await _get('/shops/sales/${_query({'shop': shop})}'));

  Future<dynamic> createSale(Map<String, dynamic> payload) =>
      _post('/shops/sales/', payload);

  Future<List<dynamic>> cashEntries({String? shop}) async =>
      _asList(await _get('/shops/cash-entries/${_query({'shop': shop})}'));

  Future<dynamic> createCashEntry(Map<String, dynamic> payload) =>
      _post('/shops/cash-entries/', payload);

  Future<dynamic> shopReport({String? from, String? to, String? shop}) =>
      _get('/shops/reports/${_query({'from': from, 'to': to, 'shop': shop})}');
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}
