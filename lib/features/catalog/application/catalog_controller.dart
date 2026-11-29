import 'package:flutter/foundation.dart';

import '../domain/product.dart';
import '../domain/product_repository.dart';

class CatalogController extends ChangeNotifier {
  CatalogController(this._repository);

  static const allCategory = 'Tất cả';
  static const _pageSize = 12;

  final ProductRepository _repository;

  List<Product> _products = [];
  List<String> _categories = const [allCategory];
  final Set<String> _favorites = {};

  bool _disposed = false;
  bool isLoading = false;
  bool isLoadingMore = false;
  String? error;

  int _requestId = 0;
  int _total = 0;
  int _skip = 0;
  bool _hasMore = false;
  String _currentQuery = '';
  String _currentCategory = allCategory;

  List<Product> get products => List.unmodifiable(_products);
  List<String> get categories => List.unmodifiable(_categories);
  int get total => _total;
  bool get hasMore => _hasMore;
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
    final requestId = ++_requestId;
    isLoading = true;
    isLoadingMore = false;
    error = null;
    _skip = 0;
    notifyListeners();

    try {
      if (refreshCategories) {
        final fetchedCategories = await _repository.fetchCategories();
        if (_isStale(requestId)) return;
        _categories = fetchedCategories;
      }

      final page = await _repository.fetchProducts(
        limit: _pageSize,
        skip: 0,
        query: _currentQuery,
        category: _currentCategory,
      );

      if (_isStale(requestId)) return;
      _products = List.of(page.products);
      _total = page.total;
      _skip = page.products.length;
      _hasMore = page.products.isNotEmpty && _products.length < _total;
    } catch (_) {
      if (_isStale(requestId)) return;
      error = 'Không thể tải danh sách sản phẩm. Vui lòng thử lại.';
    } finally {
      if (!_isStale(requestId)) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadMore() async {
    if (isLoading || isLoadingMore || !_hasMore) return;
    final requestId = _requestId;
    isLoadingMore = true;
    notifyListeners();

    try {
      final page = await _repository.fetchProducts(
        limit: _pageSize,
        skip: _skip,
        query: _currentQuery,
        category: _currentCategory,
      );

      if (_isStale(requestId)) return;
      _products.addAll(page.products);
      _skip += page.products.length;
      _total = page.total;
      _hasMore = page.products.isNotEmpty && _products.length < _total;
    } catch (_) {
      // Giữ danh sách hiện có khi tải thêm thất bại.
    } finally {
      if (!_isStale(requestId)) {
        isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  void search(String query) {
    final normalized = query.trim();
    if (_currentQuery == normalized) return;
    _currentQuery = normalized;
    if (normalized.isNotEmpty) {
      _currentCategory = allCategory;
    }
    load(refreshCategories: false);
  }

  void selectCategory(String category) {
    if (_currentCategory == category && _currentQuery.isEmpty) return;
    _currentCategory = category;
    _currentQuery = '';
    load(refreshCategories: false);
  }

  bool _isStale(int requestId) => _disposed || requestId != _requestId;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
