import 'package:flutter/foundation.dart';

import '../domain/product.dart';
import '../domain/product_repository.dart';

class CatalogController extends ChangeNotifier {
  CatalogController(this._repository);

  final ProductRepository _repository;

  List<Product> _products = [];
  List<String> _categories = ['Tất cả'];
  final Set<String> _favorites = {};

  bool _disposed = false;
  bool isLoading = false;
  bool isLoadingMore = false;
  String? error;

  int _total = 0;
  int _skip = 0;
  final int _limit = 12;
  String _currentQuery = '';
  String _currentCategory = 'Tất cả';

  List<Product> get products => List.unmodifiable(_products);
  List<String> get categories => List.unmodifiable(_categories);
  int get total => _total;
  bool get hasMore => _products.length < _total;
  String get currentCategory => _currentCategory;
  String get currentQuery => _currentQuery;

  bool isFavorite(String id) => _favorites.contains(id);

  void toggleFavorite(String id) {
    if (!_favorites.add(id)) {
      _favorites.remove(id);
    }
    notifyListeners();
  }

  Future<void> load({bool refreshCategories = true}) async {
    if (isLoading) return;
    isLoading = true;
    error = null;
    _skip = 0;
    notifyListeners();

    try {
      if (refreshCategories) {
        final fetchedCategories = await _repository.fetchCategories();
        if (_disposed) return;
        _categories = fetchedCategories;
      }

      final page = await _repository.fetchProducts(
        limit: _limit,
        skip: 0,
        query: _currentQuery,
        category: _currentCategory,
      );

      if (_disposed) return;
      _products = List.of(page.products);
      _total = page.total;
      _skip = page.products.length;
    } catch (e) {
      if (_disposed) return;
      error = 'Không thể tải danh sách sản phẩm. Vui lòng thử lại.';
    } finally {
      if (!_disposed) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadMore() async {
    if (isLoading || isLoadingMore || !hasMore) return;
    isLoadingMore = true;
    notifyListeners();

    try {
      final page = await _repository.fetchProducts(
        limit: _limit,
        skip: _skip,
        query: _currentQuery,
        category: _currentCategory,
      );

      if (_disposed) return;
      _products.addAll(page.products);
      _skip += page.products.length;
      _total = page.total;
    } catch (_) {
      // Giữ danh sách hiện có khi tải thêm thất bại
    } finally {
      if (!_disposed) {
        isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  void search(String query) {
    if (_currentQuery == query.trim()) return;
    _currentQuery = query.trim();
    load(refreshCategories: false);
  }

  void selectCategory(String category) {
    if (_currentCategory == category) return;
    _currentCategory = category;
    load(refreshCategories: false);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
