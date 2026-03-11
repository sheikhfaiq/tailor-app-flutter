import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/measurement_provider.dart';
import '../../core/constants/api_endpoints.dart';

class MeasurementTypesScreen extends ConsumerStatefulWidget {
  const MeasurementTypesScreen({super.key});

  @override
  ConsumerState<MeasurementTypesScreen> createState() =>
      _MeasurementTypesScreenState();
}

class _MeasurementTypesScreenState
    extends ConsumerState<MeasurementTypesScreen> {
  final _nameEnController = TextEditingController();
  final _nameUrController = TextEditingController();
  bool _isLoading = false;

  Future<void> _addType() async {
    if (_nameEnController.text.isEmpty || _nameUrController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Please fill both English and Urdu names | براہ کرم انگریزی اور اردو دونوں نام بھریں')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final apiClient = ref.read(apiClientProvider);
      await apiClient.dio.post(
        ApiEndpoints.measurementTypes,
        data: {
          'nameEn': _nameEnController.text.trim(),
          'nameUr': _nameUrController.text.trim(),
        },
      );

      _nameEnController.clear();
      _nameUrController.clear();

      if (mounted) {
        ref.invalidate(measurementTypesProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Measurement type added successfully | پیمائش کی قسم کامیابی کے ساتھ شامل کر دی گئی')),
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('MEASUREMENT UNITS | پیمائش کی اکائیاں'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Add New Unit / نیا یونٹ شامل کریں',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameEnController,
                  decoration: const InputDecoration(
                    labelText: 'Name (English) / نام (انگریزی)',
                    hintText: 'e.g. Chest',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameUrController,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(
                    labelText: 'نام (اردو) / Name (Urdu)',
                    hintText: 'مثلاً چھاتی',
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isLoading ? null : _addType,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Text('ADD UNIT | یونٹ شامل کریں'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ref.watch(measurementTypesProvider).when(
                  data: (types) => ListView.builder(
                    itemCount: types.length,
                    itemBuilder: (context, index) {
                      final type = types[index];
                      return ListTile(
                        title: Text(type.nameEn,
                            style: const TextStyle(color: Colors.white)),
                        subtitle: Text(type.nameUr,
                            style: const TextStyle(color: Colors.white70)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Delete Unit?'),
                                content: Text('Remove ${type.nameEn}?'),
                                actions: [
                                  TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                      child: const Text('Cancel')),
                                  TextButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: const Text('Delete',
                                          style: TextStyle(color: Colors.red))),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              if (!context.mounted) return;
                              try {
                                await ref
                                    .read(measurementRepositoryProvider)
                                    .deleteType(type.id);
                                ref.invalidate(measurementTypesProvider);
                              } catch (e) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Error: $e')));
                              }
                            }
                          },
                        ),
                      );
                    },
                  ),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error: $e')),
                ),
          ),
        ],
      ),
    );
  }
}
