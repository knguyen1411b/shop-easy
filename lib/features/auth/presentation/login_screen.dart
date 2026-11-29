import 'package:flutter/material.dart';
import 'package:shop_easy/app/app_dependencies.dart';
import 'package:shop_easy/app/main_shell_screen.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/app_notice.dart';
import 'package:shop_easy/features/auth/presentation/forgot_password_screen.dart';
import 'package:shop_easy/features/auth/presentation/register_screen.dart';

import '../domain/auth_repository.dart';
import '../domain/auth_validators.dart';
import 'widgets/auth_form_style.dart';
import 'widgets/auth_page.dart';
import 'widgets/social_brand_icon.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _accountController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _isLoading = false;

  bool get _canSubmit =>
      !_isLoading &&
      _accountController.text.trim().isNotEmpty &&
      _passwordController.text.isNotEmpty;

  @override
  void dispose() {
    _accountController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_isLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);

    try {
      await AppDependencies.of(context).auth.signIn(
        identifier: _accountController.text.trim(),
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
    AppNotice.success(context, 'Đăng nhập thành công!');

    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => const MainShellScreen()),
    );
  }

  void _fillDemoAccount(String identifier, String password) {
    setState(() {
      _accountController.text = identifier;
      _passwordController.text = password;
    });
  }

  void _socialUnavailable(String provider) =>
      AppNotice.message(context, 'Đăng nhập bằng $provider sẽ sớm ra mắt.');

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
              controller: _accountController,
              keyboardType: TextInputType.text,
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
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: (_) {
                if (_canSubmit) _handleLogin();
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
                            onChanged: (value) =>
                                setState(() => _rememberMe = value ?? false),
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
            _DemoAccountPicker(onSelect: _fillDemoAccount),
            const SizedBox(height: 16),
            AuthSubmitButton(
              label: 'Đăng nhập',
              isLoading: _isLoading,
              onPressed: _canSubmit ? _handleLogin : null,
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
            _SocialLoginButton(
              provider: 'Google',
              icon: const SocialBrandIcon(brand: SocialBrand.google),
              onPressed: () => _socialUnavailable('Google'),
            ),
            const SizedBox(height: 12),
            _SocialLoginButton(
              provider: 'Facebook',
              icon: const SocialBrandIcon(brand: SocialBrand.facebook),
              onPressed: () => _socialUnavailable('Facebook'),
            ),
          ],
        ),
      ),
    ),
  );
}

class _DemoAccountPicker extends StatelessWidget {
  const _DemoAccountPicker({required this.onSelect});

  final void Function(String identifier, String password) onSelect;

  static const _demoPassword = 'emilyspass';
  static const _samples = [
    (label: 'User: emilys', value: 'emilys', icon: Icons.person),
    (
      label: 'Email mẫu',
      value: 'emily.johnson@x.dummyjson.com',
      icon: Icons.email,
    ),
    (label: 'SĐT mẫu', value: '+81 965-431-3024', icon: Icons.phone),
  ];

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: ShopTheme.softBlue.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(ShopTheme.controlRadius),
      border: Border.all(color: ShopTheme.primary.withValues(alpha: 0.15)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.info_outline, size: 16, color: ShopTheme.primary),
            SizedBox(width: 6),
            Expanded(
              child: Text(
                'Tài khoản mẫu (Mật khẩu: $_demoPassword):',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: ShopTheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final sample in _samples)
              ActionChip(
                avatar: Icon(sample.icon, size: 14, color: ShopTheme.primary),
                label: Text(sample.label, style: const TextStyle(fontSize: 11)),
                onPressed: () => onSelect(sample.value, _demoPassword),
              ),
          ],
        ),
      ],
    ),
  );
}

class _SocialLoginButton extends StatelessWidget {
  const _SocialLoginButton({
    required this.provider,
    required this.icon,
    required this.onPressed,
  });

  final String provider;
  final Widget icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      foregroundColor: ShopTheme.ink,
      side: const BorderSide(color: ShopTheme.border),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ShopTheme.controlRadius),
      ),
      minimumSize: const Size.fromHeight(48),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
    ),
    child: Row(
      children: [
        SizedBox(width: 24, child: icon),
        const SizedBox(width: 10),
        Expanded(
          child: Text('Đăng nhập với $provider', textAlign: TextAlign.center),
        ),
        const SizedBox(width: 34),
      ],
    ),
  );
}
