import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/notification_model.dart';
import '../../theme/app_theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<NotificationModel> _inbox = [
    NotificationModel(
      id: 'nt_1',
      title: 'Driver Shifting Captain Assigned!',
      body: 'Marcus Vance (Tata Ace) is on his way to your pickup address.',
      type: NotificationType.orders,
      timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
    ),
    NotificationModel(
      id: 'nt_2',
      title: '20% Coupon Code Applied',
      body: 'Promo code MOVEX20 applied successfully to your active order.',
      type: NotificationType.promotions,
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      isRead: true,
    ),
    NotificationModel(
      id: 'nt_3',
      title: 'Wallet Balance Debited',
      body: 'Deducted \$129.99 for shifting order #9021.',
      type: NotificationType.payments,
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      isRead: true,
    ),
    NotificationModel(
      id: 'nt_4',
      title: 'Green Carbon Fleet Launch',
      body: 'MoveX has deployed over 500 zero-emission electric cargo vehicles in Manhattan.',
      type: NotificationType.updates,
      timestamp: DateTime.now().subtract(const Duration(days: 4)),
      isRead: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Notifications Hub'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: AppTheme.primaryColor,
            labelColor: AppTheme.primaryColor,
            tabs: [
              Tab(text: 'Orders'),
              Tab(text: 'Promotions'),
              Tab(text: 'Payments'),
              Tab(text: 'Updates'),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              _buildFilterList(NotificationType.orders, isDark),
              _buildFilterList(NotificationType.promotions, isDark),
              _buildFilterList(NotificationType.payments, isDark),
              _buildFilterList(NotificationType.updates, isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterList(NotificationType filterType, bool isDark) {
    final filtered = _inbox.where((n) => n.type == filterType).toList();

    if (filtered.isEmpty) {
      return const Center(child: Text('No announcements here.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 100.0),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final item = filtered[index];
        final timeStr = DateFormat('dd MMM, hh:mm a').format(item.timestamp);

        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: item.isRead ? Colors.transparent : AppTheme.primaryColor.withOpacity(0.2),
              width: 1.0,
            ),
          ),
          child: ListTile(
            leading: Icon(
              _getIconForType(item.type),
              color: item.isRead ? Colors.grey : AppTheme.primaryColor,
            ),
            title: Text(
              item.title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: item.isRead ? FontWeight.normal : FontWeight.bold,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(item.body, style: const TextStyle(fontSize: 11, height: 1.3)),
                const SizedBox(height: 6),
                Text(timeStr, style: const TextStyle(fontSize: 9, color: Colors.grey)),
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _getIconForType(NotificationType type) {
    switch (type) {
      case NotificationType.orders:
        return Icons.local_shipping;
      case NotificationType.promotions:
        return Icons.local_offer;
      case NotificationType.payments:
        return Icons.account_balance_wallet;
      case NotificationType.updates:
        return Icons.info_outline;
    }
  }
}
