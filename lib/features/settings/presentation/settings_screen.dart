import 'package:flutter/material.dart';
import 'package:shop_easy/app/app_dependencies.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/app_notice.dart';
import 'package:shop_easy/core/widgets/page_width.dart';
import 'package:shop_easy/core/widgets/shop_surface.dart';
import 'package:shop_easy/features/auth/presentation/login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Trạng thái theo yêu cầu:
  // - Nhận thông báo: true
  // - Nhớ đăng nhập: đang bật (true)
  bool _receiveNotifications = true;
  bool _rememberLogin = true;

  String _selectedLanguage = 'Tiếng Việt';
  String _selectedFontSize = 'Tiêu chuẩn (M)';

  static const Color _primaryColor = Color(0xFF3755D9);
  static const Color _darkColor = Color(0xFF1B294B);

  void _showLanguageDialog() {
    final languages = ['Tiếng Việt', 'English', '日本語', '한국어'];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Chọn ngôn ngữ',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: languages.map((lang) {
            final isSelected = _selectedLanguage == lang;
            return ListTile(
              title: Text(
                lang,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? _primaryColor : _darkColor,
                ),
              ),
              trailing: isSelected
                  ? const Icon(Icons.check, color: _primaryColor)
                  : null,
              onTap: () {
                setState(() => _selectedLanguage = lang);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showFontSizeDialog() {
    final sizes = ['Nhỏ (S)', 'Tiêu chuẩn (M)', 'Lớn (L)', 'Rất lớn (XL)'];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Chọn cỡ chữ',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: sizes.map((size) {
            final isSelected = _selectedFontSize == size;
            return ListTile(
              title: Text(
                size,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? _primaryColor : _darkColor,
                ),
              ),
              trailing: isSelected
                  ? const Icon(Icons.check, color: _primaryColor)
                  : null,
              onTap: () {
                setState(() => _selectedFontSize = size);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Về ứng dụng',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ShopEasy',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(
              'Phiên bản: 1.0.0 (Build 1)',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            Text(
              'Ứng dụng được thiết kế theo phong cách Material 3 hiện đại, tối ưu trải nghiệm người dùng.',
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Đóng',
              style: TextStyle(
                color: _primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isSigningOut = false;

  void _handleLogout() {
    if (_isSigningOut) return;
    final auth = AppDependencies.of(context).auth;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Xác nhận đăng xuất',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Bạn có chắc chắn muốn đăng xuất khỏi tài khoản trên thiết bị này?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Hủy', style: TextStyle(color: Colors.grey.shade600)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_isSigningOut) return;
              _isSigningOut = true;
              Navigator.pop(context);
              try {
                await auth.signOut();
              } catch (_) {
                _isSigningOut = false;
                if (mounted) {
                  AppNotice.show(
                    this.context,
                    const Text('Không thể đăng xuất. Vui lòng thử lại.'),
                  );
                }
                return;
              }
              _isSigningOut = false;
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                this.context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ShopTheme.primary,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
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
            const ShopSurface(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: ShopTheme.softBlue,
                    child: Text(
                      'KN',
                      style: TextStyle(color: ShopTheme.primary),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nguyễn Văn A',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'example@gmail.com',
                          style: TextStyle(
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
                    onTap: _showLanguageDialog,
                  ),
                  const Divider(height: 1, indent: 20, endIndent: 20),
                  ListTile(
                    leading: const Icon(Icons.text_fields),
                    title: const Text('Cỡ chữ'),
                    subtitle: Text(_selectedFontSize),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _showFontSizeDialog,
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
