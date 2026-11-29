import 'package:flutter/material.dart';
import 'package:shop_easy/app/app_dependencies.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/page_width.dart';
import 'package:shop_easy/core/widgets/shop_surface.dart';
import 'package:shop_easy/core/widgets/user_avatar.dart';
import 'package:shop_easy/features/auth/presentation/auth_actions.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _languages = ['Tiếng Việt', 'English', '日本語', '한국어'];
  static const _fontSizes = [
    'Nhỏ (S)',
    'Tiêu chuẩn (M)',
    'Lớn (L)',
    'Rất lớn (XL)',
  ];

  bool _receiveNotifications = true;
  bool _rememberLogin = true;
  bool _isSigningOut = false;

  String _selectedLanguage = 'Tiếng Việt';
  String _selectedFontSize = 'Tiêu chuẩn (M)';

  Future<void> _showOptionPicker({
    required String title,
    required List<String> options,
    required String currentValue,
    required ValueChanged<String> onSelected,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in options)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                title: Text(
                  option,
                  style: TextStyle(
                    fontWeight: option == currentValue
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: option == currentValue
                        ? ShopTheme.primary
                        : ShopTheme.ink,
                  ),
                ),
                trailing: option == currentValue
                    ? const Icon(Icons.check, color: ShopTheme.primary)
                    : null,
                onTap: () {
                  onSelected(option);
                  Navigator.pop(dialogContext);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Về ứng dụng'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ShopEasy',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
            SizedBox(height: 6),
            Text(
              'Phiên bản: 1.0.0 (Build 1)',
              style: TextStyle(color: ShopTheme.muted),
            ),
            SizedBox(height: 12),
            Text(
              'Ứng dụng mua sắm xây dựng với Flutter theo phong cách Soft Premium.',
              style: TextStyle(
                color: ShopTheme.muted,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout() async {
    if (_isSigningOut) return;
    _isSigningOut = true;
    await confirmAndSignOut(context);
    _isSigningOut = false;
  }

  @override
  Widget build(BuildContext context) {
    final user = AppDependencies.of(context).auth.currentUser;
    final displayName = user?.displayName ?? 'Người dùng ShopEasy';
    final displayEmail = user?.email.isNotEmpty == true
        ? user!.email
        : 'Chưa cập nhật email';

    return Scaffold(
      appBar: AppBar(title: const Text('Tài khoản')),
      body: SafeArea(
        child: PageWidth(
          maxWidth: 820,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const PageHeading(
                title: 'Cài đặt',
                subtitle: 'Quản lý tùy chọn tài khoản và ứng dụng.',
              ),
              ShopSurface(
                child: Row(
                  children: [
                    UserAvatar(
                      initials: user?.initials ?? 'U',
                      imageUrl: user?.image ?? '',
                      radius: 24,
                      backgroundColor: ShopTheme.softBlue,
                      foregroundColor: ShopTheme.primary,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            displayEmail,
                            style: const TextStyle(
                              color: ShopTheme.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Text('Tài khoản', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              ShopSurface(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      secondary: const Icon(Icons.notifications_outlined),
                      title: const Text(
                        'Nhận thông báo',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: const Text(
                        'Tin tức và hoạt động',
                        style: TextStyle(fontSize: 12),
                      ),
                      value: _receiveNotifications,
                      onChanged: (value) =>
                          setState(() => _receiveNotifications = value),
                    ),
                    const Divider(height: 1, indent: 20, endIndent: 20),
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      secondary: const Icon(Icons.lock_outline),
                      title: const Text(
                        'Nhớ đăng nhập',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: const Text(
                        'Tùy chọn đăng nhập trên thiết bị',
                        style: TextStyle(fontSize: 12),
                      ),
                      value: _rememberLogin,
                      onChanged: (value) =>
                          setState(() => _rememberLogin = value),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Text('Ứng dụng', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              ShopSurface(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.language),
                      title: const Text('Ngôn ngữ'),
                      subtitle: Text(_selectedLanguage),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showOptionPicker(
                        title: 'Chọn ngôn ngữ',
                        options: _languages,
                        currentValue: _selectedLanguage,
                        onSelected: (value) =>
                            setState(() => _selectedLanguage = value),
                      ),
                    ),
                    const Divider(height: 1, indent: 20, endIndent: 20),
                    ListTile(
                      leading: const Icon(Icons.text_fields),
                      title: const Text('Cỡ chữ'),
                      subtitle: Text(_selectedFontSize),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showOptionPicker(
                        title: 'Chọn cỡ chữ',
                        options: _fontSizes,
                        currentValue: _selectedFontSize,
                        onSelected: (value) =>
                            setState(() => _selectedFontSize = value),
                      ),
                    ),
                    const Divider(height: 1, indent: 20, endIndent: 20),
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: const Text('Về ShopEasy'),
                      subtitle: const Text('Phiên bản 1.0.0'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _showAboutDialog,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ShopTheme.danger,
                    side: BorderSide(
                      color: ShopTheme.danger.withValues(alpha: 0.3),
                    ),
                  ),
                  onPressed: _handleLogout,
                  icon: const Icon(Icons.logout, size: 18),
                  label: const Text('Đăng xuất'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
