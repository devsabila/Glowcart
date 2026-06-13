import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/cart_model.dart';
import '../services/api_service.dart';

class CartProvider extends ChangeNotifier {
  List<CartItem> _items    = [];
  double         _total    = 0.0;
  bool           _isLoading = false;
  String?        _error;

  List<CartItem> get items     => _items;
  double         get total     => _total;
  int            get count     => _items.length;
  bool           get isLoading => _isLoading;
  String?        get error     => _error;

  // ── Fetch cart ──
  Future<void> fetchCart(String token) async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await ApiService.authGet('/cart', token);
      final data = jsonDecode(res.body);
      if (res.statusCode == 200 && data['success']) {
        _items = (data['items'] as List).map((i) => CartItem.fromJson(i)).toList();
        _total = double.tryParse(data['total'].toString()) ?? 0.0;
      }
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  // ── Add to cart ──
  Future<bool> addToCart(int productId, String token, {int quantity = 1}) async {
    try {
      final res = await ApiService.authPost(
          '/cart', token, {'product_id': productId, 'quantity': quantity});
      if (res.statusCode == 200 || res.statusCode == 201) {
        await fetchCart(token);
        return true;
      }
    } catch (_) {}
    return false;
  }

  // ── Update quantity ──
  Future<void> updateQuantity(int cartId, int quantity, String token) async {
    try {
      await ApiService.authPut('/cart/$cartId', token, {'quantity': quantity});
      await fetchCart(token);
    } catch (_) {}
  }

  // ── Remove item ──
  Future<void> removeItem(int cartId, String token) async {
    try {
      await ApiService.authDelete('/cart/$cartId', token);
      await fetchCart(token);
    } catch (_) {}
  }

  // ── Clear cart ──
  Future<void> clearCart(String token) async {
    try {
      await ApiService.authDelete('/cart', token);
      _items = [];
      _total = 0;
      notifyListeners();
    } catch (_) {}
  }

  void resetCart() {
    _items = [];
    _total = 0;
    notifyListeners();
  }
}
