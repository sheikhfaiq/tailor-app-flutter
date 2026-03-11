class ApiEndpoints {
  static const String baseUrl =
      'https://tailor-app-backend-production.up.railway.app/api';

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';

  // Customers
  static const String customers = '/customers';
  static String customerDetail(int id) => '/customers/$id';

  // Measurements
  static const String measurementTypes = '/measurements/types';
  static String customerMeasurements(int customerId) =>
      '/measurements/customer/$customerId';

  // Orders
  static const String orders = '/orders';
  static String orderDetail(int id) => '/orders/$id';
  static String updateOrderStatus(int id) => '/orders/$id/status';

  // Payments
  static const String payments = '/payments';
  static String orderPayments(int orderId) => '/payments/order/$orderId';

  // Dashboard
  static const String dashboardStats = '/dashboard/stats';
}
