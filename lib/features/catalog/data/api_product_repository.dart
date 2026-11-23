import 'package:dio/dio.dart';

import '../domain/product.dart';
import '../domain/product_page.dart';
import '../domain/product_repository.dart';

class ApiProductRepository implements ProductRepository {
  ApiProductRepository(this._dio);

  final Dio _dio;

  @override
  Future<ProductPage> fetchProducts({
    int limit = 12,
    int skip = 0,
    String? query,
    String? category,
  }) async {
    try {
      String endpoint;
      final queryParameters = <String, dynamic>{'limit': limit, 'skip': skip};

      if (query != null && query.trim().isNotEmpty) {
        endpoint = '/products/search';
        queryParameters['q'] = query.trim();
      } else if (category != null &&
          category.isNotEmpty &&
          category != 'Tất cả') {
        endpoint = '/products/category/$category';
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

      final rawList = data['products'] as List? ?? [];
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
    } on DioException catch (dioErr) {
      throw Exception(
        dioErr.response?.data?['message']?.toString() ??
            'Không thể tải danh sách sản phẩm từ máy chủ.',
      );
    } catch (e) {
      throw Exception('Lỗi khi tải sản phẩm: $e');
    }
  }

  @override
  Future<Product> fetchProductById(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/products/$id');
      final data = res.data;
      if (data == null) {
        throw Exception('Không tìm thấy sản phẩm.');
      }
      return Product.fromJson(data);
    } on DioException catch (dioErr) {
      throw Exception(
        dioErr.response?.data?['message']?.toString() ??
            'Không thể tải thông tin sản phẩm.',
      );
    }
  }

  @override
  Future<List<String>> fetchCategories() async {
    try {
      final res = await _dio.get('/products/category-list');
      final data = res.data;
      if (data is List) {
        final categories = data.map((e) => e.toString()).toList();
        return ['Tất cả', ...categories];
      }
      return ['Tất cả'];
    } catch (_) {
      return ['Tất cả'];
    }
  }
}
