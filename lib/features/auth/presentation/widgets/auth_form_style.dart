import 'package:flutter/gestures.dart';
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
        border: _outline(ShopTheme.border),
        enabledBorder: _outline(ShopTheme.border),
        focusedBorder: _outline(ShopTheme.primary, width: 1.5),
        errorBorder: _outline(ShopTheme.danger),
        focusedErrorBorder: _outline(ShopTheme.danger, width: 1.5),
      );

  static OutlineInputBorder _outline(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(ShopTheme.controlRadius),
        borderSide: BorderSide(color: color, width: width),
      );

  static final button = FilledButton.styleFrom(
    backgroundColor: ShopTheme.primary,
    foregroundColor: Colors.white,
    disabledBackgroundColor: ShopTheme.border,
    disabledForegroundColor: ShopTheme.muted,
    minimumSize: const Size.fromHeight(48),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(ShopTheme.controlRadius),
    ),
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

class PasswordVisibilityButton extends StatelessWidget {
  const PasswordVisibilityButton({
    super.key,
    required this.obscured,
    required this.onToggle,
    this.showLabel = 'Hiện mật khẩu',
    this.hideLabel = 'Ẩn mật khẩu',
  });

  final bool obscured;
  final VoidCallback onToggle;
  final String showLabel;
  final String hideLabel;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: obscured ? showLabel : hideLabel,
    onPressed: onToggle,
    icon: Icon(
      obscured ? Icons.visibility_off_outlined : Icons.visibility_outlined,
      size: 20,
      color: ShopTheme.muted,
    ),
  );
}

/// Inline prompt + action link that shares the same typography and baseline.
class AuthFooterLink extends StatefulWidget {
  const AuthFooterLink({
    super.key,
    required this.prompt,
    required this.actionLabel,
    required this.onTap,
  });

  final String prompt;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  State<AuthFooterLink> createState() => _AuthFooterLinkState();
}

class _AuthFooterLinkState extends State<AuthFooterLink> {
  late final TapGestureRecognizer _recognizer = TapGestureRecognizer()
    ..onTap = () => widget.onTap();

  @override
  void dispose() {
    _recognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(text: '${widget.prompt} '),
        TextSpan(
          text: widget.actionLabel,
          style: const TextStyle(
            color: ShopTheme.primary,
            fontWeight: FontWeight.w600,
          ),
          recognizer: _recognizer,
        ),
      ],
    ),
    textAlign: TextAlign.center,
    style: const TextStyle(fontSize: 13, height: 1.5, color: ShopTheme.muted),
  );
}
