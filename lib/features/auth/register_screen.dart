import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../app/shop_app.dart';
import '../../core/shop_theme.dart';
import '../../core/shop_widgets.dart';
import 'auth_service.dart';
import 'auth_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  late final _termsRecognizer = TapGestureRecognizer()
    ..onTap = () => AppNotice.message(context, 'Mở Điều khoản dịch vụ');
  late final _privacyRecognizer = TapGestureRecognizer()
    ..onTap = () => AppNotice.message(context, 'Mở Chính sách bảo mật');

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _agreeToTerms = false;
  bool _isLoading = false;

  bool get _canSubmit =>
      !_isLoading &&
      _agreeToTerms &&
      _nameCtrl.text.trim().isNotEmpty &&
      _emailCtrl.text.trim().isNotEmpty &&
      _passwordCtrl.text.isNotEmpty &&
      _confirmCtrl.text.isNotEmpty;

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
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
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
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
              controller: _nameCtrl,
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
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: AuthFormStyle.input('Email', Icons.email_outlined),
              validator: AuthValidators.email,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordCtrl,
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
              controller: _confirmCtrl,
              obscureText: _obscureConfirm,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) {
                if (_canSubmit) _submit();
              },
              decoration: AuthFormStyle.input(
                'Xác nhận mật khẩu',
                Icons.lock_outline,
                suffix: PasswordVisibilityButton(
                  obscured: _obscureConfirm,
                  showLabel: 'Hiện xác nhận mật khẩu',
                  hideLabel: 'Ẩn xác nhận mật khẩu',
                  onToggle: () =>
                      setState(() => _obscureConfirm = !_obscureConfirm),
                ),
              ),
              validator: (v) =>
                  AuthValidators.confirmPassword(v, _passwordCtrl.text),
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
                    onChanged: (v) =>
                        setState(() => _agreeToTerms = v ?? false),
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
              onPressed: _canSubmit ? _submit : null,
            ),
          ],
        ),
      ),
    ),
  );
}
