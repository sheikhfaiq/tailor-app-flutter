import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/order_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../models/order_model.dart';
import '../core/constants/app_colors.dart';

class OrderCard extends ConsumerWidget {
  final OrderModel order;
  final VoidCallback onTap;

  const OrderCard({super.key, required this.order, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    order.orderNumber,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppColors.primary),
                  ),
                  Row(
                    children: [
                      _buildStatusBadge(order.status),
                      PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'DELETE') {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text(
                                    'Delete Order? / آرڈر حذف کریں؟'),
                                content: const Text(
                                    'Are you sure you want to delete this order?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('Cancel / منسوخ کریں'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text('Delete / حذف کریں',
                                        style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              if (!context.mounted) return;
                              try {
                                await ref
                                    .read(orderRepositoryProvider)
                                    .deleteOrder(order.id);
                                ref.invalidate(ordersProvider(''));
                                ref.invalidate(dashboardStatsProvider(null));
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content:
                                          Text('Order deleted successfully')),
                                );
                              } catch (e) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Error: $e')),
                                );
                              }
                            }
                          } else {
                            try {
                              await ref
                                  .read(orderRepositoryProvider)
                                  .updateStatus(order.id, value);
                              ref.invalidate(ordersProvider(''));
                              ref.invalidate(dashboardStatsProvider(null));
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text('Status updated to $value')),
                              );
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error: $e')),
                              );
                            }
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'PENDING',
                            child: Text('Pending / زیر التواء'),
                          ),
                          const PopupMenuItem(
                            value: 'STITCHING',
                            child: Text('Stitching / سلائی'),
                          ),
                          const PopupMenuItem(
                            value: 'READY',
                            child: Text('Ready / تیار'),
                          ),
                          const PopupMenuItem(
                            value: 'DELIVERED',
                            child: Text('Delivered / پہنچا دیا'),
                          ),
                          const PopupMenuDivider(),
                          const PopupMenuItem(
                            value: 'DELETE',
                            child: Text('Delete / حذف کریں',
                                style: TextStyle(color: Colors.red)),
                          ),
                        ],
                        icon: const Icon(Icons.more_vert,
                            color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                order.customerName ?? 'Unknown / نامعلوم',
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                order.dressType,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13),
              ),
              const Divider(height: 24, color: Colors.white10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Delivery Date / ترسیل',
                          style: TextStyle(
                              fontSize: 10, color: AppColors.textMuted)),
                      Text(
                        order.deliveryDate != null
                            ? DateFormat('MMM dd, yyyy')
                                .format(order.deliveryDate!)
                            : 'TBD',
                        style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                            fontSize: 13),
                      ),
                    ],
                  ),
                  Text(
                    'Rs. ${order.totalPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String labelUrdu;
    switch (status.toUpperCase()) {
      case 'PENDING':
        color = Colors.orange;
        labelUrdu = 'زیر التواء';
        break;
      case 'STITCHING':
        color = Colors.blue;
        labelUrdu = 'سلائی';
        break;
      case 'READY':
        color = Colors.green;
        labelUrdu = 'تیار';
        break;
      case 'DELIVERED':
        color = AppColors.textMuted;
        labelUrdu = 'پہنچا دیا';
        break;
      default:
        color = AppColors.primary;
        labelUrdu = '';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(
        '$status / $labelUrdu',
        style:
            TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
