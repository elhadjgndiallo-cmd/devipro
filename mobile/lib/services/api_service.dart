import 'dart:convert';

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

  static const String baseUrl = String.fromEnvironment(
    'DEVIPRO_API_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );

  final _storage = const FlutterSecureStorage();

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
      throw ApiException('Identifiants incorrects');
    }
    await _saveTokens(jsonDecode(res.body));
  }

  Future<void> register({
    required String email,
    required String username,
    required String phone,
    required String password,
    required String companyName,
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
      }),
    );
    if (res.statusCode != 201) {
      throw ApiException('Impossible de créer le compte');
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
    await _storage.deleteAll();
  }

  Future<bool> get isLoggedIn async => (await _storage.read(key: 'access_token')) != null;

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

  dynamic _handle(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (res.body.isEmpty) return null;
      return jsonDecode(res.body);
    }
    throw ApiException('Erreur API (${res.statusCode}) : ${res.body}');
  }

  // ---------------- Ressources ----------------

  Future<dynamic> myCompany() => _get('/companies/me/');
  Future<dynamic> myStats() => _get('/dashboard/stats/');
  Future<dynamic> adminStats() => _get('/dashboard/admin-stats/');

  Future<List<dynamic>> clients() async => await _get('/clients/');
  Future<List<dynamic>> services() async => await _get('/catalog/');
  Future<List<dynamic>> quotes() async => await _get('/quotes/');
  Future<List<dynamic>> companies() async => await _get('/companies/');
  Future<List<dynamic>> tickets() async => await _get('/support/');

  Future<dynamic> createQuote(Map<String, dynamic> payload) => _post('/quotes/', payload);
  Future<dynamic> markQuotePaid(String id) => _post('/quotes/$id/mark_paid/', {});
  Future<dynamic> convertToInvoice(String id) => _post('/quotes/$id/convert_to_invoice/', {});
  Future<dynamic> suspendCompany(String id) => _post('/companies/$id/suspend/', {});
  Future<dynamic> activateCompany(String id) => _post('/companies/$id/activate/', {});
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}
