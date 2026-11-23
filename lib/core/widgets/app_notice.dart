import 'dart:math' as math;

import 'package:flutter/material.dart';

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
        backgroundColor: const Color(0xFF1B294B),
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
}
