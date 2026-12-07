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
