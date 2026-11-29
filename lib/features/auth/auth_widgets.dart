import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../app/shop_app.dart';
import '../../core/shop_theme.dart';
import '../../core/shop_widgets.dart';
import 'login_screen.dart';

/// Khung trang dùng chung cho Đăng nhập, Đăng ký và Quên mật khẩu.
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
              url: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800&q=85&fit=crop',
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

abstract final class AuthFormStyle {
  static InputDecoration input(String label, IconData icon, {Widget? suffix}) =>
      InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 14, color: ShopTheme.muted),
        prefixIcon: Icon(icon, size: 20, color: ShopTheme.muted),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: ShopTheme.inputBorder(ShopTheme.border),
        enabledBorder: ShopTheme.inputBorder(ShopTheme.border),
        focusedBorder: ShopTheme.inputBorder(ShopTheme.primary, width: 1.5),
        errorBorder: ShopTheme.inputBorder(ShopTheme.danger),
        focusedErrorBorder: ShopTheme.inputBorder(ShopTheme.danger, width: 1.5),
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
    style: FilledButton.styleFrom(
      backgroundColor: ShopTheme.primary,
      foregroundColor: Colors.white,
      disabledBackgroundColor: ShopTheme.border,
      disabledForegroundColor: ShopTheme.muted,
      minimumSize: const Size.fromHeight(48),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ShopTheme.controlRadius),
      ),
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    ),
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
  late final _recognizer = TapGestureRecognizer()..onTap = () => widget.onTap();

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

enum SocialBrand { facebook, google }

/// Biểu tượng đơn sắc Google / Facebook từ Simple Icons (CC0).
class SocialBrandIcon extends StatelessWidget {
  const SocialBrandIcon({super.key, required this.brand});

  final SocialBrand brand;

  @override
  Widget build(BuildContext context) => Semantics(
    label: brand == SocialBrand.facebook ? 'Facebook' : 'Google',
    image: true,
    child: SizedBox.square(
      dimension: 22,
      child: CustomPaint(painter: _BrandPainter(brand)),
    ),
  );
}

class _BrandPainter extends CustomPainter {
  const _BrandPainter(this.brand);
  final SocialBrand brand;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 24, size.height / 24)
      ..drawPath(
        brand == SocialBrand.facebook ? _facebook : _google,
        Paint()..color = ShopTheme.ink,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_BrandPainter oldDelegate) => brand != oldDelegate.brand;

  static final _facebook = Path()
    ..moveTo(9.101, 23.691)
    ..lineTo(9.101, 15.711)
    ..lineTo(6.627, 15.711)
    ..lineTo(6.627, 12.044)
    ..lineTo(9.101, 12.044)
    ..lineTo(9.101, 10.464)
    ..cubicTo(9.101, 6.379, 10.949, 4.486, 14.959, 4.486)
    ..cubicTo(15.36, 4.486, 15.914, 4.528, 16.427, 4.589)
    ..arcToPoint(
      const Offset(17.568, 4.784),
      radius: const Radius.elliptical(8.68, 8.68),
      clockwise: true,
    )
    ..lineTo(17.568, 8.109)
    ..arcToPoint(
      const Offset(16.915, 8.073),
      radius: const Radius.elliptical(8.623, 8.623),
      clockwise: false,
    )
    ..arcToPoint(
      const Offset(16.182, 8.064),
      radius: const Radius.elliptical(26.805, 26.805),
      clockwise: false,
    )
    ..cubicTo(15.475, 8.064, 14.923, 8.16, 14.507, 8.373)
    ..arcToPoint(
      const Offset(13.828, 8.995),
      radius: const Radius.elliptical(1.686, 1.686),
      clockwise: false,
    )
    ..cubicTo(13.57, 9.415, 13.454, 9.99, 13.454, 10.747)
    ..lineTo(13.454, 12.044)
    ..lineTo(17.373, 12.044)
    ..lineTo(16.987, 14.147)
    ..lineTo(16.7, 15.711)
    ..lineTo(13.454, 15.711)
    ..lineTo(13.454, 23.956)
    ..cubicTo(19.396, 23.238, 24.0, 18.179, 24.0, 12.044)
    ..cubicTo(24.0, 5.417, 18.627, 0.044, 12.0, 0.044)
    ..cubicTo(5.373, 0.044, 0.0, 5.417, 0.0, 12.044)
    ..cubicTo(0.0, 17.672, 3.874, 22.394, 9.101, 23.691)
    ..close();

  static final _google = Path()
    ..moveTo(12.48, 10.92)
    ..lineTo(12.48, 14.2)
    ..lineTo(20.32, 14.2)
    ..cubicTo(20.08, 16.04, 19.467, 17.387, 18.533, 18.333)
    ..cubicTo(17.386, 19.48, 15.6, 20.733, 12.48, 20.733)
    ..cubicTo(7.653, 20.733, 3.88, 16.84, 3.88, 12.013)
    ..cubicTo(3.88, 7.186, 7.653, 3.293, 12.48, 3.293)
    ..cubicTo(15.08, 3.293, 16.987, 4.32, 18.387, 5.64)
    ..lineTo(20.694, 3.333)
    ..cubicTo(18.747, 1.44, 16.133, 0.0, 12.48, 0.0)
    ..cubicTo(5.867, 0.0, 0.307, 5.387, 0.307, 12.0)
    ..cubicTo(0.307, 18.613, 5.867, 24.0, 12.48, 24.0)
    ..cubicTo(16.053, 24.0, 18.747, 22.827, 20.853, 20.64)
    ..cubicTo(23.013, 18.48, 23.693, 15.427, 23.693, 12.973)
    ..cubicTo(23.693, 12.213, 23.64, 11.506, 23.52, 10.92)
    ..lineTo(12.48, 10.92)
    ..close();
}

/// Xác nhận và thực hiện đăng xuất dùng chung cho Hồ sơ & Cài đặt.
Future<void> confirmAndSignOut(BuildContext context) async {
  final confirmed =
      await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(Icons.logout, color: ShopTheme.danger),
          title: const Text('Xác nhận đăng xuất'),
          content: const Text(
            'Bạn có chắc chắn muốn đăng xuất khỏi tài khoản trên thiết bị này?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: ShopTheme.danger),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Đăng xuất'),
            ),
          ],
        ),
      ) ??
      false;

  if (!confirmed || !context.mounted) return;

  try {
    await AppDependencies.of(context).auth.signOut();
  } catch (_) {
    if (context.mounted) {
      AppNotice.message(context, 'Không thể đăng xuất. Vui lòng thử lại.');
    }
    return;
  }

  if (!context.mounted) return;
  Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    (_) => false,
  );
}
