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

  int get discountPercent {
    if (originalPrice <= price || originalPrice <= 0) return 0;
    return ((originalPrice - price) / originalPrice * 100).round();
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawPrice = (json['price'] as num?)?.toDouble() ?? 0.0;
    final vndPrice = (rawPrice * _usdToVndRate).round();

    final discount = (json['discountPercentage'] as num?)?.toDouble() ?? 0.0;
    final originalVndPrice = (discount > 0 && discount < 100)
        ? (vndPrice / (1 - (discount / 100))).round()
        : vndPrice;

    final thumbnail = json['thumbnail']?.toString() ?? '';
    final rawImages = json['images'] as List?;
    final images = rawImages != null
        ? rawImages
              .map((entry) => entry.toString())
              .where((url) => url.isNotEmpty)
              .toList()
        : <String>[];

    final imageUrl = thumbnail.isNotEmpty
        ? thumbnail
        : (images.isNotEmpty ? images.first : '');

    final imageUrls = images.isNotEmpty
        ? List<String>.unmodifiable(images)
        : List<String>.unmodifiable(
            imageUrl.isNotEmpty ? [imageUrl] : const [],
          );

    final reviews = json['reviews'] as List?;
    final reviewCount = reviews != null && reviews.isNotEmpty
        ? reviews.length
        : ((json['stock'] as num?)?.toInt() ?? 12);

    return Product(
      id: json['id']?.toString() ?? '',
      name: json['title']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      imageUrl: imageUrl,
      imageUrls: imageUrls,
      price: vndPrice,
      originalPrice: originalVndPrice,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: reviewCount,
    );
  }
}
