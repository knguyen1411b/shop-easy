import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/shop_theme.dart';

/// Brief feedback above bottom navigation, without changing the page body.
abstract final class AppNotice {
  static void show(BuildContext context, Widget content) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: content,
        behavior: SnackBarBehavior.floating,
        width: math.min(520.0, MediaQuery.sizeOf(context).width - 32),
        duration: const Duration(seconds: 3),
        persist: false,
        backgroundColor: ShopTheme.ink,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        action: SnackBarAction(
          label: 'Đóng',
          textColor: Colors.white,
          onPressed: messenger.hideCurrentSnackBar,
        ),
      ),
    );
  }

  static void message(BuildContext context, String text) {
    show(context, Text(text));
  }

  static void success(BuildContext context, String text) {
    show(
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
}
