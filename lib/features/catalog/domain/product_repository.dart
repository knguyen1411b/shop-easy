import 'product.dart';
import 'product_page.dart';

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
