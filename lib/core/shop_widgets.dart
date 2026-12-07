import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'shop_theme.dart';

/// Card nền trắng bo góc theo phong cách Soft Premium.
class ShopSurface extends StatelessWidget {
  const ShopSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.color = ShopTheme.surface,
    this.borderColor = ShopTheme.border,
    this.borderWidth = ShopTheme.surfaceBorderWidth,
    this.radius = ShopTheme.radius,
    this.shadow = ShopTheme.surfaceShadow,
  });

  final Widget child;
  final Color color;
  final Color borderColor;
  final double borderWidth;
  final double radius;
  final List<BoxShadow>? shadow;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: ShopTheme.surfaceDecoration(
      color: color,
      radius: radius,
      borderColor: borderColor,
      borderWidth: borderWidth,
      shadow: shadow,
    ),
    child: child,
  );
}

/// Tiêu đề trang kèm mô tả phụ và nút hành động (nếu có).
class PageHeading extends StatelessWidget {
  const PageHeading({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
  });

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(
                  subtitle!,
                  style: const TextStyle(color: ShopTheme.muted, height: 1.5),
                ),
              ],
            ],
          ),
        ),
        if (action != null) ...[const SizedBox(width: 12), action!],
      ],
    ),
  );
}

/// Giới hạn chiều rộng nội dung để dễ đọc trên màn hình lớn.
class PageWidth extends StatelessWidget {
  const PageWidth({super.key, required this.child, this.maxWidth = 760});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

/// Logo chữ + biểu tượng túi của ShopEasy.
class ShopEasyLogo extends StatelessWidget {
  const ShopEasyLogo({super.key, this.light = false});

  final bool light;

  @override
  Widget build(BuildContext context) {
    final color = light ? ShopTheme.onPrimary : ShopTheme.primary;
    return Semantics(
      label: 'ShopEasy',
      image: true,
      child: ExcludeSemantics(
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shopping_bag_outlined, size: 44, color: color),
              const SizedBox(width: 8),
              Text(
                'ShopEasy',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Snackbar nổi tự ẩn, không đẩy bố cục trang.
abstract final class AppNotice {
  static void show(BuildContext context, Widget content) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..clearSnackBars()
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: content,
          behavior: SnackBarBehavior.floating,
          width: math.min(520.0, MediaQuery.sizeOf(context).width - 32),
          duration: const Duration(seconds: 3),
          persist: false,
          backgroundColor: ShopTheme.ink,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          action: SnackBarAction(
            label: 'Đóng',
            textColor: Colors.white,
            onPressed: messenger.hideCurrentSnackBar,
          ),
        ),
      );
  }

  static void message(BuildContext context, String text) =>
      show(context, Text(text));

  static void success(BuildContext context, String text) => show(
    context,
    Row(
      children: [
        const Icon(Icons.check_circle, color: Colors.white, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    ),
  );
}

/// Ảnh mạng có sẵn khung chờ tải và icon dự phòng khi lỗi.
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
    if (url.trim().isEmpty) return _fallback();
    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      semanticLabel: semanticLabel,
      loadingBuilder: (_, child, progress) => progress == null
          ? child
          : ColoredBox(
              color: placeholderColor,
              child: SizedBox(width: width, height: height),
            ),
      errorBuilder: (_, _, _) => _fallback(),
    );
  }

  Widget _fallback() => ColoredBox(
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

/// Hiển thị trạng thái rỗng hoặc lỗi kèm nút hành động.
class ShopStateView extends StatelessWidget {
  const ShopStateView({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.iconSize = 44,
    this.padding = const EdgeInsets.all(24),
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double iconSize;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: ShopTheme.muted),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: ShopTheme.muted, height: 1.5),
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 20),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    ),
  );
}

/// Ảnh đại diện tròn tự động rơi về chữ cái đầu khi thiếu hoặc lỗi ảnh.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    this.imageUrl = '',
    this.radius = 24,
    this.backgroundColor = ShopTheme.primary,
    this.foregroundColor = ShopTheme.onPrimary,
  });

  final String initials;
  final String imageUrl;
  final double radius;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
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
        dimension: radius * 2,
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
