import 'package:flutter/material.dart';
import 'package:shop_easy/app/app_dependencies.dart';
import 'package:shop_easy/core/widgets/app_notice.dart';

import '../domain/auth_repository.dart';
import 'widgets/auth_form_style.dart';
import 'widgets/auth_page.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const Color _primaryColor = Color(0xFF3755D9);

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _isSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _handleResetPassword() async {
    if (_isLoading) return;
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      try {
        await AppDependencies.of(context).auth
            .sendPasswordReset(_emailController.text.trim());
      } catch (error) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        AppNotice.show(
          context,
          Text(
            error is AuthFailure
                ? error.message
                : 'Không thể thực hiện. Vui lòng thử lại.',
          ),
        );
        return;
      }

      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isSent = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) => AuthPage(
    title: _isSent ? 'Kiểm tra hộp thư' : 'Quên mật khẩu?',
    description: _isSent
        ? 'Yêu cầu khôi phục mật khẩu đã được gửi.'
        : 'Nhập email đã đăng ký để nhận hướng dẫn đặt lại mật khẩu.',
    footer: Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text(
          'Đã nhớ mật khẩu?',
          style: TextStyle(fontSize: 12, color: Color(0xFF666666)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Đăng nhập', style: TextStyle(fontSize: 12)),
        ),
      ],
    ),
    child: _isSent
        ? _buildSuccessView()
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
                    if (_emailController.text.trim().isNotEmpty) {
                      _handleResetPassword();
                    }
                  },
                  decoration: AuthFormStyle.input(
                    'Email đã đăng ký',
                    Icons.email_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Vui lòng nhập địa chỉ email';
                    }
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                        .hasMatch(value.trim())) {
                      return 'Email không đúng định dạng';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                AuthSubmitButton(
                  label: 'Gửi hướng dẫn',
                  isLoading: _isLoading,
                  onPressed: _emailController.text.trim().isEmpty
                      ? null
                      : _handleResetPassword,
                ),
              ],
            ),
          ),
  );

  Widget _buildSuccessView() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Icon(
        Icons.mark_email_read_outlined,
        color: _primaryColor,
        size: 48,
      ),
      const SizedBox(height: 20),
      const Text(
        'Hướng dẫn khôi phục được gửi đến:',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: Color(0xFF777777)),
      ),
      const SizedBox(height: 8),
      Text(
        _emailController.text.trim(),
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 15,
          height: 1.5,
          fontWeight: FontWeight.w600,
          color: _primaryColor,
        ),
      ),
      const SizedBox(height: 12),
      const Text(
        'Vui lòng kiểm tra hộp thư đến hoặc thư mục Spam.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, height: 1.6, color: Color(0xFF777777)),
      ),
      const SizedBox(height: 24),
      TextButton(
        onPressed: () => setState(() => _isSent = false),
        child: const Text('Chưa nhận được email? Gửi lại'),
      ),
    ],
  );
}
