import 'package:flutter/material.dart';

import '../theme/shop_theme.dart';

/// Circular user avatar that safely falls back to initials when the image is missing or fails to load.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    this.imageUrl = '',
    this.radius = 24,
    this.backgroundColor = ShopTheme.primary,
    this.foregroundColor = Colors.white,
  });

  final String initials;
  final String imageUrl;
  final double radius;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final diameter = radius * 2;
    final fallback = ColoredBox(
      color: backgroundColor,
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            fontSize: radius * 0.65,
            fontWeight: FontWeight.w600,
            color: foregroundColor,
          ),
        ),
      ),
    );

    return ClipOval(
      child: SizedBox.square(
        dimension: diameter,
        child: imageUrl.trim().isEmpty
            ? fallback
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}
