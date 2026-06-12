import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/order_model.dart';
import '../../data/repositories/order_repository.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository();
});

class OrderNotifier extends StateNotifier<AsyncValue<List<OrderModel>>> {
  final OrderRepository _repository;

  OrderNotifier(this._repository) : super(const AsyncValue.loading()) {
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    state = const AsyncValue.loading();
    try {
      final orders = await _repository.getOrders();
      state = AsyncValue.data(orders);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<OrderModel> addOrder(OrderModel order) async {
    final newOrder = await _repository.createOrder(order);
    // Refresh list
    final currentList = state.value ?? [];
    state = AsyncValue.data([newOrder, ...currentList]);
    return newOrder;
  }

  Future<void> cancelBooking(String bookingId) async {
    try {
      await _repository.cancelOrder(bookingId);
      await fetchOrders();
    } catch (_) {}
  }
}

final orderProvider = StateNotifierProvider<OrderNotifier, AsyncValue<List<OrderModel>>>((ref) {
  final repo = ref.read(orderRepositoryProvider);
  return OrderNotifier(repo);
});
