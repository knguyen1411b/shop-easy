import 'package:dio/dio.dart';

import '../domain/product.dart';
import '../domain/product_page.dart';
import '../domain/product_repository.dart';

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
      final trimmedQuery = query?.trim() ?? '';
      final queryParameters = <String, dynamic>{'limit': limit, 'skip': skip};

      final String endpoint;
      if (trimmedQuery.isNotEmpty) {
        endpoint = '/products/search';
        queryParameters['q'] = trimmedQuery;
      } else if (category != null &&
          category.isNotEmpty &&
          category != allCategory) {
        endpoint = '/products/category/${Uri.encodeComponent(category)}';
      } else {
        endpoint = '/products';
      }

      final res = await _dio.get<Map<String, dynamic>>(
        endpoint,
        queryParameters: queryParameters,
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

      final rawList = data['products'] as List? ?? const [];
      final products = rawList
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList();

      final total = (data['total'] as num?)?.toInt() ?? products.length;
      final actualSkip = (data['skip'] as num?)?.toInt() ?? skip;
      final actualLimit = (data['limit'] as num?)?.toInt() ?? limit;

      return ProductPage(
        products: products,
        total: total,
        skip: actualSkip,
        limit: actualLimit,
      );
    } on DioException catch (error) {
      throw Exception(
        _extractMessage(error, 'Không thể tải danh sách sản phẩm từ máy chủ.'),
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
      final data = res.data;
      if (data == null) {
        throw Exception('Không tìm thấy sản phẩm.');
      }
      return Product.fromJson(data);
    } on DioException catch (error) {
      throw Exception(
        _extractMessage(error, 'Không thể tải thông tin sản phẩm.'),
      );
    }
  }

  @override
  Future<List<String>> fetchCategories() async {
    try {
      final res = await _dio.get<dynamic>('/products/category-list');
      final data = res.data;
      if (data is List) {
        final categories = data.map((entry) => entry.toString()).toList();
        return [allCategory, ...categories];
      }
      return const [allCategory];
    } catch (_) {
      return const [allCategory];
    }
  }

  String _extractMessage(DioException error, String fallback) {
    final body = error.response?.data;
    if (body is Map && body['message'] != null) {
      return body['message'].toString();
    }
    return fallback;
  }
}
