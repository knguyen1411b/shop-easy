import 'package:flutter/material.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/shop_network_image.dart';

class CatalogIntro extends StatelessWidget {
  const CatalogIntro({super.key, this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final small = constraints.maxWidth < 600;
      return Container(
        padding: EdgeInsets.all(small ? 16 : 28),
        decoration: BoxDecoration(
          color: ShopTheme.softBlue,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Khám phá điều bạn thích.',
                    style: TextStyle(
                      fontSize: small ? 21 : 32,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      color: ShopTheme.navy,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Điện tử, thời trang và phụ kiện',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.7,
                      color: ShopTheme.muted,
                    ),
                  ),
                ],
              ),
            ),
            if (imageUrl != null && imageUrl!.isNotEmpty) ...[
              SizedBox(width: small ? 16 : 36),
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: ShopNetworkImage(
                  url: imageUrl!,
                  width: small ? 92 : 200,
                  height: small ? 108 : 164,
                  semanticLabel: 'Sản phẩm ShopEasy',
                  placeholderColor: ShopTheme.background,
                ),
              ),
            ],
          ],
        ),
      );
    },
  );
}
