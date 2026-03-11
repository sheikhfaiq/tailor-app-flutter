import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order_model.dart';
import '../data/repositories/order_repository.dart';
import 'auth_provider.dart';

final orderRepositoryProvider = Provider((ref) {
  return OrderRepository(ref.watch(apiClientProvider));
});

final ordersProvider =
    FutureProvider.family<List<OrderModel>, String>((ref, status) async {
  final repository = ref.watch(orderRepositoryProvider);
  return repository.getOrders(status: status);
});
