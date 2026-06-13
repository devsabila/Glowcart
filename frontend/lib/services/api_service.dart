import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

/// Centralised HTTP client for GlowCart.
///
/// • Automatically injects `Authorization: Bearer <token>` on every call.
/// • Intercepts 401 / 403 responses and fires [_onUnauthorized], which
///   AuthProvider wires up to clear the session and navigate to Login.
class ApiService {
  // ── Static state ─────────────────────────────────────────────────────────
  static Future<void> Function()? _onUnauthorized;

  /// Call once after a successful login / auto-login to register the
  /// session-expiry handler.
  static void configure({required Future<void> Function() onUnauthorized}) {
    _onUnauthorized = onUnauthorized;
  }

  // ── Internal helpers ──────────────────────────────────────────────────────
  static Uri _uri(String path) =>
      Uri.parse('${AppConstants.baseUrl}$path');

  static Map<String, String> _authHeaders(String token) => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

  static Map<String, String> _getHeaders(String token) => {
        'Authorization': 'Bearer $token',
      };

  static void _intercept(http.Response res) {
    if (res.statusCode == 401 || res.statusCode == 403) {
      _onUnauthorized?.call();
    }
  }

  // ── Authenticated requests ─────────────────────────────────────────────────

  static Future<http.Response> authGet(String path, String token) async {
    final res =
        await http.get(_uri(path), headers: _getHeaders(token));
    _intercept(res);
    return res;
  }

  static Future<http.Response> authPost(
      String path, String token, Map<String, dynamic> body) async {
    final res = await http.post(_uri(path),
        headers: _authHeaders(token), body: jsonEncode(body));
    _intercept(res);
    return res;
  }

  static Future<http.Response> authPut(
      String path, String token, Map<String, dynamic> body) async {
    final res = await http.put(_uri(path),
        headers: _authHeaders(token), body: jsonEncode(body));
    _intercept(res);
    return res;
  }

  static Future<http.Response> authDelete(
      String path, String token) async {
    final res =
        await http.delete(_uri(path), headers: _getHeaders(token));
    _intercept(res);
    return res;
  }

  // ── Public (unauthenticated) requests ─────────────────────────────────────

  static Future<http.Response> publicGet(String path) =>
      http.get(_uri(path));

  static Future<http.Response> publicPost(
          String path, Map<String, dynamic> body) =>
      http.post(_uri(path),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body));
}
