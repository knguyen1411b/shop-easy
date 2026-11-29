import 'package:flutter/material.dart';

import '../../app/shop_app.dart';
import '../../core/shop_theme.dart';
import '../../core/shop_widgets.dart';
import '../admin/dashboard_screen.dart';
import '../auth/auth_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.onOpenSettings});

  final VoidCallback? onOpenSettings;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isFollowing = false;
  bool _isSigningOut = false;

  Future<void> _signOut() async {
    if (_isSigningOut) return;
    _isSigningOut = true;
    await confirmAndSignOut(context);
    _isSigningOut = false;
  }

  @override
  Widget build(BuildContext context) {
    final user = AppDependencies.of(context).auth.currentUser;
    final contacts = [
      (
        icon: Icons.email_outlined,
        title: 'Email',
        value: user?.email.isNotEmpty == true ? user!.email : 'Chưa cập nhật',
      ),
      (
        icon: Icons.phone_outlined,
        title: 'Số điện thoại',
        value: user?.phone.isNotEmpty == true ? user!.phone : 'Chưa cập nhật',
      ),
      (
        icon: Icons.school_outlined,
        title: 'Học vấn',
        value: user?.university.isNotEmpty == true
            ? user!.university
            : 'Chưa cập nhật',
      ),
      (
        icon: Icons.business_outlined,
        title: 'Công ty / Phòng ban',
        value: user?.displayCompany ?? 'Chưa cập nhật',
      ),
      (
        icon: Icons.location_on_outlined,
        title: 'Địa chỉ',
        value: user?.displayAddress ?? 'Chưa cập nhật',
      ),
    ];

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
              ShopSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UserAvatar(
                      initials: user?.initials ?? 'U',
                      imageUrl: user?.image ?? '',
                      radius: 40,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      user?.displayName ?? 'Người dùng ShopEasy',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      user?.displayRole ?? 'Thành viên',
                      style: const TextStyle(color: ShopTheme.muted),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      user?.city.isNotEmpty == true
                          ? user!.city
                          : 'Chưa cập nhật',
                      style: const TextStyle(
                        color: ShopTheme.muted,
                        fontSize: 12,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Divider(height: 1),
                    ),
                    Row(
                      children: [
                        Expanded(child: _stat('#${user?.id ?? 0}', 'User ID')),
                        Expanded(
                          child: _stat(
                            user?.displayGender ?? 'Chưa cập nhật',
                            'Giới tính',
                          ),
                        ),
                        Expanded(
                          child: _stat(
                            user?.role.isNotEmpty == true
                                ? user!.role.toUpperCase()
                                : 'USER',
                            'Quyền hạn',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: () =>
                              setState(() => _isFollowing = !_isFollowing),
                          icon: Icon(
                            _isFollowing ? Icons.check : Icons.add,
                            size: 18,
                          ),
                          label: Text(
                            _isFollowing ? 'Đang theo dõi' : 'Theo dõi',
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => AppNotice.message(
                            context,
                            'Đã sao chép liên kết hồ sơ',
                          ),
                          icon: const Icon(Icons.share_outlined, size: 18),
                          label: const Text('Chia sẻ'),
                        ),
                      ],
                    ),
                  ],
                ),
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
              ShopSurface(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Giới thiệu bản thân',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      user != null
                          ? 'Tài khoản DummyJSON (@${user.username}). Giới tính: ${user.displayGender}.'
                          : 'Thành viên cửa hàng ShopEasy.',
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: ShopTheme.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ShopSurface(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Thông tin liên lạc',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    for (var i = 0; i < contacts.length; i++) ...[
                      if (i > 0) const Divider(height: 24),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            contacts[i].icon,
                            color: ShopTheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  contacts[i].title,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: ShopTheme.muted,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  contacts[i].value,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: ShopTheme.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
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
                  onPressed: _signOut,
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

  Widget _stat(String value, String label) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        value,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: ShopTheme.ink,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 12, color: ShopTheme.muted),
      ),
    ],
  );
}
