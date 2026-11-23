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

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawPrice = (json['price'] as num?)?.toDouble() ?? 0.0;
    // Quy đổi USD sang VND (tỉ giá ~25.000đ) theo chuẩn VND của ShopEasy
    final vndPrice = (rawPrice * 25000).round();

    final discountPercent =
        (json['discountPercentage'] as num?)?.toDouble() ?? 0.0;
    final originalVndPrice = discountPercent > 0
        ? (vndPrice / (1 - (discountPercent / 100))).round()
        : vndPrice;

    final thumbnail = json['thumbnail']?.toString() ?? '';
    final rawImages = json['images'] as List?;
    final images = rawImages != null
        ? rawImages.map((e) => e.toString()).toList()
        : <String>[];

    final imageUrl = thumbnail.isNotEmpty
        ? thumbnail
        : (images.isNotEmpty ? images.first : '');

    final imageUrls = images.isNotEmpty
        ? images
        : (imageUrl.isNotEmpty ? [imageUrl] : <String>[]);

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
