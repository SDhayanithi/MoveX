import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../widgets/premium_lottie_widget.dart';
import '../../widgets/animated_illustrations.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_card.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(orderProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Shifting Bookings'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: AppTheme.primaryColor,
            labelColor: AppTheme.primaryColor,
            tabs: [
              Tab(text: 'Active'),
              Tab(text: 'Upcoming'),
              Tab(text: 'Completed'),
              Tab(text: 'Cancelled'),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              _buildTabList(ordersAsync, OrderStatus.active, context, ref, isDark),
              _buildTabList(ordersAsync, OrderStatus.upcoming, context, ref, isDark),
              _buildTabList(ordersAsync, OrderStatus.completed, context, ref, isDark),
              _buildTabList(ordersAsync, OrderStatus.cancelled, context, ref, isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabList(AsyncValue<List<OrderModel>> asyncVal, OrderStatus status, BuildContext context, WidgetRef ref, bool isDark) {
    return asyncVal.when(
      data: (orders) {
        final filtered = orders.where((o) => o.status == status).toList();
        if (filtered.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PremiumLottieWidget(
                  lottieUrl: 'https://assets5.lottiefiles.com/packages/lf20_glp9al1g.json', // Search/empty state Lottie
                  width: 140,
                  height: 140,
                  fallback: const EmptyOrdersIllustration(),
                ),
                const SizedBox(height: 16),
                const Text(
                  'No orders found in this category',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 100.0),
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            final order = filtered[index];
            final dateStr = DateFormat('dd MMM yyyy, hh:mm a').format(order.scheduleDate);

            return GlassCard(
              blur: 8,
              opacity: isDark ? 0.25 : 0.04,
              margin: const EdgeInsets.only(bottom: 16),
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Card Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        order.bookingId,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                      ),
                      Text(
                        '\$${order.totalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  
                  // Service type & Date
                  Text(
                    order.serviceType,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dateStr,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  const Divider(height: 24),

                  // Route/Addresses
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.circle, color: AppTheme.successColor, size: 8),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          order.pickupAddress,
                          style: const TextStyle(fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.circle, color: AppTheme.dangerColor, size: 8),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          order.dropAddress,
                          style: const TextStyle(fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),

                  // Shifting details & driver info
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Size: ${order.propertyType} • Helpers: ${order.labourCount}',
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      if (order.driver != null)
                        Text(
                          'Driver: ${order.driver!.name}',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Card actions buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (status == OrderStatus.active)
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () => context.push('/tracking/${order.bookingId}'),
                          icon: const Icon(Icons.location_on, size: 16),
                          label: const Text('Track Live'),
                        ),
                      if (status == OrderStatus.completed) ...[
                        TextButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Invoice downloaded to local file storage!')),
                            );
                          },
                          icon: const Icon(Icons.receipt_long, size: 16),
                          label: const Text('Invoice'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () => context.push('/booking-wizard', extra: {'serviceType': 'trucks'}),
                          child: const Text('Repeat'),
                        ),
                      ],
                      if (status == OrderStatus.upcoming)
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.dangerColor.withOpacity(0.1),
                            foregroundColor: AppTheme.dangerColor,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () {
                            ref.read(orderProvider.notifier).cancelBooking(order.bookingId);
                          },
                          child: const Text('Cancel Move'),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, __) => Center(child: Text('Error loading bookings: $e')),
    );
  }
}
