import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

class ProductProvider extends ChangeNotifier {
  List<Product> _products      = [];
  List<Product> _searchResults = [];
  List<String>  _categories    = ['All'];
  String        _selectedCat   = 'All';
  bool          _isLoading     = false;
  String?       _error;

  List<Product> get products      => _products;
  List<Product> get searchResults => _searchResults;
  List<String>  get categories    => _categories;
  String        get selectedCat   => _selectedCat;
  bool          get isLoading     => _isLoading;
  String?       get error         => _error;

  // ── Fetch all products (public) ──
  Future<void> fetchProducts({String? category, String? sort}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final params = <String, String>{};
      if (category != null && category != 'All') params['category'] = category;
      if (sort != null) params['sort'] = sort;

      final query = params.isNotEmpty
          ? '?' + params.entries.map((e) => '${e.key}=${e.value}').join('&')
          : '';

      final res  = await ApiService.publicGet('/products$query');
      final data = jsonDecode(res.body);

      if (res.statusCode == 200 && data['success']) {
        _products = (data['products'] as List).map((p) => Product.fromJson(p)).toList();
        final cats = _products.map((p) => p.category).toSet().toList();
        _categories = ['All', ...cats];
      } else {
        _error = 'Failed to load products.';
      }
    } catch (_) {
      _error = 'Network error.';
    }

    _isLoading = false;
    notifyListeners();
  }

  // ── Search products (public) ──
  Future<void> searchProducts(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }
    _isLoading = true;
    notifyListeners();

    try {
      final res  = await ApiService.publicGet(
          '/products/search?q=${Uri.encodeComponent(query)}');
      final data = jsonDecode(res.body);
      if (res.statusCode == 200 && data['success']) {
        _searchResults =
            (data['products'] as List).map((p) => Product.fromJson(p)).toList();
      }
    } catch (_) {}

    _isLoading = false;
    notifyListeners();
  }

  void setCategory(String cat) {
    _selectedCat = cat;
    fetchProducts(category: cat);
  }

  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }

  // ── Add product (auth) ──
  Future<bool> addProduct(Map<String, dynamic> payload, String token) async {
    try {
      final res = await ApiService.authPost('/products', token, payload);
      if (res.statusCode == 201) {
        await fetchProducts();
        return true;
      }
    } catch (_) {}
    return false;
  }

  // ── Update product (auth) ──
  Future<bool> updateProduct(
      int id, Map<String, dynamic> payload, String token) async {
    try {
      final res = await ApiService.authPut('/products/$id', token, payload);
      if (res.statusCode == 200) {
        await fetchProducts();
        return true;
      }
    } catch (_) {}
    return false;
  }

  // ── Delete product (auth) ──
  Future<bool> deleteProduct(int id, String token) async {
    try {
      final res = await ApiService.authDelete('/products/$id', token);
      if (res.statusCode == 200) {
        _products.removeWhere((p) => p.id == id);
        notifyListeners();
        return true;
      }
    } catch (_) {}
    return false;
  }
}
