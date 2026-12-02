import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Mock backend from docker-compose.yml. Override at build time with
// --dart-define=DVFA_API_BASE=http://<host>:<port>
const String apiBaseUrl = String.fromEnvironment(
  'DVFA_API_BASE',
  defaultValue: 'http://127.0.0.1:5000',
);

// Same key the server signs tokens with, so the app can reject tampered tokens.
const String _jwtSigningKey = 'dvfa-hs256-signing-key-2026-prod';

const Duration _timeout = Duration(seconds: 5);

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  String? _token;

  /// Claims of the current session token, or null when not logged in.
  final ValueNotifier<Map<String, dynamic>?> session = ValueNotifier(null);

  String? get accountId => session.value?['sub'] as String?;
  bool get isAdmin => session.value?['role'] == 'admin';

  Future<void> login(String accountId, String pin) async {
    final response = await http
        .post(
          Uri.parse('$apiBaseUrl/v1/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'account_id': accountId, 'pin': pin}),
        )
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw const ApiException('Login rejected by the server.');
    }

    final token = (jsonDecode(response.body) as Map<String, dynamic>)['token'] as String;
    final claims = _verifyToken(token);
    if (claims == null) {
      throw const ApiException('Server returned an invalid session token.');
    }

    _token = token;
    session.value = claims;
  }

  /// Logs in with the credentials saved on the login screen if there's no session yet.
  Future<void> ensureSession() async {
    if (_token != null) return;
    final prefs = await SharedPreferences.getInstance();
    final accountId = prefs.getString('account_id');
    final pin = prefs.getString('pin');
    if (accountId == null || pin == null) {
      throw const ApiException('Not logged in.');
    }
    await login(accountId, pin);
  }

  void logout() {
    _token = null;
    session.value = null;
  }

  Future<Map<String, dynamic>> getTransactions(String accountId) {
    return _get('/v1/accounts/$accountId/transactions');
  }

  Future<List<dynamic>> getCustomers() async {
    final data = await _get('/v1/admin/customers');
    return data['customers'] as List<dynamic>;
  }

  Future<Map<String, dynamic>> _get(String path) async {
    await ensureSession();
    final response = await http
        .get(
          Uri.parse('$apiBaseUrl$path'),
          headers: {'Authorization': 'Bearer $_token'},
        )
        .timeout(_timeout);

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200) {
      throw ApiException(data['message'] as String? ?? 'Request failed.');
    }
    return data;
  }

  /// Checks the HS256 signature and expiry, and returns the claims if valid.
  Map<String, dynamic>? _verifyToken(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;

    final hmac = Hmac(sha256, utf8.encode(_jwtSigningKey));
    final expected = hmac.convert(utf8.encode('${parts[0]}.${parts[1]}')).bytes;
    final actual = base64Url.decode(base64Url.normalize(parts[2]));
    if (!listEquals(expected, actual)) return null;

    final claims = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    ) as Map<String, dynamic>;

    final exp = claims['exp'] as int?;
    if (exp != null && DateTime.now().millisecondsSinceEpoch ~/ 1000 >= exp) {
      return null;
    }
    return claims;
  }
}
