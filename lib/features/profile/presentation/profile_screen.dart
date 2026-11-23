import 'package:flutter/material.dart';
import 'package:shop_easy/app/app_dependencies.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/app_notice.dart';
import 'package:shop_easy/core/widgets/page_width.dart';
import 'package:shop_easy/core/widgets/shop_surface.dart';
import 'package:shop_easy/features/auth/domain/auth_user.dart';
import 'package:shop_easy/features/auth/presentation/login_screen.dart';

import '../../admin/presentation/dashboard_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.onOpenSettings});

  final VoidCallback? onOpenSettings;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color _primaryColor = Color(0xFF3755D9);
  static const Color _darkColor = Color(0xFF1B294B);

  bool _isFollowing = false;

  @override
  Widget build(BuildContext context) {
    final user = AppDependencies.of(context).auth.currentUser;
    final displayName = user?.fullName.isNotEmpty == true
        ? user!.fullName
        : 'Người dùng ShopEasy';
    final displayRole = user?.companyTitle.isNotEmpty == true
        ? user!.companyTitle
        : (user?.role.isNotEmpty == true
              ? user!.role.toUpperCase()
              : 'Thành viên');
    final displayCity = user?.city.isNotEmpty == true
        ? user!.city
        : 'Chưa cập nhật';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ'),
        actions: [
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
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: ShopTheme.primary,
                      backgroundImage: (user != null && user.image.isNotEmpty)
                          ? NetworkImage(user.image)
                          : null,
                      child: (user == null || user.image.isEmpty)
                          ? Text(
                              user != null && user.firstName.isNotEmpty
                                  ? user.firstName[0].toUpperCase()
                                  : 'U',
                              style: const TextStyle(
                                fontSize: 26,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      displayName,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      displayRole,
                      style: const TextStyle(color: ShopTheme.muted),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      displayCity,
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
                        Expanded(
                          child: _StatItem(
                            value: '#${user?.id ?? 0}',
                            label: 'User ID',
                          ),
                        ),
                        Expanded(
                          child: _StatItem(
                            value: user?.gender.toUpperCase() ?? 'N/A',
                            label: 'Giới tính',
                          ),
                        ),
                        Expanded(
                          child: _StatItem(
                            value: user?.role.toUpperCase() ?? 'USER',
                            label: 'Quyền hạn',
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
                          onPressed: () => AppNotice.show(
                            context,
                            const Text('Đã sao chép liên kết hồ sơ'),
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
                    MaterialPageRoute(builder: (_) => const DashboardScreen()),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Thông tin cá nhân',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              _buildPersonalInfo(user),
              const SizedBox(height: 20),
              _buildSkillsAndProjects(),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade600,
                    side: BorderSide(color: Colors.red.shade200),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () async {
                    await AppDependencies.of(context).auth.signOut();
                    if (!context.mounted) return;
                    Navigator.of(
                      context,
                      rootNavigator: true,
                    ).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  },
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

  Widget _buildPersonalInfo(AuthUser? user) {
    final email = user?.email.isNotEmpty == true
        ? user!.email
        : 'khanhnguyen@example.com';
    final phone = user?.phone.isNotEmpty == true
        ? user!.phone
        : '+84 987 654 321';
    final bio = user != null
        ? 'Tài khoản DummyJSON (@${user.username}). Giới tính: ${user.gender}.'
        : 'Lập trình viên đam mê phát triển ứng dụng di động Flutter. Tập trung vào giao diện thân thiện, trải nghiệm mượt mà và kiến trúc phần mềm sạch.';

    return Column(
      children: [
        // Thẻ Giới thiệu
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: ShopTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Giới thiệu bản thân',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _darkColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                bio,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Thẻ Liên hệ
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: ShopTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Thông tin liên lạc',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _darkColor,
                ),
              ),
              const SizedBox(height: 16),
              _buildContactItem(
                icon: Icons.email,
                title: 'Email',
                value: email,
              ),
              Divider(height: 24, color: Colors.grey.shade100),
              _buildContactItem(
                icon: Icons.phone,
                title: 'Số điện thoại',
                value: phone,
              ),
              Divider(height: 24, color: Colors.grey.shade100),
              _buildContactItem(
                icon: Icons.school,
                title: 'Học vấn',
                value: user?.university.isNotEmpty == true
                    ? user!.university
                    : 'Chưa cập nhật',
              ),
              Divider(height: 24, color: Colors.grey.shade100),
              _buildContactItem(
                icon: Icons.business,
                title: 'Công ty / Phòng ban',
                value: user?.companyName.isNotEmpty == true
                    ? '${user!.companyName} (${user.companyDepartment})'
                    : 'Chưa cập nhật',
              ),
              Divider(height: 24, color: Colors.grey.shade100),
              _buildContactItem(
                icon: Icons.location_on,
                title: 'Địa chỉ',
                value: user?.address.isNotEmpty == true
                    ? '${user!.address}, ${user.city}'
                    : (user?.city.isNotEmpty == true
                          ? user!.city
                          : 'Chưa cập nhật'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSkillsAndProjects() {
    return Column(
      children: [
        // Thẻ Kỹ năng (chỉ dùng text chip tối giản, không lạm dụng icon)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: ShopTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Kỹ năng chuyên môn',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _darkColor,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: [
                  _buildSkillChip('Flutter'),
                  _buildSkillChip('Dart'),
                  _buildSkillChip('REST API'),
                  _buildSkillChip('Firebase'),
                  _buildSkillChip('Git / GitHub'),
                  _buildSkillChip('UI / UX Material'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Thẻ Dự án
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: ShopTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Dự án tiêu biểu',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _darkColor,
                ),
              ),
              const SizedBox(height: 14),
              _buildProjectItem(
                title: 'E-Commerce Mobile App',
                desc: 'Ứng dụng thương mại điện tử với Flutter & Firebase',
                badge: 'Hoàn thành',
              ),
              Divider(height: 24, color: Colors.grey.shade100),
              _buildProjectItem(
                title: 'Task Management System',
                desc: 'Hệ thống quản lý công việc và đồng bộ thời gian thực',
                badge: 'Đang phát triển',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, color: _primaryColor, size: 20),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 12, color: ShopTheme.muted),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _darkColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProjectItem({
    required String title,
    required String desc,
    required String badge,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: _darkColor,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(desc, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _buildSkillChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: _primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _primaryColor.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: _primaryColor,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;

  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1B294B),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}
