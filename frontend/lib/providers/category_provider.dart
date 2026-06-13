import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../services/api_service.dart';

class CategoryProvider extends ChangeNotifier {
  List<Category> _categories = [];
  bool           _isLoading  = false;
  String?        _error;

  List<Category> get categories => _categories;
  bool           get isLoading  => _isLoading;
  String?        get error      => _error;

  // ── Fetch all categories (public) ──
  Future<void> fetchCategories() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res  = await ApiService.publicGet('/categories');
      final data = jsonDecode(res.body);
      if (res.statusCode == 200 && data['success']) {
        _categories = (data['categories'] as List)
            .map((c) => Category.fromJson(c))
            .toList();
      } else {
        _error = 'Failed to load categories.';
      }
    } catch (_) {
      _error = 'Network error.';
    }

    _isLoading = false;
    notifyListeners();
  }

  // ── Create category (auth) ──
  Future<bool> addCategory(
      String name, String iconUrl, String token) async {
    try {
      final res  = await ApiService.authPost(
          '/categories', token, {'name': name, 'icon_url': iconUrl});
      final data = jsonDecode(res.body);
      if (res.statusCode == 201 && data['success']) {
        _categories.add(Category.fromJson(data['category']));
        notifyListeners();
        return true;
      }
      _error = data['message'] ?? 'Failed to add category.';
    } catch (_) {
      _error = 'Network error.';
    }
    notifyListeners();
    return false;
  }

  // ── Update category (auth) ──
  Future<bool> updateCategory(
      int id, String name, String iconUrl, String token) async {
    try {
      final res  = await ApiService.authPut(
          '/categories/$id', token, {'name': name, 'icon_url': iconUrl});
      final data = jsonDecode(res.body);
      if (res.statusCode == 200 && data['success']) {
        final updated = Category.fromJson(data['category']);
        final idx = _categories.indexWhere((c) => c.id == id);
        if (idx != -1) _categories[idx] = updated;
        notifyListeners();
        return true;
      }
      _error = data['message'] ?? 'Failed to update category.';
    } catch (_) {
      _error = 'Network error.';
    }
    notifyListeners();
    return false;
  }

  // ── Delete category (auth) ──
  Future<String?> deleteCategory(int id, String token) async {
    try {
      final res  = await ApiService.authDelete('/categories/$id', token);
      final data = jsonDecode(res.body);
      if (res.statusCode == 200 && data['success']) {
        _categories.removeWhere((c) => c.id == id);
        notifyListeners();
        return null;
      }
      return data['message'] ?? 'Failed to delete category.';
    } catch (_) {
      return 'Network error.';
    }
  }
}
