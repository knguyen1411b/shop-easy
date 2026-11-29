import 'package:flutter/material.dart';

import '../../app/shop_app.dart';
import '../../core/shop_theme.dart';
import '../../core/shop_widgets.dart';
import 'auth_service.dart';
import 'auth_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  bool _isLoading = false;
  bool _isSent = false;

  bool get _canSubmit => !_isLoading && _emailCtrl.text.trim().isNotEmpty;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);

    try {
      await AppDependencies.of(context).auth
          .sendPasswordReset(_emailCtrl.text.trim());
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
        ? Column(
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
                _emailCtrl.text.trim(),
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
                style: TextStyle(
                  fontSize: 13,
                  height: 1.6,
                  color: ShopTheme.muted,
                ),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () => setState(() => _isSent = false),
                child: const Text('Chưa nhận được email? Gửi lại'),
              ),
            ],
          )
        : Form(
            key: _formKey,
            onChanged: () => setState(() {}),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.email],
                  onFieldSubmitted: (_) {
                    if (_canSubmit) _submit();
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
                  onPressed: _canSubmit ? _submit : null,
                ),
              ],
            ),
          ),
  );
}
