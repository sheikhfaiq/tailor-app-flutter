import '../../models/measurement_model.dart';
import '../api/api_client.dart';
import '../../core/constants/api_endpoints.dart';

class MeasurementRepository {
  final ApiClient _apiClient;

  MeasurementRepository(this._apiClient);

  Future<List<MeasurementTypeModel>> getTypes() async {
    final response = await _apiClient.dio.get(ApiEndpoints.measurementTypes);
    final List data = response.data['data'];
    return data.map((json) => MeasurementTypeModel.fromJson(json)).toList();
  }

  Future<List<CustomerMeasurementModel>> getCustomerMeasurements(
      int customerId) async {
    final response =
        await _apiClient.dio.get(ApiEndpoints.customerMeasurements(customerId));
    final List data = response.data['data'];
    return data.map((json) => CustomerMeasurementModel.fromJson(json)).toList();
  }

  Future<void> saveBatch(
      int customerId, List<Map<String, dynamic>> measurements) async {
    await _apiClient.dio.post(
      ApiEndpoints.customerMeasurements(customerId),
      data: {'measurements': measurements},
    );
  }
}
