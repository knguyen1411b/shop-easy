import 'package:flutter/material.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';

abstract final class AuthFormStyle {
  static InputDecoration input(String hint, IconData icon, {Widget? suffix}) =>
      InputDecoration(
        labelText: hint,
        labelStyle: const TextStyle(fontSize: 14, color: ShopTheme.muted),
        prefixIcon: Icon(icon, size: 20, color: ShopTheme.muted),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ShopTheme.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ShopTheme.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ShopTheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ShopTheme.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ShopTheme.danger),
        ),
      );
  static final button = FilledButton.styleFrom(
    backgroundColor: ShopTheme.primary,
    foregroundColor: Colors.white,
    disabledBackgroundColor: ShopTheme.border,
    disabledForegroundColor: ShopTheme.muted,
    minimumSize: const Size.fromHeight(48),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
  );
}

class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });
  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: isLoading ? null : onPressed,
    style: AuthFormStyle.button,
    child: isLoading
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: ShopTheme.primary,
            ),
          )
        : Text(label),
  );
}
