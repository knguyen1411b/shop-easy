import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.imageUrl,
    required this.imageUrls,
    required this.price,
    required this.originalPrice,
    required this.rating,
    required this.reviewCount,
  });

  static const _usdToVndRate = 25000;

  final String id;
  final String name;
  final String category;
  final String description;
  final String imageUrl;
  final List<String> imageUrls;
  final int price;
  final int originalPrice;
  final int reviewCount;
  final double rating;

  int get discountPercent => (originalPrice > price && originalPrice > 0)
      ? ((originalPrice - price) / originalPrice * 100).round()
      : 0;

  factory Product.fromJson(Map<String, dynamic> json) {
    final vndPrice =
        (((json['price'] as num?)?.toDouble() ?? 0) * _usdToVndRate).round();
    final discount = (json['discountPercentage'] as num?)?.toDouble() ?? 0;
    final originalVndPrice = (discount > 0 && discount < 100)
        ? (vndPrice / (1 - discount / 100)).round()
        : vndPrice;

    final thumbnail = json['thumbnail']?.toString() ?? '';
    final images = (json['images'] as List? ?? const [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();
    final imageUrl = thumbnail.isNotEmpty
        ? thumbnail
        : (images.isNotEmpty ? images.first : '');
    final imageUrls = List<String>.unmodifiable(
      images.isNotEmpty
          ? images
          : (imageUrl.isNotEmpty ? [imageUrl] : const []),
    );
    final reviews = json['reviews'] as List?;

    return Product(
      id: json['id']?.toString() ?? '',
      name: json['title']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      imageUrl: imageUrl,
      imageUrls: imageUrls,
      price: vndPrice,
      originalPrice: originalVndPrice,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (reviews != null && reviews.isNotEmpty)
          ? reviews.length
          : ((json['stock'] as num?)?.toInt() ?? 12),
    );
  }
}

class ProductPage {
  const ProductPage({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<Product> products;
  final int total;
  final int skip;
  final int limit;

  bool get hasMore => (skip + products.length) < total;
}

abstract interface class ProductRepository {
  Future<ProductPage> fetchProducts({
    int limit = 12,
    int skip = 0,
    String? query,
    String? category,
  });

  Future<Product> fetchProductById(String id);

  Future<List<String>> fetchCategories();
}

class ApiProductRepository implements ProductRepository {
  ApiProductRepository(this._dio);

  static const allCategory = 'Tất cả';
  final Dio _dio;

  @override
  Future<ProductPage> fetchProducts({
    int limit = 12,
    int skip = 0,
    String? query,
    String? category,
  }) async {
    try {
      final q = query?.trim() ?? '';
      final params = <String, dynamic>{'limit': limit, 'skip': skip};
      final String endpoint;

      if (q.isNotEmpty) {
        endpoint = '/products/search';
        params['q'] = q;
      } else if (category != null &&
          category.isNotEmpty &&
          category != allCategory) {
        endpoint = '/products/category/${Uri.encodeComponent(category)}';
      } else {
        endpoint = '/products';
      }

      final res = await _dio.get<Map<String, dynamic>>(
        endpoint,
        queryParameters: params,
      );
      final data = res.data;
      if (data == null) {
        return ProductPage(
          products: const [],
          total: 0,
          skip: skip,
          limit: limit,
        );
      }

      final products = (data['products'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList();

      return ProductPage(
        products: products,
        total: (data['total'] as num?)?.toInt() ?? products.length,
        skip: (data['skip'] as num?)?.toInt() ?? skip,
        limit: (data['limit'] as num?)?.toInt() ?? limit,
      );
    } on DioException catch (error) {
      throw Exception(
        _message(error, 'Không thể tải danh sách sản phẩm từ máy chủ.'),
      );
    } catch (error) {
      throw Exception('Lỗi khi tải sản phẩm: $error');
    }
  }

  @override
  Future<Product> fetchProductById(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/products/${Uri.encodeComponent(id)}',
      );
      if (res.data == null) throw Exception('Không tìm thấy sản phẩm.');
      return Product.fromJson(res.data!);
    } on DioException catch (error) {
      throw Exception(_message(error, 'Không thể tải thông tin sản phẩm.'));
    }
  }

  @override
  Future<List<String>> fetchCategories() async {
    try {
      final res = await _dio.get<dynamic>('/products/category-list');
      if (res.data is List) {
        return [
          allCategory,
          ...(res.data as List).map((entry) => entry.toString()),
        ];
      }
    } catch (_) {}
    return const [allCategory];
  }

  String _message(DioException error, String fallback) {
    final body = error.response?.data;
    return (body is Map && body['message'] != null)
        ? body['message'].toString()
        : fallback;
  }
}

class CatalogController extends ChangeNotifier {
  CatalogController(this._repository);

  static const allCategory = ApiProductRepository.allCategory;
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
    if (!_favorites.add(id)) _favorites.remove(id);
    notifyListeners();
  }

  Future<void> load({bool refreshCategories = true}) async {
    final id = ++_requestId;
    isLoading = true;
    isLoadingMore = false;
    error = null;
    _skip = 0;
    notifyListeners();

    try {
      if (refreshCategories) {
        final fetched = await _repository.fetchCategories();
        if (_isStale(id)) return;
        _categories = fetched;
      }

      final page = await _repository.fetchProducts(
        limit: _pageSize,
        skip: 0,
        query: _currentQuery,
        category: _currentCategory,
      );
      if (_isStale(id)) return;

      _products = List.of(page.products);
      _total = page.total;
      _skip = page.products.length;
      _hasMore = page.products.isNotEmpty && _products.length < _total;
    } catch (_) {
      if (_isStale(id)) return;
      error = 'Không thể tải danh sách sản phẩm. Vui lòng thử lại.';
    } finally {
      if (!_isStale(id)) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadMore() async {
    if (isLoading || isLoadingMore || !_hasMore) return;
    final id = _requestId;
    isLoadingMore = true;
    notifyListeners();

    try {
      final page = await _repository.fetchProducts(
        limit: _pageSize,
        skip: _skip,
        query: _currentQuery,
        category: _currentCategory,
      );
      if (_isStale(id)) return;

      _products.addAll(page.products);
      _skip += page.products.length;
      _total = page.total;
      _hasMore = page.products.isNotEmpty && _products.length < _total;
    } catch (_) {
      // Giữ nguyên danh sách hiện có khi tải thêm thất bại.
    } finally {
      if (!_isStale(id)) {
        isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  void search(String query) {
    final normalized = query.trim();
    if (_currentQuery == normalized) return;
    _currentQuery = normalized;
    if (normalized.isNotEmpty) _currentCategory = allCategory;
    load(refreshCategories: false);
  }

  void selectCategory(String category) {
    if (_currentCategory == category && _currentQuery.isEmpty) return;
    _currentCategory = category;
    _currentQuery = '';
    load(refreshCategories: false);
  }

  bool _isStale(int id) => _disposed || id != _requestId;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
