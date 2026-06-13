import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart' show navigatorKey;
import '../models/user_model.dart';
import '../screens/auth/login_screen.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

enum AuthStatus { idle, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.idle;
  UserModel? _user;
  String? _token;
  String? _errorMessage;

  AuthStatus get status       => _status;
  UserModel? get user         => _user;
  String?    get token        => _token;
  String?    get errorMessage => _errorMessage;
  bool       get isLoggedIn   => _token != null && _user != null;

  // ── Wire up ApiService so all providers auto-logout on 401/403 ──
  void _configureApiService() {
    ApiService.configure(onUnauthorized: handleUnauthorized);
  }

  // ── Called by ApiService when any API returns 401 or 403 ──────────────────
  Future<void> handleUnauthorized() async {
    // Prevent duplicate calls if already logged out
    if (_status == AuthStatus.unauthenticated) return;

    await _clearSession();
    _status = AuthStatus.unauthenticated;
    notifyListeners();

    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  // ── Load token from storage on app start ──────────────────────────────────
  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('token');
    if (savedToken == null) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    _token = savedToken;

    try {
      final res = await http.get(
        Uri.parse('${AppConstants.baseUrl}/auth/me'),
        headers: {'Authorization': 'Bearer $_token'},
      );
      final data = jsonDecode(res.body);
      if (res.statusCode == 200 && data['success']) {
        _user = UserModel.fromJson(data['user']);
        _status = AuthStatus.authenticated;
        _configureApiService();
      } else {
        await _clearSession();
        _status = AuthStatus.unauthenticated;
      }
    } catch (_) {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  // ── Login ──────────────────────────────────────────────────────────────────
  Future<bool> login(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await http.post(
        Uri.parse('${AppConstants.baseUrl}/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      final data = jsonDecode(res.body);

      if (res.statusCode == 200 && data['success']) {
        _token = data['token'];
        _user  = UserModel.fromJson(data['user']);
        await _saveSession(_token!);
        _status = AuthStatus.authenticated;
        _configureApiService();
        notifyListeners();
        return true;
      } else {
        _errorMessage = data['message'] ?? 'Login failed.';
        _status = AuthStatus.error;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Network error. Check your connection.';
      _status = AuthStatus.error;
      notifyListeners();
      return false;
    }
  }

  // ── Signup ─────────────────────────────────────────────────────────────────
  Future<bool> signup(String name, String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await http.post(
        Uri.parse('${AppConstants.baseUrl}/auth/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      );
      final data = jsonDecode(res.body);

      if (res.statusCode == 201 && data['success']) {
        _token = data['token'];
        _user  = UserModel.fromJson(data['user']);
        await _saveSession(_token!);
        _status = AuthStatus.authenticated;
        _configureApiService();
        notifyListeners();
        return true;
      } else {
        _errorMessage = data['message'] ?? 'Signup failed.';
        _status = AuthStatus.error;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Network error. Check your connection.';
      _status = AuthStatus.error;
      notifyListeners();
      return false;
    }
  }

  // ── Logout ─────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    if (_token != null) {
      try {
        await http.post(
          Uri.parse('${AppConstants.baseUrl}/auth/logout'),
          headers: {'Authorization': 'Bearer $_token'},
        );
      } catch (_) {}
    }
    await _clearSession();
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> _saveSession(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    _token = null;
    _user  = null;
  }
}
