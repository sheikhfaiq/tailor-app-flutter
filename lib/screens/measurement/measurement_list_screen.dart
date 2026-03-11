import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/customer_model.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/measurement_provider.dart';

class MeasurementListScreen extends ConsumerWidget {
  final CustomerModel customer;

  const MeasurementListScreen({super.key, required this.customer});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final measurementsAsync =
        ref.watch(customerMeasurementsProvider(customer.id));
    final bool isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    return Scaffold(
      appBar: AppBar(
        title: Text('${customer.name.toUpperCase()} | ${customer.name}'),
      ),
      body: measurementsAsync.when(
        data: (measurements) => RefreshIndicator(
          onRefresh: () async =>
              ref.refresh(customerMeasurementsProvider(customer.id)),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCustomerHeader(),
                const SizedBox(height: 32),
                const Text(
                  'MEASUREMENTS | پیمائش',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                if (measurements.isEmpty)
                  const Center(
                      child: Padding(
                    padding: EdgeInsets.all(40.0),
                    child: Text(
                        'No measurements recorded yet / ابھی تک کوئی پیمائش درج نہیں ہوئی',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textMuted)),
                  ))
                else
                  _buildMeasurementsGrid(context, isUrdu, measurements),
              ],
            ),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showUpdateDialog(context, ref),
        label: const Text('Update / ترمیم کریں'),
        icon: const Icon(Icons.edit),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _showUpdateDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _MeasurementEditDialog(customer: customer),
    );
  }

  Widget _buildCustomerHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white24,
            child: Icon(Icons.person, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.name,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                Text(
                  customer.phone,
                  style: TextStyle(color: Colors.white.withOpacity(0.8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeasurementsGrid(
      BuildContext context, bool isUrdu, List<CustomerMeasurement> current) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.5,
      ),
      itemCount: current.length,
      itemBuilder: (context, index) {
        final item = current[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${item.typeNameEn ?? 'Unknown'} / ${item.typeNameUr ?? ''}',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 11),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Text(
                item.value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MeasurementEditDialog extends ConsumerStatefulWidget {
  final CustomerModel customer;
  const _MeasurementEditDialog({required this.customer});

  @override
  ConsumerState<_MeasurementEditDialog> createState() =>
      _MeasurementEditDialogState();
}

class _MeasurementEditDialogState
    extends ConsumerState<_MeasurementEditDialog> {
  final Map<int, TextEditingController> _controllers = {};
  bool _isLoading = false;

  @override
  void dispose() {
    for (var c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _isLoading = true);
    try {
      final List<Map<String, dynamic>> batch = [];
      _controllers.forEach((typeId, controller) {
        if (controller.text.isNotEmpty) {
          batch.add({
            'measurementTypeId': typeId,
            'value': controller.text.trim(),
          });
        }
      });

      await ref
          .read(measurementRepositoryProvider)
          .saveBatch(widget.customer.id, batch);

      if (mounted) {
        ref.invalidate(customerMeasurementsProvider(widget.customer.id));
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Measurements updated successfully | پیمائش کامیابی کے ساتھ اپ ڈیٹ ہوگئی')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final typesAsync = ref.watch(measurementTypesProvider);
    final currentAsync =
        ref.watch(customerMeasurementsProvider(widget.customer.id));

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.fromLTRB(
          24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Update Measurements / پیمائش اپ ڈیٹ کریں',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
          const SizedBox(height: 16),
          typesAsync.when(
            data: (types) => currentAsync.when(
              data: (current) {
                // Initialize controllers
                for (var type in types) {
                  if (!_controllers.containsKey(type.id)) {
                    final existing = current
                        .where((m) => m.measurementTypeId == type.id)
                        .firstOrNull;
                    _controllers[type.id] =
                        TextEditingController(text: existing?.value ?? '');
                  }
                }

                return ConstrainedBox(
                  constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.4),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: types.length,
                    itemBuilder: (context, index) {
                      final type = types[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: TextField(
                          controller: _controllers[type.id],
                          decoration: InputDecoration(
                            labelText: '${type.nameEn} / ${type.nameUr}',
                            suffixText: 'inch',
                          ),
                          keyboardType: TextInputType.text,
                        ),
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _isLoading ? null : _submit,
            child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('SAVE CHANGES | محفوظ کریں'),
          ),
        ],
      ),
    );
  }
}
