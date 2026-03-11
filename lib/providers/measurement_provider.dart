import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';
import '../data/api/api_client.dart';

class MeasurementType {
  final int id;
  final String nameEn;
  final String nameUr;

  MeasurementType(
      {required this.id, required this.nameEn, required this.nameUr});

  factory MeasurementType.fromJson(Map<String, dynamic> json) {
    return MeasurementType(
      id: json['id'],
      nameEn: json['nameEn'],
      nameUr: json['nameUr'],
    );
  }
}

class CustomerMeasurement {
  final int measurementTypeId;
  final String? typeNameEn;
  final String? typeNameUr;
  final String value;

  CustomerMeasurement({
    required this.measurementTypeId,
    this.typeNameEn,
    this.typeNameUr,
    required this.value,
  });

  factory CustomerMeasurement.fromJson(Map<String, dynamic> json) {
    return CustomerMeasurement(
      measurementTypeId: json['measurementTypeId'] ?? 0,
      typeNameEn: json['type']?['nameEn'],
      typeNameUr: json['type']?['nameUr'],
      value: json['value'] ?? '',
    );
  }
}

final measurementTypesProvider =
    FutureProvider<List<MeasurementType>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final response = await apiClient.dio.get('/measurements/types');
  final List data = response.data['data'];
  return data.map((json) => MeasurementType.fromJson(json)).toList();
});

final customerMeasurementsProvider =
    FutureProvider.family<List<CustomerMeasurement>, int>(
        (ref, customerId) async {
  final apiClient = ref.watch(apiClientProvider);
  final response =
      await apiClient.dio.get('/measurements/customer/$customerId');
  final List data = response.data['data'];
  return data.map((json) => CustomerMeasurement.fromJson(json)).toList();
});

class MeasurementRepository {
  final ApiClient _apiClient;
  MeasurementRepository(this._apiClient);

  Future<void> saveBatch(
      int customerId, List<Map<String, dynamic>> measurements) async {
    await _apiClient.dio.post(
      '/measurements/customer/$customerId',
      data: {'measurements': measurements},
    );
  }

  Future<void> deleteType(int id) async {
    await _apiClient.dio.delete('/measurements/types/$id');
  }
}

final measurementRepositoryProvider =
    Provider((ref) => MeasurementRepository(ref.watch(apiClientProvider)));
