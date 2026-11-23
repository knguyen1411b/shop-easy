import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:shop_easy/app/app_dependencies.dart';
import 'package:shop_easy/core/widgets/app_notice.dart';

import '../domain/auth_repository.dart';
import 'widgets/auth_form_style.dart';
import 'widgets/auth_page.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late final _termsRecognizer = TapGestureRecognizer()
    ..onTap = () =>
        AppNotice.show(context, const Text('Mở Điều khoản dịch vụ'));
  late final _privacyRecognizer = TapGestureRecognizer()
    ..onTap = () =>
        AppNotice.show(context, const Text('Mở Chính sách bảo mật'));

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreeToTerms = false;
  bool _isLoading = false;

  static const Color _primaryColor = Color(0xFF3755D9);

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister() async {
    if (!_agreeToTerms) {
      AppNotice.show(
        context,
        const Text('Vui lòng đồng ý với Điều khoản dịch vụ để tiếp tục'),
      );
      return;
    }

    if (_isLoading) return;
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      try {
        await AppDependencies.of(context).auth.register(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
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
      setState(() => _isLoading = false);

      AppNotice.show(
        context,
        const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Expanded(child: Text('Đăng ký tài khoản thành công!')),
          ],
        ),
      );

      Navigator.pop(context);
    }
  }

  bool get _canSubmit =>
      !_isLoading &&
      _agreeToTerms &&
      [
        _nameController,
        _emailController,
        _passwordController,
        _confirmPasswordController,
      ].every((controller) => controller.text.trim().isNotEmpty);

  @override
  Widget build(BuildContext context) => AuthPage(
    title: 'Tạo tài khoản',
    description: 'Đăng ký để bắt đầu mua sắm cùng ShopEasy.',
    footer: Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text(
          'Đã có tài khoản?',
          style: TextStyle(fontSize: 12, color: Color(0xFF666666)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Đăng nhập', style: TextStyle(fontSize: 12)),
        ),
      ],
    ),
    child: Form(
      key: _formKey,
      onChanged: () => setState(() {}),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              decoration: AuthFormStyle.input(
                'Họ và tên',
                Icons.person_outline,
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Vui lòng nhập họ và tên'
                  : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: AuthFormStyle.input('Email', Icons.email_outlined),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập email';
                }
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                    .hasMatch(value.trim())) {
                  return 'Email không hợp lệ';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              decoration: AuthFormStyle.input(
                'Mật khẩu (tối thiểu 6 ký tự)',
                Icons.lock_outline,
                suffix: IconButton(
                  tooltip: _obscurePassword ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 19,
                    color: const Color(0xFF858585),
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng nhập mật khẩu';
                }
                if (value.length < 6) return 'Mật khẩu phải từ 6 ký tự trở lên';
                return null;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmPassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) {
                if (_canSubmit) _handleRegister();
              },
              decoration: AuthFormStyle.input(
                'Xác nhận mật khẩu',
                Icons.lock_outline,
                suffix: IconButton(
                  tooltip: _obscureConfirmPassword
                      ? 'Hiện xác nhận mật khẩu'
                      : 'Ẩn xác nhận mật khẩu',
                  onPressed: () => setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword,
                  ),
                  icon: Icon(
                    _obscureConfirmPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 19,
                    color: const Color(0xFF858585),
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng xác nhận lại mật khẩu';
                }
                if (value != _passwordController.text) {
                  return 'Mật khẩu xác nhận không trùng khớp';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 32,
                  height: 48,
                  child: Checkbox(
                    value: _agreeToTerms,
                    activeColor: _primaryColor,
                    semanticLabel: 'Đồng ý điều khoản',
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2),
                    ),
                    onChanged: (value) =>
                        setState(() => _agreeToTerms = value ?? false),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(text: 'Tôi đồng ý với '),
                          TextSpan(
                            text: 'Điều khoản dịch vụ',
                            style: const TextStyle(color: _primaryColor),
                            recognizer: _termsRecognizer,
                          ),
                          const TextSpan(text: ' và '),
                          TextSpan(
                            text: 'Chính sách bảo mật',
                            style: const TextStyle(color: _primaryColor),
                            recognizer: _privacyRecognizer,
                          ),
                        ],
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AuthSubmitButton(
              label: 'Đăng ký',
              isLoading: _isLoading,
              onPressed: _canSubmit ? _handleRegister : null,
            ),
          ],
        ),
      ),
    ),
  );
}
