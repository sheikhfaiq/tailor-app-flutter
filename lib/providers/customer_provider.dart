import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/customer_model.dart';
import '../data/repositories/customer_repository.dart';
import 'auth_provider.dart';

final customerRepositoryProvider = Provider((ref) {
  return CustomerRepository(ref.watch(apiClientProvider));
});

final customerSearchQueryProvider = StateProvider<String>((ref) => '');

final customersProvider = FutureProvider<List<CustomerModel>>((ref) async {
  final repository = ref.watch(customerRepositoryProvider);
  final search = ref.watch(customerSearchQueryProvider);
  return repository.getCustomers(search: search);
});
