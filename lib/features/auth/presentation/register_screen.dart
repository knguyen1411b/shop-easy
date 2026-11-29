import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:shop_easy/app/app_dependencies.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/app_notice.dart';

import '../domain/auth_repository.dart';
import '../domain/auth_validators.dart';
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
    ..onTap = () => AppNotice.message(context, 'Mở Điều khoản dịch vụ');
  late final _privacyRecognizer = TapGestureRecognizer()
    ..onTap = () => AppNotice.message(context, 'Mở Chính sách bảo mật');

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreeToTerms = false;
  bool _isLoading = false;

  bool get _canSubmit =>
      !_isLoading &&
      _agreeToTerms &&
      _nameController.text.trim().isNotEmpty &&
      _emailController.text.trim().isNotEmpty &&
      _passwordController.text.isNotEmpty &&
      _confirmPasswordController.text.isNotEmpty;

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

  Future<void> _handleRegister() async {
    if (_isLoading) return;
    if (!_agreeToTerms) {
      AppNotice.message(
        context,
        'Vui lòng đồng ý với Điều khoản dịch vụ để tiếp tục',
      );
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;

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
      AppNotice.message(
        context,
        error is AuthFailure
            ? error.message
            : 'Không thể thực hiện. Vui lòng thử lại.',
      );
      return;
    }

    if (!mounted) return;
    setState(() => _isLoading = false);
    AppNotice.success(context, 'Đăng ký tài khoản thành công!');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => AuthPage(
    title: 'Tạo tài khoản',
    description: 'Đăng ký để bắt đầu mua sắm cùng ShopEasy.',
    footer: AuthFooterLink(
      prompt: 'Đã có tài khoản?',
      actionLabel: 'Đăng nhập',
      onTap: () => Navigator.pop(context),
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
              validator: AuthValidators.fullName,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: AuthFormStyle.input('Email', Icons.email_outlined),
              validator: AuthValidators.email,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              decoration: AuthFormStyle.input(
                'Mật khẩu (tối thiểu 6 ký tự)',
                Icons.lock_outline,
                suffix: PasswordVisibilityButton(
                  obscured: _obscurePassword,
                  onToggle: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              validator: AuthValidators.password,
            ),
            const SizedBox(height: 16),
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
                suffix: PasswordVisibilityButton(
                  obscured: _obscureConfirmPassword,
                  showLabel: 'Hiện xác nhận mật khẩu',
                  hideLabel: 'Ẩn xác nhận mật khẩu',
                  onToggle: () => setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword,
                  ),
                ),
              ),
              validator: (value) => AuthValidators.confirmPassword(
                value,
                _passwordController.text,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 32,
                  height: 44,
                  child: Checkbox(
                    value: _agreeToTerms,
                    activeColor: ShopTheme.primary,
                    semanticLabel: 'Đồng ý điều khoản',
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    onChanged: (value) =>
                        setState(() => _agreeToTerms = value ?? false),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(text: 'Tôi đồng ý với '),
                          TextSpan(
                            text: 'Điều khoản dịch vụ',
                            style: const TextStyle(
                              color: ShopTheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                            recognizer: _termsRecognizer,
                          ),
                          const TextSpan(text: ' và '),
                          TextSpan(
                            text: 'Chính sách bảo mật',
                            style: const TextStyle(
                              color: ShopTheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                            recognizer: _privacyRecognizer,
                          ),
                        ],
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: ShopTheme.muted,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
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
