import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/wishlist_model.dart';
import '../services/api_service.dart';

class WishlistProvider extends ChangeNotifier {
  List<WishlistItem> _items     = [];
  bool               _isLoading = false;
  String?            _error;

  List<WishlistItem> get items      => _items;
  int                get count      => _items.length;
  bool               get isLoading  => _isLoading;
  String?            get error      => _error;

  bool isWishlisted(int productId) =>
      _items.any((i) => i.productId == productId);

  // ── Fetch wishlist ──
  Future<void> fetchWishlist(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res  = await ApiService.authGet('/wishlist', token);
      final data = jsonDecode(res.body);
      if (res.statusCode == 200 && data['success']) {
        _items = (data['items'] as List)
            .map((i) => WishlistItem.fromJson(i))
            .toList();
      } else {
        _error = 'Failed to load wishlist.';
      }
    } catch (_) {
      _error = 'Network error.';
    }

    _isLoading = false;
    notifyListeners();
  }

  // ── Add to wishlist ──
  Future<String?> addToWishlist(int productId, String token) async {
    try {
      final res  = await ApiService.authPost(
          '/wishlist', token, {'product_id': productId});
      final data = jsonDecode(res.body);
      if (res.statusCode == 201 && data['success']) {
        await fetchWishlist(token);
        return null;
      }
      return data['message'] ?? 'Failed to add to wishlist.';
    } catch (_) {
      return 'Network error.';
    }
  }

  // ── Remove from wishlist ──
  Future<bool> removeFromWishlist(int wishlistId, String token) async {
    try {
      final res = await ApiService.authDelete('/wishlist/$wishlistId', token);
      if (res.statusCode == 200) {
        _items.removeWhere((i) => i.wishlistId == wishlistId);
        notifyListeners();
        return true;
      }
    } catch (_) {}
    return false;
  }

  // ── Remove by product ID (helper for toggle) ──
  Future<bool> removeByProductId(int productId, String token) async {
    if (!_items.any((i) => i.productId == productId)) return false;
    final found = _items.firstWhere((i) => i.productId == productId);
    return removeFromWishlist(found.wishlistId, token);
  }

  // ── Clear wishlist ──
  Future<bool> clearWishlist(String token) async {
    try {
      final res = await ApiService.authDelete('/wishlist', token);
      if (res.statusCode == 200) {
        _items.clear();
        notifyListeners();
        return true;
      }
    } catch (_) {}
    return false;
  }
}
