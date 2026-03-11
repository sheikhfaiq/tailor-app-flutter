import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/order_card.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/order_provider.dart';
import '../../core/utils/error_handler.dart';

class OrderListScreen extends ConsumerWidget {
  const OrderListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('ORDERS | آرڈرز'),
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            tabs: [
              Tab(text: 'Pending / زیر التواء'),
              Tab(text: 'Stitching / سلائی'),
              Tab(text: 'Ready / تیار'),
              Tab(text: 'Delivered / پہنچا دیا'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _OrderListTab(status: 'PENDING', labelUrdu: 'زیر التواء'),
            _OrderListTab(status: 'STITCHING', labelUrdu: 'سلائی'),
            _OrderListTab(status: 'READY', labelUrdu: 'تیار'),
            _OrderListTab(status: 'DELIVERED', labelUrdu: 'پہنچا دیا'),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.pushNamed(context, '/add-order'),
          backgroundColor: AppColors.primary,
          tooltip: 'Add Order / آرڈر شامل کریں',
          child: const Icon(Icons.add_shopping_cart, color: Colors.white),
        ),
      ),
    );
  }
}

class _OrderListTab extends ConsumerWidget {
  final String status;
  final String labelUrdu;
  const _OrderListTab({required this.status, required this.labelUrdu});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider(status));

    return ordersAsync.when(
      data: (orders) {
        if (orders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.shopping_bag_outlined,
                    size: 64, color: AppColors.textMuted),
                const SizedBox(height: 16),
                Text('No $status orders found / کوئی $labelUrdu آرڈر نہیں ملا',
                    style: const TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            return OrderCard(
              order: orders[index],
              onTap: () {},
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            ErrorHandler.getErrorMessage(err),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.error),
          ),
        ),
      ),
    );
  }
}
