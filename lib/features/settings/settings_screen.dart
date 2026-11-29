import 'package:flutter/material.dart';

import '../../app/shop_app.dart';
import '../../core/shop_theme.dart';
import '../../core/shop_widgets.dart';
import '../auth/auth_widgets.dart';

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

  bool _notifications = true;
  bool _rememberLogin = true;
  bool _isSigningOut = false;

  String _language = 'Tiếng Việt';
  String _fontSize = 'Tiêu chuẩn (M)';

  Future<void> _pickOption({
    required String title,
    required List<String> options,
    required String current,
    required ValueChanged<String> onSelected,
  }) => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in options)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              title: Text(
                item,
                style: TextStyle(
                  fontWeight: item == current
                      ? FontWeight.w600
                      : FontWeight.w400,
                  color: item == current ? ShopTheme.primary : ShopTheme.ink,
                ),
              ),
              trailing: item == current
                  ? const Icon(Icons.check, color: ShopTheme.primary)
                  : null,
              onTap: () {
                onSelected(item);
                Navigator.pop(dialogContext);
              },
            ),
        ],
      ),
    ),
  );

  void _showAbout() => showDialog<void>(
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
            style: TextStyle(color: ShopTheme.muted, fontSize: 13, height: 1.5),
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

  Future<void> _signOut() async {
    if (_isSigningOut) return;
    _isSigningOut = true;
    await confirmAndSignOut(context);
    _isSigningOut = false;
  }

  @override
  Widget build(BuildContext context) {
    final user = AppDependencies.of(context).auth.currentUser;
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
                            user?.displayName ?? 'Người dùng ShopEasy',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user?.email.isNotEmpty == true
                                ? user!.email
                                : 'Chưa cập nhật email',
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
                      title: const Text('Nhận thông báo'),
                      subtitle: const Text('Tin tức và hoạt động'),
                      value: _notifications,
                      onChanged: (v) => setState(() => _notifications = v),
                    ),
                    const Divider(height: 1, indent: 20, endIndent: 20),
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      secondary: const Icon(Icons.lock_outline),
                      title: const Text('Nhớ đăng nhập'),
                      subtitle: const Text('Tùy chọn đăng nhập trên thiết bị'),
                      value: _rememberLogin,
                      onChanged: (v) => setState(() => _rememberLogin = v),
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
                      subtitle: Text(_language),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _pickOption(
                        title: 'Chọn ngôn ngữ',
                        options: _languages,
                        current: _language,
                        onSelected: (v) => setState(() => _language = v),
                      ),
                    ),
                    const Divider(height: 1, indent: 20, endIndent: 20),
                    ListTile(
                      leading: const Icon(Icons.text_fields),
                      title: const Text('Cỡ chữ'),
                      subtitle: Text(_fontSize),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _pickOption(
                        title: 'Chọn cỡ chữ',
                        options: _fontSizes,
                        current: _fontSize,
                        onSelected: (v) => setState(() => _fontSize = v),
                      ),
                    ),
                    const Divider(height: 1, indent: 20, endIndent: 20),
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: const Text('Về ShopEasy'),
                      subtitle: const Text('Phiên bản 1.0.0'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _showAbout,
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
                  onPressed: _signOut,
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
