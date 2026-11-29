import 'package:flutter/material.dart';

import '../theme/shop_theme.dart';

/// Displays a network image with consistent loading placeholder and error fallback.
class ShopNetworkImage extends StatelessWidget {
  const ShopNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.semanticLabel,
    this.placeholderColor = ShopTheme.imagePlaceholder,
    this.fallbackIcon = Icons.image_not_supported_outlined,
    this.fallbackIconSize = 32,
    this.fallbackIconColor = ShopTheme.muted,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final String? semanticLabel;
  final Color placeholderColor;
  final IconData fallbackIcon;
  final double fallbackIconSize;
  final Color fallbackIconColor;

  @override
  Widget build(BuildContext context) {
    if (url.trim().isEmpty) {
      return _buildFallback();
    }

    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      semanticLabel: semanticLabel,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return ColoredBox(
          color: placeholderColor,
          child: SizedBox(width: width, height: height),
        );
      },
      errorBuilder: (_, _, _) => _buildFallback(),
    );
  }

  Widget _buildFallback() => ColoredBox(
    color: placeholderColor,
    child: SizedBox(
      width: width,
      height: height,
      child: Center(
        child: Icon(
          fallbackIcon,
          size: fallbackIconSize,
          color: fallbackIconColor,
        ),
      ),
    ),
  );
}
