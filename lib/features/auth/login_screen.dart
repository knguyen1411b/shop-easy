import 'package:flutter/material.dart';

import '../../app/shop_app.dart';
import '../../core/shop_theme.dart';
import '../../core/shop_widgets.dart';
import 'auth_service.dart';
import 'auth_widgets.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _accountCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _isLoading = false;

  static const _demoUsername = 'emilys';
  static const _demoPassword = 'emilyspass';

  bool get _canSubmit =>
      !_isLoading &&
      _accountCtrl.text.trim().isNotEmpty &&
      _passwordCtrl.text.isNotEmpty;

  @override
  void dispose() {
    _accountCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);

    try {
      await AppDependencies.of(context).auth.signIn(
        identifier: _accountCtrl.text.trim(),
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
    AppNotice.success(context, 'Đăng nhập thành công!');
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => const MainShellScreen()),
    );
  }

  @override
  Widget build(BuildContext context) => AuthPage(
    showBack: false,
    title: 'Đăng nhập',
    description: 'Dùng tài khoản của bạn để tiếp tục.',
    footer: AuthFooterLink(
      prompt: 'Chưa có tài khoản?',
      actionLabel: 'Đăng ký',
      onTap: () => Navigator.push<void>(
        context,
        MaterialPageRoute<void>(builder: (_) => const RegisterScreen()),
      ),
    ),
    child: Form(
      key: _formKey,
      onChanged: () => setState(() {}),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _accountCtrl,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              decoration: AuthFormStyle.input(
                'Tên đăng nhập / Email / SĐT',
                Icons.person_outline,
              ),
              validator: AuthValidators.identifier,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: (_) {
                if (_canSubmit) _submit();
              },
              decoration: AuthFormStyle.input(
                'Mật khẩu',
                Icons.lock_outline,
                suffix: PasswordVisibilityButton(
                  obscured: _obscurePassword,
                  onToggle: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              validator: AuthValidators.password,
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => _rememberMe = !_rememberMe),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 28,
                          height: 44,
                          child: Checkbox(
                            value: _rememberMe,
                            onChanged: (v) =>
                                setState(() => _rememberMe = v ?? false),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Ghi nhớ đăng nhập',
                          style: TextStyle(
                            fontSize: 12,
                            color: ShopTheme.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const ForgotPasswordScreen(),
                    ),
                  ),
                  child: const Text(
                    'Quên mật khẩu?',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Material(
              color: ShopTheme.softBlue.withValues(alpha: 0.65),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(ShopTheme.controlRadius),
                side: BorderSide(
                  color: ShopTheme.primary.withValues(alpha: 0.16),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _isLoading
                    ? null
                    : () => setState(() {
                        _accountCtrl.text = _demoUsername;
                        _passwordCtrl.text = _demoPassword;
                      }),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: ShopTheme.surface,
                        child: const Icon(
                          Icons.person_outline,
                          size: 18,
                          color: ShopTheme.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tài khoản mẫu',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: ShopTheme.primary,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              '$_demoUsername • $_demoPassword',
                              style: TextStyle(
                                fontSize: 12,
                                color: ShopTheme.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            AuthSubmitButton(
              label: 'Đăng nhập',
              isLoading: _isLoading,
              onPressed: _canSubmit ? _submit : null,
            ),
            const SizedBox(height: 24),
            const Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'hoặc',
                    style: TextStyle(color: ShopTheme.muted, fontSize: 12),
                  ),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 20),
            _socialButton('Google', SocialBrand.google),
            const SizedBox(height: 12),
            _socialButton('Facebook', SocialBrand.facebook),
          ],
        ),
      ),
    ),
  );

  Widget _socialButton(String provider, SocialBrand brand) => OutlinedButton(
    onPressed: () =>
        AppNotice.message(context, 'Đăng nhập bằng $provider sẽ sớm ra mắt.'),
    style: OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(48),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
    ),
    child: Row(
      children: [
        SizedBox(width: 24, child: SocialBrandIcon(brand: brand)),
        const SizedBox(width: 10),
        Expanded(
          child: Text('Đăng nhập với $provider', textAlign: TextAlign.center),
        ),
        const SizedBox(width: 34),
      ],
    ),
  );
}
