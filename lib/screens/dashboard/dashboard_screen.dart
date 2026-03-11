import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';

import 'package:intl/intl.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  DateTime? _startDate;
  DateTime? _endDate;

  Map<String, String>? _getFilters() {
    if (_startDate == null && _endDate == null) return null;
    final filters = <String, String>{};
    if (_startDate != null) {
      filters['startDate'] = _startDate!.toIso8601String();
    }
    if (_endDate != null) {
      filters['endDate'] = _endDate!.toIso8601String();
    }
    return filters;
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filters = _getFilters();
    final statsAsync = ref.watch(dashboardStatsProvider(filters));

    return Scaffold(
      drawer: _buildDrawer(context, ref),
      appBar: AppBar(
        title: const Text('DASHBOARD | ڈیش بورڈ'),
        actions: [
          IconButton(
            onPressed: _selectDateRange,
            icon: const Icon(Icons.date_range),
            tooltip: 'Filter by Date',
          ),
          if (_startDate != null || _endDate != null)
            IconButton(
              onPressed: () => setState(() {
                _startDate = null;
                _endDate = null;
              }),
              icon: const Icon(Icons.clear),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(dashboardStatsProvider(filters)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeSection(),
              if (_startDate != null && _endDate != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Showing: ${DateFormat('MMM dd').format(_startDate!)} - ${DateFormat('MMM dd').format(_endDate!)}',
                    style: const TextStyle(color: AppColors.primary),
                  ),
                ),
              ],
              const SizedBox(height: 32),
              _buildStatsGrid(statsAsync),
              const SizedBox(height: 32),
              const Text(
                'Quick Actions / فوری اقدامات',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              _buildQuickActions(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hello, Admin! | خوش آمدید',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Manage your tailoring business | اپنا کاروبار سنبھالیں',
          style: TextStyle(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(AsyncValue<DashboardStats> statsAsync) {
    return statsAsync.when(
      data: (stats) => GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildStatCard('Pending / زیر التواء', '${stats.pendingOrders}',
              Icons.timer_outlined, Colors.orange),
          _buildStatCard('Stitching / سلائی ہو رہی ہے',
              '${stats.stitchingOrders}', Icons.architecture, Colors.blue),
          _buildStatCard('Ready / تیار', '${stats.readyOrders}',
              Icons.check_circle_outline, Colors.green),
          _buildStatCard(
              'Income / آمدنی',
              'Rs. ${stats.totalIncome.toStringAsFixed(0)}',
              Icons.monetization_on_outlined,
              Colors.teal),
          _buildStatCard('Customers / گاہک', '${stats.totalCustomers}',
              Icons.people_outline, Colors.purple),
        ],
      ),
      loading: () => const Center(
          child: Padding(
        padding: EdgeInsets.all(40.0),
        child: CircularProgressIndicator(),
      )),
      error: (err, _) => Center(child: Text('Error: $err')),
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/add-order'),
            child: _buildActionButton(
                'New Order / نیا آرڈر', Icons.add_shopping_cart),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/add-customer'),
            child: _buildActionButton(
                'New Customer / نیا گاہک', Icons.person_add_outlined),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 28),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w500, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, WidgetRef ref) {
    return Drawer(
      backgroundColor: AppColors.background,
      child: Column(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(gradient: AppColors.primaryGradient),
            child: Center(
              child: Icon(Icons.architecture, size: 64, color: Colors.white),
            ),
          ),
          _buildDrawerItem(Icons.dashboard_outlined, 'Dashboard / ڈیش بورڈ',
              () => Navigator.pop(context)),
          _buildDrawerItem(Icons.people_outline, 'Customers / گاہک', () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/customers');
          }),
          _buildDrawerItem(Icons.shopping_bag_outlined, 'Orders / آرڈرز', () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/orders');
          }),
          _buildDrawerItem(Icons.settings_suggest_outlined,
              'Measurement Units / پیمائش کی اکائیاں', () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/measurement-types');
          }),
          const Spacer(),
          _buildDrawerItem(Icons.logout, 'Logout / لاگ آؤٹ',
              () => ref.read(authProvider.notifier).logout(),
              isError: true),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap,
      {bool isError = false}) {
    return ListTile(
      leading: Icon(icon, color: isError ? AppColors.error : Colors.white),
      title: Text(title,
          style: TextStyle(
              color: isError ? AppColors.error : Colors.white, fontSize: 13)),
      onTap: onTap,
    );
  }
}
