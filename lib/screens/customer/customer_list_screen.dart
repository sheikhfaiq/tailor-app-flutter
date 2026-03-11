import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/customer_provider.dart';
import '../../widgets/customer_card.dart';
import '../../core/constants/app_colors.dart';
import '../measurement/measurement_list_screen.dart';

class CustomerListScreen extends ConsumerWidget {
  const CustomerListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customersAsync = ref.watch(customersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('CUSTOMERS | گاہک'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              onChanged: (value) =>
                  ref.read(customerSearchQueryProvider.notifier).state = value,
              decoration: InputDecoration(
                hintText: 'Search by name or phone... / تلاش کریں',
                prefixIcon:
                    const Icon(Icons.search, color: AppColors.textMuted),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                fillColor: AppColors.surfaceVariant.withOpacity(0.5),
              ),
            ),
          ),
        ),
      ),
      body: customersAsync.when(
        data: (customers) {
          if (customers.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline,
                      size: 64, color: AppColors.textMuted),
                  SizedBox(height: 16),
                  Text('No customers found / کوئی گاہک نہیں ملا',
                      style: TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: customers.length,
            itemBuilder: (context, index) {
              return CustomerCard(
                customer: customers[index],
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          MeasurementListScreen(customer: customers[index]),
                    ),
                  );
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/add-customer'),
        backgroundColor: AppColors.primary,
        tooltip: 'Add Customer / گاہک شامل کریں',
        child: const Icon(Icons.person_add, color: Colors.white),
      ),
    );
  }
}
