import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/customer_model.dart';
import '../core/constants/app_colors.dart';
import '../providers/customer_provider.dart';
import '../providers/dashboard_provider.dart';

class CustomerCard extends ConsumerWidget {
  final CustomerModel customer;
  final VoidCallback onTap;

  const CustomerCard({
    super.key,
    required this.customer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: Text(
            customer.name[0].toUpperCase(),
            style: const TextStyle(
                color: AppColors.primary, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          customer.name,
          style:
              const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        subtitle: Text(
          customer.phone,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == 'DELETE') {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete Customer? / گاہک حذف کریں؟'),
                  content: const Text(
                      'Are you sure? This will fail if the customer has existing orders.'),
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
                      .read(customerRepositoryProvider)
                      .deleteCustomer(customer.id);
                  ref.invalidate(customersProvider);
                  ref.invalidate(dashboardStatsProvider(null));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Customer deleted successfully')),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'DELETE',
              child: Text('Delete / حذف کریں',
                  style: TextStyle(color: Colors.red)),
            ),
          ],
          icon: const Icon(Icons.more_vert, color: AppColors.textMuted),
        ),
      ),
    );
  }
}
