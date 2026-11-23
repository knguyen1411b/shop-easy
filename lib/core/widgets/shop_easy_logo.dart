import 'package:flutter/material.dart';

import '../theme/shop_theme.dart';

class ShopEasyLogo extends StatelessWidget {
  const ShopEasyLogo({super.key, this.light = false});
  final bool light;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'ShopEasy',
    image: true,
    child: ExcludeSemantics(
      child: SizedBox(
        height: 64,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 44,
              color: light ? Colors.white : ShopTheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              'ShopEasy',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -1,
                color: light ? Colors.white : ShopTheme.primary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
