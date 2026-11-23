import 'package:flutter/material.dart';
import 'package:shop_easy/core/formatters/currency.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/shop_surface.dart';

import '../../domain/dashboard_overview.dart';

String orderDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} • ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({super.key, required this.status});
  final OrderStatus status;
  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      OrderStatus.pending => const Color(0xFF926318),
      OrderStatus.shipping => ShopTheme.primary,
      OrderStatus.completed => ShopTheme.success,
      OrderStatus.cancelled => ShopTheme.danger,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .07),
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
}

class RecentOrders extends StatelessWidget {
  const RecentOrders({super.key, required this.orders});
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
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 720) {
                return Table(
                  columnWidths: const {
                    0: FlexColumnWidth(.8),
                    1: FlexColumnWidth(1.1),
                    2: FlexColumnWidth(1.4),
                    3: FlexColumnWidth(1.1),
                    4: FlexColumnWidth(1),
                  },
                  defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                  children: [
                    const TableRow(
                      decoration: BoxDecoration(color: ShopTheme.background),
                      children: [
                        _TableCell('Mã đơn', header: true),
                        _TableCell('Khách hàng', header: true),
                        _TableCell('Thời gian', header: true),
                        _TableCell('Trạng thái', header: true),
                        _TableCell('Tổng tiền', header: true, right: true),
                      ],
                    ),
                    for (final order in orders)
                      TableRow(
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: ShopTheme.border),
                          ),
                        ),
                        children: [
                          _TableCell('#${order.id}'),
                          _TableCell(order.customerName),
                          _TableCell(orderDate(order.createdAt)),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                              horizontal: 8,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: OrderStatusBadge(status: order.status),
                            ),
                          ),
                          _TableCell(formatPrice(order.total), right: true),
                        ],
                      ),
                  ],
                );
              }
              return Column(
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
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              OrderStatusBadge(status: order.status),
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
                                orderDate(order.createdAt),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: ShopTheme.muted,
                                ),
                              ),
                              Text(
                                formatPrice(order.total),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    ),
  );
}

class _TableCell extends StatelessWidget {
  const _TableCell(this.value, {this.header = false, this.right = false});
  final String value;
  final bool header, right;
  @override
  Widget build(BuildContext context) => Padding(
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
