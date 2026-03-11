import '../../models/order_model.dart';
import '../api/api_client.dart';
import '../../core/constants/api_endpoints.dart';

class OrderRepository {
  final ApiClient _apiClient;

  OrderRepository(this._apiClient);

  Future<List<OrderModel>> getOrders({String status = ''}) async {
    final response = await _apiClient.dio.get(
      ApiEndpoints.orders,
      queryParameters: status.isNotEmpty ? {'status': status} : {},
    );

    final List data = response.data['data'];
    return data.map((json) => OrderModel.fromJson(json)).toList();
  }

  Future<OrderModel> getOrderDetail(int id) async {
    final response = await _apiClient.dio.get(ApiEndpoints.orderDetail(id));
    return OrderModel.fromJson(response.data['data']);
  }

  Future<OrderModel> createOrder(Map<String, dynamic> orderData) async {
    final response = await _apiClient.dio.post(
      ApiEndpoints.orders,
      data: orderData,
    );
    return OrderModel.fromJson(response.data['data']);
  }

  Future<void> updateStatus(int id, String status) async {
    await _apiClient.dio.patch(
      ApiEndpoints.updateOrderStatus(id),
      data: {'status': status},
    );
  }

  Future<void> deleteOrder(int id) async {
    await _apiClient.dio.delete(ApiEndpoints.orderDetail(id));
  }
}
