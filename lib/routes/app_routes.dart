import 'package:flutter/material.dart';
import '../screens/auth/login_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/customer/customer_list_screen.dart';
import '../screens/customer/add_customer_screen.dart';
import '../screens/order/order_list_screen.dart';
import '../screens/order/add_order_screen.dart';
import '../screens/measurement/measurement_types_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String customers = '/customers';
  static const String addCustomer = '/add-customer';
  static const String orders = '/orders';
  static const String addOrder = '/add-order';
  static const String measurementTypes = '/measurement-types';

  static Map<String, WidgetBuilder> get routes => {
        login: (context) => const LoginScreen(),
        dashboard: (context) => const DashboardScreen(),
        customers: (context) => const CustomerListScreen(),
        addCustomer: (context) => const AddCustomerScreen(),
        orders: (context) => const OrderListScreen(),
        addOrder: (context) => const AddOrderScreen(),
        measurementTypes: (context) => const MeasurementTypesScreen(),
      };
}
