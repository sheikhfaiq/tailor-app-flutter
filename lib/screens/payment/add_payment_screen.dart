import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class AddPaymentScreen extends StatefulWidget {
  final int orderId;
  final double balance;

  const AddPaymentScreen(
      {super.key, required this.orderId, required this.balance});

  @override
  State<AddPaymentScreen> createState() => _AddPaymentScreenState();
}

class _AddPaymentScreenState extends State<AddPaymentScreen> {
  final _amountController = TextEditingController();
  String _selectedMethod = 'CASH';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ADD PAYMENT'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBalanceHeader(),
            const SizedBox(height: 40),
            const Text(
              'AMOUNT',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textMuted),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
              decoration: const InputDecoration(
                prefixText: 'Rs. ',
                prefixStyle: TextStyle(fontSize: 24, color: AppColors.primary),
                hintText: '0.00',
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'PAYMENT METHOD',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            _buildMethodSelector(),
            const Spacer(),
            ElevatedButton(
              onPressed: () {},
              child: const Text('Confirm Payment'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          const Text('Remaining Balance',
              style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Text(
            'Rs. ${widget.balance.toStringAsFixed(0)}',
            style: const TextStyle(
                fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildMethodSelector() {
    final methods = ['CASH', 'CARD', 'ONLINE'];
    return Row(
      children: methods.map((method) {
        final isSelected = _selectedMethod == method;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedMethod = method),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: isSelected ? AppColors.primary : Colors.white10),
              ),
              child: Center(
                child: Text(
                  method,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
