import 'package:flutter/material.dart';
import 'package:shop_easy/app/app_dependencies.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/app_notice.dart';
import 'package:shop_easy/core/widgets/page_width.dart';
import 'package:shop_easy/core/widgets/shop_surface.dart';
import 'package:shop_easy/features/admin/presentation/dashboard_screen.dart';
import 'package:shop_easy/features/auth/presentation/auth_actions.dart';

import 'widgets/profile_header_card.dart';
import 'widgets/profile_info_sections.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.onOpenSettings});

  final VoidCallback? onOpenSettings;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isFollowing = false;
  bool _isSigningOut = false;

  Future<void> _handleSignOut() async {
    if (_isSigningOut) return;
    _isSigningOut = true;
    await confirmAndSignOut(context);
    _isSigningOut = false;
  }

  @override
  Widget build(BuildContext context) {
    final user = AppDependencies.of(context).auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ'),
        actions: [
          if (widget.onOpenSettings != null)
            IconButton(
              tooltip: 'Cài đặt',
              onPressed: widget.onOpenSettings,
              icon: const Icon(Icons.settings_outlined),
            ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: PageWidth(
          maxWidth: 820,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              ProfileHeaderCard(
                user: user,
                isFollowing: _isFollowing,
                onToggleFollow: () =>
                    setState(() => _isFollowing = !_isFollowing),
                onShare: () =>
                    AppNotice.message(context, 'Đã sao chép liên kết hồ sơ'),
              ),
              const SizedBox(height: 20),
              ShopSurface(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(
                    Icons.space_dashboard_outlined,
                    color: ShopTheme.primary,
                  ),
                  title: const Text('Quản lý cửa hàng'),
                  subtitle: const Text('Tổng quan doanh thu và đơn hàng'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const DashboardScreen(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Thông tin cá nhân',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              ProfileInfoSections(user: user),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ShopTheme.danger,
                    side: BorderSide(
                      color: ShopTheme.danger.withValues(alpha: 0.3),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _handleSignOut,
                  icon: const Icon(Icons.logout, size: 20),
                  label: const Text('Đăng xuất'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
