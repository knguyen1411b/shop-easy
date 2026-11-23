import 'package:flutter/material.dart';
import 'package:shop_easy/app/app_dependencies.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/app_notice.dart';
import 'package:shop_easy/features/auth/presentation/forgot_password_screen.dart';
import 'package:shop_easy/features/auth/presentation/register_screen.dart';
import 'package:shop_easy/features/catalog/presentation/product_list_screen.dart';

import '../domain/auth_repository.dart';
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

  @override
  void dispose() {
    _accountController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_isLoading) return;
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      try {
        await AppDependencies.of(context).auth.signIn(
          identifier: _accountController.text.trim(),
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
            Expanded(
              child: Text(
                'Đăng nhập thành công!',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ProductListScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit =
        _accountController.text.trim().isNotEmpty &&
        _passwordController.text.isNotEmpty &&
        !_isLoading;
    return AuthPage(
      showBack: false,
      title: 'Đăng nhập',
      description: 'Dùng tài khoản của bạn để tiếp tục.',
      footer: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text(
            'Chưa có tài khoản?',
            style: TextStyle(color: ShopTheme.muted),
          ),
          TextButton(
            onPressed: () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => const RegisterScreen()),
            ),
            child: const Text('Đăng ký'),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _accountController,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                onChanged: (_) => setState(() {}),
                decoration: AuthFormStyle.input(
                  'Tên đăng nhập / Email / SĐT',
                  Icons.person_outline,
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return 'Vui lòng nhập tên đăng nhập, email hoặc số điện thoại';
                  }
                  if (text.length < 3) {
                    return 'Tối thiểu 3 ký tự';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onChanged: (_) => setState(() {}),
                onFieldSubmitted: (_) {
                  if (canSubmit) _handleLogin();
                },
                decoration: AuthFormStyle.input(
                  'Mật khẩu',
                  Icons.lock_outline,
                  suffix: IconButton(
                    tooltip: _obscurePassword ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập mật khẩu';
                  }
                  if (value.length < 6) {
                    return 'Mật khẩu phải từ 6 ký tự trở lên';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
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
                        style: TextStyle(fontSize: 12, color: ShopTheme.muted),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () => Navigator.push<void>(
                      context,
                      MaterialPageRoute(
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
              Container(
                margin: const EdgeInsets.only(top: 8, bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ShopTheme.primary.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: ShopTheme.primary.withValues(alpha: 0.15),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 16,
                          color: ShopTheme.primary,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Tài khoản mẫu (Mật khẩu: emilyspass):',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: ShopTheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        ActionChip(
                          avatar: const Icon(Icons.person, size: 14),
                          label: const Text(
                            'User: emilys',
                            style: TextStyle(fontSize: 11),
                          ),
                          onPressed: () {
                            setState(() {
                              _accountController.text = 'emilys';
                              _passwordController.text = 'emilyspass';
                            });
                          },
                        ),
                        ActionChip(
                          avatar: const Icon(Icons.email, size: 14),
                          label: const Text(
                            'Email mẫu',
                            style: TextStyle(fontSize: 11),
                          ),
                          onPressed: () {
                            setState(() {
                              _accountController.text =
                                  'emily.johnson@x.dummyjson.com';
                              _passwordController.text = 'emilyspass';
                            });
                          },
                        ),
                        ActionChip(
                          avatar: const Icon(Icons.phone, size: 14),
                          label: const Text(
                            'SĐT mẫu',
                            style: TextStyle(fontSize: 11),
                          ),
                          onPressed: () {
                            setState(() {
                              _accountController.text = '+81 965-431-3024';
                              _passwordController.text = 'emilyspass';
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AuthSubmitButton(
                label: 'Đăng nhập',
                isLoading: _isLoading,
                onPressed: canSubmit ? _handleLogin : null,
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

  void _socialUnavailable(String provider) =>
      AppNotice.show(context, Text('Đăng nhập bằng $provider sẽ sớm ra mắt.'));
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
      foregroundColor: const Color(0xFF333333),
      side: const BorderSide(color: Color(0xFFD0D0D0)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      minimumSize: const Size.fromHeight(48),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w400),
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
