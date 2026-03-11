import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/customer_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/customer_model.dart';
import '../../core/constants/api_endpoints.dart';
import '../../providers/auth_provider.dart';
import '../../providers/measurement_provider.dart';
import '../../core/utils/error_handler.dart';

class AddOrderScreen extends ConsumerStatefulWidget {
  const AddOrderScreen({super.key});

  @override
  ConsumerState<AddOrderScreen> createState() => _AddOrderScreenState();
}

class OrderItemInput {
  final TextEditingController nameController;
  final TextEditingController colorController;
  final TextEditingController priceController;

  OrderItemInput()
      : nameController = TextEditingController(),
        colorController = TextEditingController(),
        priceController = TextEditingController();

  void dispose() {
    nameController.dispose();
    colorController.dispose();
    priceController.dispose();
  }
}

class _AddOrderScreenState extends ConsumerState<AddOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  CustomerModel? _selectedCustomer;
  final List<OrderItemInput> _items = [OrderItemInput()];
  final _totalPriceController = TextEditingController();
  final _advanceController = TextEditingController();
  final Map<String, TextEditingController> _measurementControllers = {};
  DateTime _deliveryDate = DateTime.now().add(const Duration(days: 7));
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _totalPriceController.text = '0.0';
    _advanceController.text = '0.0';
  }

  @override
  void dispose() {
    for (var item in _items) {
      item.dispose();
    }
    _totalPriceController.dispose();
    _advanceController.dispose();
    for (var controller in _measurementControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addItem() {
    setState(() {
      _items.add(OrderItemInput());
    });
  }

  void _removeItem(int index) {
    if (_items.length > 1) {
      setState(() {
        _items[index].dispose();
        _items.removeAt(index);
        _calculateTotal();
      });
    }
  }

  void _calculateTotal() {
    double total = 0;
    for (var item in _items) {
      total += double.tryParse(item.priceController.text) ?? 0.0;
    }
    _totalPriceController.text = total.toStringAsFixed(2);
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deliveryDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _deliveryDate = picked);
  }

  void _onCustomerChanged(CustomerModel? customer) async {
    setState(() {
      _selectedCustomer = customer;
      _measurementControllers.clear();
    });

    if (customer != null) {
      try {
        final measurements =
            await ref.read(customerMeasurementsProvider(customer.id).future);
        setState(() {
          for (var m in measurements) {
            final key = '${m.typeNameEn ?? 'Unknown'} / ${m.typeNameUr ?? ''}';
            _measurementControllers[key] = TextEditingController(text: m.value);
          }
        });
      } catch (e) {
        debugPrint('Error fetching measurements: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(ErrorHandler.getErrorMessage(e))),
          );
        }
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedCustomer == null) {
      if (_selectedCustomer == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Please select a customer / براہ کرم ایک گاہک منتخب کریں')),
        );
      }
      return;
    }

    setState(() => _isLoading = true);

    try {
      final List<Map<String, dynamic>> measurements = [];
      _measurementControllers.forEach((name, controller) {
        measurements.add({
          'name': name,
          'value': controller.text.trim(),
        });
      });

      final List<Map<String, dynamic>> items = _items.map((i) {
        return {
          'itemName': i.nameController.text.trim(),
          'color': i.colorController.text.trim(),
          'price': double.tryParse(i.priceController.text) ?? 0.0,
          'quantity': 1,
        };
      }).toList();

      final apiClient = ref.read(apiClientProvider);
      await apiClient.dio.post(
        ApiEndpoints.orders,
        data: {
          'customerId': _selectedCustomer!.id,
          'dressType': items.isNotEmpty ? items[0]['itemName'] : 'Multiple',
          'totalPrice': double.tryParse(_totalPriceController.text) ?? 0.0,
          'advance': double.tryParse(_advanceController.text) ?? 0.0,
          'deliveryDate': _deliveryDate.toIso8601String(),
          'measurements': measurements,
          'items': items,
        },
      );

      if (mounted) {
        ref.invalidate(ordersProvider(''));
        ref.invalidate(dashboardStatsProvider(null));
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Order created successfully | آرڈر کامیابی کے ساتھ بن گیا')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorHandler.getErrorMessage(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final customersAsync = ref.watch(customersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('CREATE NEW ORDER | نیا آرڈر بنائیں')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Select Customer / کسٹمر منتخب کریں',
                  style: TextStyle(
                      color: AppColors.primary, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              customersAsync.when(
                data: (customers) => DropdownButtonFormField<CustomerModel>(
                  value: _selectedCustomer,
                  dropdownColor: AppColors.surface,
                  items: customers
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(c.name,
                                style: const TextStyle(color: Colors.white)),
                          ))
                      .toList(),
                  onChanged: _onCustomerChanged,
                  decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.person_search)),
                ),
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text(
                  ErrorHandler.getErrorMessage(e),
                  style: const TextStyle(color: AppColors.error, fontSize: 12),
                ),
              ),
              const SizedBox(height: 24),
              const Text('ORDER ITEMS (SUITS) / آرڈر کی تفصیلات',
                  style: TextStyle(
                      color: AppColors.primary, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  return Card(
                    color: AppColors.surface,
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: AppColors.primary,
                                child: Text('${index + 1}',
                                    style:
                                        const TextStyle(color: Colors.white)),
                              ),
                              const SizedBox(width: 12),
                              const Text('Suit / سوٹ',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold)),
                              const Spacer(),
                              if (_items.length > 1)
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: AppColors.error),
                                  onPressed: () => _removeItem(index),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _items[index].nameController,
                            decoration: const InputDecoration(
                                labelText: 'Suit Name / سوٹ کا نام',
                                hintText: 'e.g. Shalwar Kameez'),
                            validator: (val) => val?.isEmpty ?? true
                                ? 'Required / ضروری ہے'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _items[index].colorController,
                                  decoration: const InputDecoration(
                                      labelText: 'Color / رنگ'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _items[index].priceController,
                                  decoration: const InputDecoration(
                                      labelText: 'Price / قیمت',
                                      prefixText: 'Rs. '),
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) => _calculateTotal(),
                                  validator: (val) => val?.isEmpty ?? true
                                      ? 'Required / ضروری ہے'
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              OutlinedButton.icon(
                onPressed: _addItem,
                icon: const Icon(Icons.add),
                label: const Text('Add Another Suit / دوسرا سوٹ شامل کریں'),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _totalPriceController,
                      readOnly: true,
                      decoration: const InputDecoration(
                          labelText: 'Total Price / کل قیمت',
                          prefixText: 'Rs. '),
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 18),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _advanceController,
                      decoration: const InputDecoration(
                          labelText: 'Advance / پیشگی رقم', prefixText: 'Rs. '),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (_measurementControllers.isNotEmpty) ...[
                const Text('ORDER MEASUREMENTS / آرڈر کی پیمائش',
                    style: TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _measurementControllers.length,
                  itemBuilder: (context, index) {
                    final key = _measurementControllers.keys.elementAt(index);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: TextFormField(
                        controller: _measurementControllers[key],
                        decoration: InputDecoration(
                          labelText: key,
                          suffixText: 'inch',
                        ),
                        keyboardType: TextInputType.text,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
              ],
              ListTile(
                title: const Text('Delivery Date / ترسیل کی تاریخ',
                    style: TextStyle(color: AppColors.textSecondary)),
                subtitle: Text(DateFormat('MMM dd, yyyy').format(_deliveryDate),
                    style: const TextStyle(color: Colors.white, fontSize: 18)),
                trailing:
                    const Icon(Icons.calendar_today, color: AppColors.primary),
                onTap: _selectDate,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('CREATE ORDER | آرڈر بنائیں'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
