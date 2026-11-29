import 'package:flutter/material.dart';
import 'package:shop_easy/app/app_dependencies.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/app_notice.dart';

import '../domain/auth_repository.dart';
import '../domain/auth_validators.dart';
import 'widgets/auth_form_style.dart';
import 'widgets/auth_page.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _isSent = false;

  bool get _canSubmit => !_isLoading && _emailController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleResetPassword() async {
    if (_isLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);

    try {
      await AppDependencies.of(context).auth
          .sendPasswordReset(_emailController.text.trim());
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      AppNotice.message(
        context,
        error is AuthFailure
            ? error.message
            : 'Không thể thực hiện. Vui lòng thử lại.',
      );
      return;
    }

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _isSent = true;
    });
  }

  @override
  Widget build(BuildContext context) => AuthPage(
    title: _isSent ? 'Kiểm tra hộp thư' : 'Quên mật khẩu?',
    description: _isSent
        ? 'Yêu cầu khôi phục mật khẩu đã được gửi.'
        : 'Nhập email đã đăng ký để nhận hướng dẫn đặt lại mật khẩu.',
    footer: AuthFooterLink(
      prompt: 'Đã nhớ mật khẩu?',
      actionLabel: 'Đăng nhập',
      onTap: () => Navigator.pop(context),
    ),
    child: _isSent
        ? _ResetSuccessView(
            email: _emailController.text.trim(),
            onResend: () => setState(() => _isSent = false),
          )
        : Form(
            key: _formKey,
            onChanged: () => setState(() {}),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.email],
                  onFieldSubmitted: (_) {
                    if (_canSubmit) _handleResetPassword();
                  },
                  decoration: AuthFormStyle.input(
                    'Email đã đăng ký',
                    Icons.email_outlined,
                  ),
                  validator: AuthValidators.email,
                ),
                const SizedBox(height: 24),
                AuthSubmitButton(
                  label: 'Gửi hướng dẫn',
                  isLoading: _isLoading,
                  onPressed: _canSubmit ? _handleResetPassword : null,
                ),
              ],
            ),
          ),
  );
}

class _ResetSuccessView extends StatelessWidget {
  const _ResetSuccessView({required this.email, required this.onResend});

  final String email;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Icon(
        Icons.mark_email_read_outlined,
        color: ShopTheme.primary,
        size: 48,
      ),
      const SizedBox(height: 20),
      const Text(
        'Hướng dẫn khôi phục được gửi đến:',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: ShopTheme.muted),
      ),
      const SizedBox(height: 8),
      Text(
        email,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 15,
          height: 1.5,
          fontWeight: FontWeight.w600,
          color: ShopTheme.primary,
        ),
      ),
      const SizedBox(height: 12),
      const Text(
        'Vui lòng kiểm tra hộp thư đến hoặc thư mục Spam.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, height: 1.6, color: ShopTheme.muted),
      ),
      const SizedBox(height: 24),
      TextButton(
        onPressed: onResend,
        child: const Text('Chưa nhận được email? Gửi lại'),
      ),
    ],
  );
}
