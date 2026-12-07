import 'package:flutter/material.dart';

import '../../app/shop_app.dart';
import '../../core/formatters.dart';
import '../../core/shop_theme.dart';
import '../../core/shop_widgets.dart';
import 'admin_service.dart';
import 'dashboard_overview.dart';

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
    _controller ??= DashboardController(AppDependencies.of(context).admin)
      ..load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller!;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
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
                onPressed: controller.isLoading
                    ? null
                    : () => controller.load(),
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
                    if (controller.isLoading && overview == null)
                      const Padding(
                        padding: EdgeInsets.all(48),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (controller.error != null && overview == null)
                      ShopStateView(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        icon: Icons.cloud_off_outlined,
                        title: controller.error!,
                        actionLabel: 'Thử lại',
                        onAction: () => controller.load(),
                      )
                    else if (overview != null) ...[
                      if (controller.error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: ShopSurface(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            color: ShopTheme.dangerSoft,
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  size: 18,
                                  color: ShopTheme.danger,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    controller.error!,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: ShopTheme.danger,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => controller.load(),
                                  child: const Text('Thử lại'),
                                ),
                              ],
                            ),
                          ),
                        ),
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
                      _DashboardMetrics(overview: overview),
                      const SizedBox(height: 12),
                      const Text(
                        'Doanh thu, đơn hàng và khách mua hàng tính trong khoảng đã chọn. Sản phẩm là tổng danh mục hiện tại.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: ShopTheme.muted,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Tình trạng đơn hàng',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Chip(
                            label: Text(
                              'Chờ xác nhận: ${overview.pendingCount}',
                            ),
                          ),
                          Chip(
                            label: Text('Đang giao: ${overview.shippingCount}'),
                          ),
                          Chip(
                            label: Text('Hoàn tất: ${overview.completedCount}'),
                          ),
                          Chip(
                            label: Text('Đã hủy: ${overview.cancelledCount}'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _RecentOrders(orders: overview.recentOrders),
                      const SizedBox(height: 16),
                      Text(
                        'Cập nhật: ${formatDateTime(overview.updatedAt)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: ShopTheme.muted,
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
}

class _DashboardMetrics extends StatelessWidget {
  const _DashboardMetrics({required this.overview});
  final DashboardOverview overview;

  @override
  Widget build(BuildContext context) {
    final metrics = [
      (
        label: 'Doanh thu',
        featured: true,
        value: formatPrice(overview.revenue),
        hint: 'Đơn đã hoàn tất',
        icon: Icons.payments_outlined,
      ),
      (
        label: 'Đơn hàng',
        featured: false,
        value: '${overview.orderCount}',
        hint: 'Tất cả trạng thái',
        icon: Icons.receipt_long_outlined,
      ),
      (
        label: 'Khách mua hàng',
        featured: false,
        value: '${overview.customerCount}',
        hint: 'Không tính đơn hủy',
        icon: Icons.people_outline,
      ),
      (
        label: 'Sản phẩm',
        featured: false,
        value: '${overview.productCount}',
        hint: 'Trong danh mục hiện tại',
        icon: Icons.inventory_2_outlined,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 850
            ? 4
            : constraints.maxWidth < 330
            ? 1
            : 2;
        final width = (constraints.maxWidth - (columns - 1) * 16) / columns;

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final m in metrics)
              SizedBox(
                width: width,
                child: ShopSurface(
                  color: m.featured ? ShopTheme.navy : ShopTheme.surface,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: columns == 2 ? 36 : 18,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                m.label,
                                style: TextStyle(
                                  color: m.featured
                                      ? Colors.white70
                                      : ShopTheme.muted,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              m.icon,
                              size: 18,
                              color: m.featured
                                  ? Colors.white70
                                  : ShopTheme.muted,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: MediaQuery.textScalerOf(context).scale(42),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            m.value,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                              color: m.featured
                                  ? ShopTheme.onPrimary
                                  : ShopTheme.navy,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: columns == 2 ? 54 : 18,
                        ),
                        child: Text(
                          m.hint,
                          style: TextStyle(
                            fontSize: 12,
                            color: m.featured
                                ? Colors.white70
                                : ShopTheme.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _RecentOrders extends StatelessWidget {
  const _RecentOrders({required this.orders});
  final List<RecentOrder> orders;

  @override
  Widget build(BuildContext context) => ShopSurface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Đơn hàng gần đây',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        const Text(
          '6 đơn mới nhất trong khoảng thời gian đã chọn.',
          style: TextStyle(fontSize: 12, color: ShopTheme.muted),
        ),
        const SizedBox(height: 20),
        if (orders.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Chưa có đơn hàng trong khoảng thời gian này.',
              textAlign: TextAlign.center,
              style: TextStyle(color: ShopTheme.muted),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) => constraints.maxWidth >= 720
                ? _buildTable()
                : _buildMobileList(),
          ),
      ],
    ),
  );

  Widget _buildTable() => Table(
    columnWidths: const {
      0: FlexColumnWidth(0.8),
      1: FlexColumnWidth(1.1),
      2: FlexColumnWidth(1.4),
      3: FlexColumnWidth(1.1),
      4: FlexColumnWidth(1),
    },
    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
    children: [
      TableRow(
        decoration: const BoxDecoration(color: ShopTheme.background),
        children: [
          _cell('Mã đơn', header: true),
          _cell('Khách hàng', header: true),
          _cell('Thời gian', header: true),
          _cell('Trạng thái', header: true),
          _cell('Tổng tiền', header: true, right: true),
        ],
      ),
      for (final order in orders)
        TableRow(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: ShopTheme.border)),
          ),
          children: [
            _cell('#${order.id}'),
            _cell(order.customerName),
            _cell(formatDateTime(order.createdAt)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: _statusBadge(order.status),
              ),
            ),
            _cell(formatPrice(order.total), right: true),
          ],
        ),
    ],
  );

  Widget _buildMobileList() => Column(
    children: [
      for (final order in orders)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Divider(height: 1),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '#${order.id}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  _statusBadge(order.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(order.customerName),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Text(
                    formatDateTime(order.createdAt),
                    style: const TextStyle(
                      fontSize: 12,
                      color: ShopTheme.muted,
                    ),
                  ),
                  Text(
                    formatPrice(order.total),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
        ),
    ],
  );

  Widget _statusBadge(OrderStatus status) {
    final color = switch (status) {
      OrderStatus.pending => ShopTheme.warning,
      OrderStatus.shipping => ShopTheme.primary,
      OrderStatus.completed => ShopTheme.success,
      OrderStatus.cancelled => ShopTheme.danger,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _cell(String value, {bool header = false, bool right = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        child: Tooltip(
          message: value,
          child: Text(
            value,
            textAlign: right ? TextAlign.right : TextAlign.left,
            style: TextStyle(
              fontSize: 12,
              fontWeight: header || right ? FontWeight.w500 : FontWeight.w400,
              color: header ? ShopTheme.muted : ShopTheme.ink,
            ),
          ),
        ),
      );
}
