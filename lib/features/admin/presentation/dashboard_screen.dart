import 'package:flutter/material.dart';
import 'package:shop_easy/app/app_dependencies.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/page_width.dart';
import 'package:shop_easy/core/widgets/shop_surface.dart';

import '../application/dashboard_controller.dart';
import '../domain/dashboard_overview.dart';
import 'widgets/dashboard_metrics.dart';
import 'widgets/recent_orders.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DashboardController? _controller;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    _controller = DashboardController(AppDependencies.of(context).admin)
      ..load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller!,
    builder: (context, _) {
      final controller = _controller!;
      final overview = controller.overview;
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Quay lại',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
          ),
          title: const Text('Quản lý cửa hàng'),
          actions: [
            IconButton(
              tooltip: 'Tải lại tổng quan',
              onPressed: controller.isLoading ? null : () => controller.load(),
              icon: const Icon(Icons.refresh),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: PageWidth(
            maxWidth: 1160,
            child: RefreshIndicator(
              onRefresh: () => controller.load(),
              child: ListView(
                padding: const EdgeInsets.all(20),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const PageHeading(
                    title: 'Tổng quan kinh doanh',
                    subtitle: 'Theo dõi đơn hàng và doanh thu của cửa hàng.',
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final period in DashboardPeriod.values)
                        ChoiceChip(
                          label: Text(period.label),
                          selected: controller.period == period,
                          onSelected: (selected) {
                            if (selected && period != controller.period) {
                              controller.load(period);
                            }
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (controller.isLoading)
                    const Padding(
                      padding: EdgeInsets.all(48),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (controller.error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.cloud_off_outlined,
                            size: 40,
                            color: Color(0xFF64748B),
                          ),
                          const SizedBox(height: 16),
                          Text(controller.error!, textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: () => controller.load(),
                            child: const Text('Thử lại'),
                          ),
                        ],
                      ),
                    )
                  else if (overview != null) ...[
                    if (overview.isDemo)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 16),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 16,
                              color: ShopTheme.muted,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Dữ liệu minh họa',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: ShopTheme.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    DashboardMetrics(overview: overview),
                    const SizedBox(height: 12),
                    const Text(
                      'Doanh thu, đơn hàng và khách mua hàng tính trong khoảng đã chọn. Sản phẩm là tổng danh mục hiện tại.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Tình trạng đơn hàng',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Chip(
                          label: Text('Chờ xác nhận: ${overview.pendingCount}'),
                        ),
                        Chip(
                          label: Text('Đang giao: ${overview.shippingCount}'),
                        ),
                        Chip(
                          label: Text('Hoàn tất: ${overview.completedCount}'),
                        ),
                        Chip(label: Text('Đã hủy: ${overview.cancelledCount}')),
                      ],
                    ),
                    const SizedBox(height: 24),
                    RecentOrders(orders: overview.recentOrders),
                    const SizedBox(height: 16),
                    Text(
                      'Cập nhật: ${orderDate(overview.updatedAt)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
