import 'package:flutter/material.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/shop_easy_logo.dart';
import 'package:shop_easy/core/widgets/shop_network_image.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({
    super.key,
    required this.title,
    required this.description,
    required this.child,
    required this.footer,
    this.showBack = true,
  });

  final String title;
  final String description;
  final Widget child;
  final Widget footer;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= 960;
    final form = Container(
      padding: EdgeInsets.all(desktop ? 36 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: ShopTheme.surfaceShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!desktop) ...[
            const Align(alignment: Alignment.centerLeft, child: ShopEasyLogo()),
            const SizedBox(height: 28),
          ],
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              description,
              style: const TextStyle(color: ShopTheme.muted, height: 1.7),
            ),
          ],
          const SizedBox(height: 32),
          child,
          const SizedBox(height: 28),
          const Divider(height: 1),
          const SizedBox(height: 16),
          footer,
        ],
      ),
    );

    return Scaffold(
      backgroundColor: ShopTheme.background,
      appBar: showBack
          ? AppBar(
              backgroundColor: ShopTheme.background,
              leading: IconButton(
                tooltip: 'Quay lại',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
              ),
            )
          : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.symmetric(
              horizontal: desktop ? 40 : 16,
              vertical: desktop ? 32 : 24,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: desktop ? 1120 : 480),
              child: desktop
                  ? Row(
                      children: [
                        const Expanded(child: _AuthBrandPanel()),
                        const SizedBox(width: 48),
                        Expanded(child: form),
                      ],
                    )
                  : form,
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthBrandPanel extends StatelessWidget {
  const _AuthBrandPanel();

  static const _heroImageUrl =
      'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800&q=85&fit=crop';

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(36),
    decoration: BoxDecoration(
      color: ShopTheme.navy,
      borderRadius: BorderRadius.circular(28),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ShopEasyLogo(light: true),
        const SizedBox(height: 48),
        const Text(
          'Điện tử.\nThời trang.\nPhụ kiện.',
          style: TextStyle(
            fontSize: 36,
            height: 1.35,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 32),
        ClipRRect(
          borderRadius: BorderRadius.circular(ShopTheme.radius),
          child: const AspectRatio(
            aspectRatio: 1.35,
            child: ShopNetworkImage(
              url: _heroImageUrl,
              semanticLabel: 'Tai nghe trong danh mục ShopEasy',
              placeholderColor: ShopTheme.softBlue,
              fallbackIcon: Icons.headphones_outlined,
              fallbackIconSize: 80,
              fallbackIconColor: ShopTheme.primary,
            ),
          ),
        ),
      ],
    ),
  );
}
