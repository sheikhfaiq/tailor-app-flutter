import '../../models/customer_model.dart';
import '../api/api_client.dart';
import '../../core/constants/api_endpoints.dart';

class CustomerRepository {
  final ApiClient _apiClient;

  CustomerRepository(this._apiClient);

  Future<List<CustomerModel>> getCustomers({String search = ''}) async {
    final response = await _apiClient.dio.get(
      ApiEndpoints.customers,
      queryParameters: {'search': search},
    );

    final List data = response.data['data'];
    return data.map((json) => CustomerModel.fromJson(json)).toList();
  }

  Future<CustomerModel> createCustomer(CustomerModel customer) async {
    final response = await _apiClient.dio.post(
      ApiEndpoints.customers,
      data: customer.toJson(),
    );
    return CustomerModel.fromJson(response.data['data']);
  }

  Future<void> deleteCustomer(int id) async {
    await _apiClient.dio.delete('${ApiEndpoints.customers}/$id');
  }
}
